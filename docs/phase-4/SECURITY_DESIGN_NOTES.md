# SECURITY DESIGN NOTES — ROOVEYLEARN

**Tanggal Dibuat:** 13 Desember 2026  
**Referensi:** SECURITY_AUDIT_REPORT.md  
**Status:** Documentation

---

## Daftar Isi

1. [Design Philosophy](#design-philosophy)
2. [Architecture Overview](#architecture-overview)
3. [RLS Design Decision](#rls-design-decision)
4. [Backend Security Pattern](#backend-security-pattern)
5. [Data Flow & Trust Boundaries](#data-flow--trust-boundaries)
6. [Future Enhancements](#future-enhancements)

---

## Design Philosophy

RooveyLearn mengadopsi **defense-in-depth strategy** dengan tiga lapisan keamanan:

1. **Client-side Validation** — User experience layer (immediate feedback)
2. **API-level Validation** — RPC functions dengan SECURITY DEFINER (business logic enforcement)
3. **Database-level Enforcement** — RLS policies + constraints (data integrity)

**Prinsip Umum:**
- **Never trust the client** — Semua validasi kritis di server
- **Least Privilege** — Setiap role hanya akses minimum yang diperlukan
- **Separation of Concerns** — Quiz answers isolated dari quiz questions
- **Immutability** — Audit logs (simulation_attempts) tidak dapat diubah

---

## Architecture Overview

### Component Diagram

```
┌─────────────────────────────────────────────┐
│          Flutter Application (Client)        │
├─────────────────────────────────────────────┤
│ - AuthService (Supabase Auth)              │
│ - ProgressService (RPC Caller)             │
│ - LearningRepository (Data Fetcher)        │
│ - AppController (State Management)         │
└─────────────┬───────────────────────────────┘
              │ HTTPS + JWT Token
              │
┌─────────────▼───────────────────────────────┐
│       Supabase Platform (Backend)            │
├─────────────────────────────────────────────┤
│                                             │
│  ┌────────────────────────────────────────┐ │
│  │   Supabase Auth (Session Management)   │ │
│  │   - Email/Password (bcrypt)            │ │
│  │   - JWT Token Generation               │ │
│  │   - Auto Profile Creation Trigger      │ │
│  └────────────────────────────────────────┘ │
│                                             │
│  ┌────────────────────────────────────────┐ │
│  │   RPC Functions (SECURITY DEFINER)     │ │
│  │   - complete_module()                  │ │
│  │   - submit_quiz()                      │ │
│  │   - issue_certificate()                │ │
│  │   - verify_certificate()               │ │
│  │   - handle_new_user()                  │ │
│  └────────────────────────────────────────┘ │
│                                             │
│  ┌────────────────────────────────────────┐ │
│  │   PostgreSQL Database                  │ │
│  │   ├─ 9 Tables with RLS Enabled        │ │
│  │   ├─ quiz_answers (Protected)         │ │
│  │   ├─ assessment_results (RPC-only)    │ │
│  │   ├─ certificates (RPC-only)          │ │
│  │   └─ [Other 6 tables]                 │ │
│  └────────────────────────────────────────┘ │
│                                             │
└─────────────────────────────────────────────┘
```

### Trust Boundaries

```
┌─ BOUNDARY 1: Client ↔ Supabase Auth ─────────┐
│ ✅ HTTPS enforced                             │
│ ✅ Password hashed server-side (bcrypt)      │
│ ✅ Session tokens (JWT) managed by Supabase  │
└─────────────────────────────────────────────────┘

┌─ BOUNDARY 2: Client → RPC Functions ─────────┐
│ ✅ All business logic validated on RPC        │
│ ✅ SECURITY DEFINER prevents RLS bypass       │
│ ✅ Named parameters prevent SQL injection     │
│ ✅ Input validation (JSONB, enums, UUID)     │
└─────────────────────────────────────────────────┘

┌─ BOUNDARY 3: RPC ↔ Protected Tables ──────────┐
│ ✅ quiz_answers: REVOKE ALL from client       │
│ ✅ assessment_results: RPC insert only        │
│ ✅ certificates: RPC insert only              │
│ ✅ No direct UPDATE/DELETE from client        │
└─────────────────────────────────────────────────┘

┌─ BOUNDARY 4: Client → Data Tables (RLS) ─────┐
│ ✅ user_module_progress: User owns only       │
│ ✅ simulation_attempts: User insert only      │
│ ✅ profiles: User read/update own only        │
│ ✅ learning_modules: Public read-only         │
└─────────────────────────────────────────────────┘
```

---

## RLS Design Decision

### FORCE ROW LEVEL SECURITY = false

**Decision:** Semua 9 tabel menggunakan `FORCE ROW LEVEL SECURITY = false` (default PostgreSQL)

**Justifikasi:**

1. **Admin Operations Permitted**
   - `service_role` perlu bypass RLS untuk:
     - Seeding initial data (learning modules, quiz questions)
     - Administrative tasks (revoke certificates, update content)
     - Maintenance operations (fix corrupted data)

2. **Client Roles Protected**
   - Role `anon` dan `authenticated` tetap restricted by RLS
   - Cannot bypass policies melalui aplikasi
   - PostgREST enforces policies secara konsisten

3. **Trade-off Accepted**
   - Tradeoff: Flexibility admin vs strictness
   - Recommendation: Audit logging untuk service_role operations

**Implementasi:**

```sql
-- Semua tabel menggunakan default:
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
-- Note: FORCE ROW LEVEL SECURITY = false (default)

-- service_role BISA bypass (intentional):
SET ROLE service_role;
DELETE FROM public.profiles WHERE id = ANY(...);  -- ✅ Allowed for cleanup

-- Client roles TIDAK BISA bypass:
SET ROLE authenticated;
DELETE FROM public.profiles WHERE id != auth.uid();  -- ❌ Denied by policy
```

### Recommended Audit Logging

```sql
-- Future: Create audit table untuk service_role operations
CREATE TABLE audit_log (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    table_name TEXT NOT NULL,
    operation TEXT NOT NULL, -- INSERT, UPDATE, DELETE
    role_name TEXT NOT NULL,
    user_id UUID,
    changed_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    details JSONB
);

-- Use trigger untuk log service_role operations
CREATE OR REPLACE FUNCTION audit_service_role_operations()
RETURNS TRIGGER LANGUAGE plpgsql SECURITY DEFINER AS $$
BEGIN
    IF session_user = 'service_role' THEN
        INSERT INTO audit_log (table_name, operation, role_name, user_id, details)
        VALUES (TG_TABLE_NAME, TG_OP, session_user, current_user_id(), 
                jsonb_build_object('old', OLD, 'new', NEW));
    END IF;
    RETURN NEW;
END;
$$;
```

---

## Backend Security Pattern

### RPC Function Pattern (SECURITY DEFINER)

Setiap RPC function mengikuti pattern:

```plpgsql
CREATE OR REPLACE FUNCTION public.business_operation(p_param1 TYPE)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
    v_user_id UUID;
    v_result RECORD;
BEGIN
    -- 1. Authenticate User
    v_user_id := auth.uid();
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Akses ditolak: Pengguna belum terautentikasi.' 
            USING ERRCODE = '42501';
    END IF;

    -- 2. Validate Input Parameters
    IF p_param1 IS NULL OR p_param1 = '' THEN
        RAISE EXCEPTION 'Parameter tidak valid: p_param1 required.' 
            USING ERRCODE = '22023';
    END IF;

    -- 3. Validate Business Preconditions
    -- (e.g., module completion prerequisites)
    -- (e.g., quiz passing requirements)

    -- 4. Execute Business Logic
    -- (perform actual operation)
    INSERT INTO public.some_table(...) VALUES (...);

    -- 5. Return Result
    RETURN jsonb_build_object(
        'success', true,
        'message', 'Operation succeeded',
        'data', jsonb_build_object(...)
    );

EXCEPTION WHEN OTHERS THEN
    -- Error handling with appropriate error codes
    RETURN jsonb_build_object(
        'success', false,
        'error', SQLERRM
    );
END;
$$;

-- Grant execution only to authenticated users
REVOKE ALL ON FUNCTION public.business_operation(TYPE) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.business_operation(TYPE) TO authenticated;
```

### Why SECURITY DEFINER?

| Aspek | Benefit |
|---|---|
| **Privilege Escalation** | Function runs dengan owner privileges (security_role bernilai tinggi). Tidak terbatas pada caller permissions. |
| **RLS Bypass Prevention** | Meskipun ada SECURITY DEFINER, RLS policies TETAP enforced pada SELECT/UPDATE/DELETE di dalam function. |
| **Validation Enforcement** | Semua validasi di sisi server. Client tidak bisa bypass. |
| **Audit Trail** | Function execution dapat di-log. Siapa yang melakukan apa dan kapan. |

### Example: submit_quiz() Implementation

```plpgsql
-- Validasi pre-conditions
IF p_quiz_type = 'final' THEN
    -- Check: Semua 5 modul sudah completed
    SELECT COUNT(*) INTO v_completed_modules_count
    FROM public.learning_modules lm
    JOIN public.user_module_progress ump ON ump.module_id = lm.id
    WHERE ump.user_id = v_user_id
      AND ump.status = 'completed'
      AND lm.status = 'published';
    
    IF v_completed_modules_count < 5 THEN
        RAISE EXCEPTION 'Prerequisite not met: Complete all 5 modules first.' 
            USING ERRCODE = 'P0001';
    END IF;
    
    -- Rate limit: Max 3 attempts per 24 hours
    SELECT COUNT(*) INTO v_recent_final_attempts
    FROM public.assessment_results
    WHERE user_id = v_user_id
      AND assessment_type = 'final'
      AND completed_at >= (now() - INTERVAL '24 hours');
    
    IF v_recent_final_attempts >= 3 THEN
        RAISE EXCEPTION 'Rate limit exceeded: Max 3 attempts per 24 hours.' 
            USING ERRCODE = 'P0003';
    END IF;
END IF;

-- Calculate score server-side (NEVER client-side)
FOR v_q IN
    SELECT q.id, a.correct_option_index, a.explanation
    FROM public.quiz_questions q
    JOIN public.quiz_answers a ON a.question_id = q.id
    WHERE q.quiz_type = p_quiz_type
      AND q.is_active = true
LOOP
    -- Find user's answer for this question
    SELECT (elem->>'selected_option')::INT INTO v_selected_option
    FROM jsonb_array_elements(p_answers) AS elem
    WHERE (elem->>'question_id')::UUID = v_q.id LIMIT 1;
    
    -- Check correctness server-side
    IF v_selected_option = v_q.correct_option_index THEN
        v_correct_count := v_correct_count + 1;
    END IF;
END LOOP;

-- Only return explanation AFTER correct answer determined
v_evaluations := v_evaluations || jsonb_build_object(
    'question_id', v_q.id,
    'correct_option_index', v_q.correct_option_index,
    'is_correct', v_is_correct,
    'explanation', v_q.explanation  -- ✅ NOT returned before submission
);
```

---

## Data Flow & Trust Boundaries

### Quiz Submission Flow (Secure Pattern)

```
1. CLIENT SIDE (Flutter)
   ┌─────────────────────────────────┐
   │ User submits quiz answers       │
   │ answers = [                     │
   │   {question_id, selected_option}│
   │   ...                           │
   │ ]                               │
   │                                 │
   │ ✅ Client-side validation only  │
   │    (immediate feedback)         │
   └────────────┬────────────────────┘
                │ HTTPS POST
                ▼
2. RPC FUNCTION (Server)
   ┌─────────────────────────────────┐
   │ submit_quiz(quiz_type, answers) │
   │                                 │
   │ ✅ Authenticate user            │
   │ ✅ Validate input format        │
   │ ✅ Check preconditions          │
   │ ✅ Query quiz_questions         │
   │ ✅ Query quiz_answers (PROTECTED)
   │ ✅ Calculate score server-side  │
   │ ✅ Determine pass/fail status   │
   │ ✅ Insert to assessment_results │
   │ ✅ Return evaluations           │
   └────────────┬────────────────────┘
                │ JSONB Response
                ▼
3. CLIENT SIDE (Flutter)
   ┌─────────────────────────────────┐
   │ Display results to user:        │
   │ - Score                         │
   │ - Correct/Incorrect count      │
   │ - Explanations for each Q       │
   │ - Pass/Fail status             │
   └─────────────────────────────────┘

SECURITY GUARANTEES:
✅ Client NEVER sees quiz_answers table
✅ Client CANNOT manipulate scores
✅ Server validates ALL quiz responses
✅ Tamper-proof: Score = server calculation
✅ Audit trail: assessment_results recorded
```

### Module Completion Flow (Secure Pattern)

```
1. CLIENT SIDE (Flutter)
   ┌─────────────────────────────────┐
   │ User clicks "Complete Module"   │
   │ AppController.completeModule(1) │
   └────────────┬────────────────────┘
                │ HTTPS RPC Call
                ▼
2. RPC FUNCTION (Server)
   ┌─────────────────────────────────┐
   │ complete_module(module_id)      │
   │                                 │
   │ ✅ Check prerequisites:         │
   │    - Previous module completed? │
   │    - Quiz passed >= 80%?        │
   │                                 │
   │ ✅ Insert/Update:               │
   │    user_module_progress SET     │
   │    status = 'completed'         │
   │                                 │
   │ ✅ Check auto-trigger:          │
   │    - If all 5 modules done      │
   │    - Try issue certificate      │
   └────────────┬────────────────────┘
                │ JSONB Response
                ▼
3. CLIENT SIDE (Flutter)
   ┌─────────────────────────────────┐
   │ Show completion screen          │
   │ Update local state              │
   │ Unlock next module (if any)     │
   └─────────────────────────────────┘

BYPASS PREVENTION:
❌ Cannot complete module 2 without 1
❌ Cannot complete without passing quiz
❌ Cannot INSERT directly (RLS blocks)
❌ Cannot UPDATE status to completed
✅ ALL validation happens server-side
```

---

## Future Enhancements

### Phase 5+: Security Hardening

1. **Rate Limiting Enforcement**
   - Implement pgbouncer connection pooling
   - Add Redis-based rate limiter for RPC calls
   - Graduated backoff for failed auth attempts

2. **Audit Logging**
   - Comprehensive audit_log table untuk all operations
   - Monthly export to immutable storage
   - Automatic alerts untuk suspicious patterns

3. **Data Encryption**
   - Encrypt quiz_answers at-rest menggunakan pgcrypto
   - Encrypt assessment_results scores (optional)
   - TDE (Transparent Data Encryption) untuk PostgreSQL

4. **SSL Certificate Pinning**
   - Implement di Flutter client
   - Prevent MITM attacks di untrusted networks
   - Pinning verification untuk Supabase endpoints

5. **Secure Storage**
   - flutter_secure_storage untuk token caching
   - Device-specific encryption keys
   - Biometric authentication integration

6. **Privacy Enhancements**
   - Add explicit account deletion function
   - GDPR-compliant data export
   - Privacy policy consent screen
   - PII redaction di logs

7. **Monitoring & Alerting**
   - Real-time security event detection
   - Anomaly detection (unusual quiz scores, rapid module completion)
   - Integration dengan SIEM untuk enterprise deployments

---

## Security Checklist untuk Production

Sebelum deploy ke production, pastikan:

- [ ] RLS verified active di semua 9 tabel
- [ ] quiz_answers table tidak memiliki client access
- [ ] Rate limiting configured di Supabase Auth
- [ ] All RPC functions tested dan working
- [ ] Error messages sanitized (no ERRCODE leakage)
- [ ] SSL/TLS enforced (HTTPS only)
- [ ] Secrets stored di env variables (not in code)
- [ ] Audit logging configured untuk service_role
- [ ] Privacy policy accessible dari aplikasi
- [ ] Penetration testing completed successfully
- [ ] MASVS-lite 81% compliance documented
- [ ] Security incident response plan in place

---

**Last Updated:** 2026-12-13  
**Status:** Documentation Complete  
**Next Review:** Post-deployment to production
