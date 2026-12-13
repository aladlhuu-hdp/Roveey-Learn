# SECURITY ARCHITECTURE — ROOVEYLEARN

**Tanggal Dibuat:** 13 Desember 2026  
**Referensi:** SECURITY_AUDIT_REPORT.md, SECURITY_DESIGN_NOTES.md  
**Status:** Architecture Documentation

---

## Daftar Isi

1. [High-Level Architecture](#high-level-architecture)
2. [Component Architecture](#component-architecture)
3. [Data Flow Diagrams](#data-flow-diagrams)
4. [Threat Model](#threat-model)
5. [Security Patterns Applied](#security-patterns-applied)
6. [Defense-in-Depth Layers](#defense-in-depth-layers)

---

## High-Level Architecture

### System Components

```
┌─────────────────────────────────────────────────────────────────┐
│                     RooveyLearn Application                      │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  ┌─────────────────────────┐         ┌──────────────────────┐  │
│  │   Flutter Client Layer  │         │  Mobile App (Android)│  │
│  │   - AuthService         │◄────────┤  - UI/UX Components  │  │
│  │   - ProgressService     │         │  - State Management  │  │
│  │   - LearningRepository  │         │  - Local Storage     │  │
│  │   - AppController       │         │  - Offline Features  │  │
│  └────────────┬────────────┘         └──────────────────────┘  │
│               │                                                 │
│               │ HTTPS + JWT Token                               │
│               │                                                 │
│  ┌────────────▼─────────────────────────────────────────────┐  │
│  │          Supabase Platform (Backend-as-a-Service)        │  │
│  │  ┌───────────────────┐  ┌──────────────────────────────┐ │  │
│  │  │  Supabase Auth    │  │   PostgREST API             │ │  │
│  │  │  - Email/Password │  │   - REST endpoints          │ │  │
│  │  │  - JWT Management │  │   - RPC Functions           │ │  │
│  │  │  - Session Tokens │  │   - Real-time Subscriptions │ │  │
│  │  └───────────────────┘  └──────────────────────────────┘ │  │
│  │                                                          │  │
│  │  ┌──────────────────────────────────────────────────────┐  │  │
│  │  │          PostgreSQL Database                        │  │  │
│  │  │  ┌────────────────────────────────────────────────┐ │  │  │
│  │  │  │  9 Tables with Row Level Security (RLS)       │ │  │  │
│  │  │  │  - profiles                                   │ │  │  │
│  │  │  │  - learning_modules                           │ │  │  │
│  │  │  │  - learning_materials                         │ │  │  │
│  │  │  │  - quiz_questions                             │ │  │  │
│  │  │  │  - quiz_answers (PROTECTED)                   │ │  │  │
│  │  │  │  - user_module_progress                       │ │  │  │
│  │  │  │  - assessment_results                         │ │  │  │
│  │  │  │  - simulation_attempts                        │ │  │  │
│  │  │  │  - certificates                               │ │  │  │
│  │  │  └────────────────────────────────────────────────┘ │  │  │
│  │  │                                                      │  │  │
│  │  │  ┌────────────────────────────────────────────────┐ │  │  │
│  │  │  │  5 RPC Functions (SECURITY DEFINER)           │ │  │  │
│  │  │  │  - complete_module(module_id)                 │ │  │  │
│  │  │  │  - submit_quiz(type, module_id, answers)      │ │  │  │
│  │  │  │  - issue_certificate()                        │ │  │  │
│  │  │  │  - verify_certificate(cert_number)           │ │  │  │
│  │  │  │  - handle_new_user() [trigger]                │ │  │  │
│  │  │  └────────────────────────────────────────────────┘ │  │  │
│  │  │                                                      │  │  │
│  │  │  ┌────────────────────────────────────────────────┐ │  │  │
│  │  │  │  RLS Policies (Access Control)                │ │  │  │
│  │  │  │  - Least privilege enforcement                │ │  │  │
│  │  │  │  - Row-level filtering                        │ │  │  │
│  │  │  │  - Role-based access (anon/authenticated)     │ │  │  │
│  │  │  └────────────────────────────────────────────────┘ │  │  │
│  │  └──────────────────────────────────────────────────────┘  │  │
│  └──────────────────────────────────────────────────────────┘  │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
```

---

## Component Architecture

### Authentication & Session Layer

```
┌────────────────────────────────────────────────────┐
│          Supabase Auth (Managed Service)           │
├────────────────────────────────────────────────────┤
│                                                    │
│  ┌──────────────────────────────────────────────┐ │
│  │  Email/Password Provider                     │ │
│  │  - Bcrypt hashing (server-side)             │ │
│  │  - Min 8 chars, complexity enforced         │ │
│  │  - Rate limiting: 5-10 attempts/hour        │ │
│  └──────────────────────────────────────────────┘ │
│                                                    │
│  ┌──────────────────────────────────────────────┐ │
│  │  JWT Token Management                        │ │
│  │  - Access token (15 min default)            │ │
│  │  - Refresh token (7 days default)           │ │
│  │  - Token claims: sub, email, role           │ │
│  │  - Automatic refresh on expiry              │ │
│  └──────────────────────────────────────────────┘ │
│                                                    │
│  ┌──────────────────────────────────────────────┐ │
│  │  Session Management                          │ │
│  │  - Server-side session state                │ │
│  │  - Secure session cookies (HTTPS only)      │ │
│  │  - Session invalidation on logout           │ │
│  └──────────────────────────────────────────────┘ │
│                                                    │
│  ┌──────────────────────────────────────────────┐ │
│  │  Profile Auto-Creation Trigger               │ │
│  │  - Executed on auth.users INSERT            │ │
│  │  - Creates profiles table row                │ │
│  │  - Sets name, community_name, avatar_url    │ │
│  └──────────────────────────────────────────────┘ │
│                                                    │
└────────────────────────────────────────────────────┘
```

### RPC Function Layer (Business Logic)

```
┌────────────────────────────────────────────────────┐
│     RPC Functions (SECURITY DEFINER)               │
├────────────────────────────────────────────────────┤
│                                                    │
│  complete_module(p_module_id INT)                │
│  ├─ Authenticate: auth.uid() required           │
│  ├─ Validate: Module exists & published         │
│  ├─ Check prerequisite: Previous module done    │
│  ├─ Check precondition: Quiz passed >= 80%      │
│  ├─ Execute: INSERT/UPDATE user_module_progress │
│  ├─ Check trigger: Auto-issue if 5 modules done │
│  └─ Return: JSONB {success, message, progress}  │
│                                                    │
│  submit_quiz(p_quiz_type TEXT, p_module_id INT, p_answers JSONB)
│  ├─ Authenticate: auth.uid() required           │
│  ├─ Validate: Quiz type in {pretest, module, final}
│  ├─ Validate: Answers JSONB format              │
│  ├─ Check precondition: Final requires 5 modules│
│  ├─ Check rate limit: Final max 3 attempts/24h  │
│  ├─ Query: quiz_questions (public)              │
│  ├─ Query: quiz_answers (PROTECTED, RPC-only)   │
│  ├─ Iterate: Check each answer server-side      │
│  ├─ Calculate: Score = (correct/total) * 100    │
│  ├─ Determine: is_passed = (score >= 80)        │
│  ├─ Execute: INSERT assessment_results          │
│  └─ Return: JSONB {score, is_passed, evaluations}
│                                                    │
│  issue_certificate()                             │
│  ├─ Authenticate: auth.uid() required           │
│  ├─ Check: 5 modules completed                  │
│  ├─ Check: Final quiz score >= 80%              │
│  ├─ Check: No active certificate exists         │
│  ├─ Generate: certificate_number (UUID-based)   │
│  ├─ Execute: INSERT certificates                │
│  └─ Return: JSONB {certificate_id, certificate_number}
│                                                    │
│  verify_certificate(p_certificate_number TEXT)  │
│  ├─ No authentication required (public)          │
│  ├─ Query: certificates WHERE status='active'   │
│  ├─ Sanitize: Return only public fields         │
│  └─ Return: JSONB {valid, certificate_number, participant_name, program_name, issued_at}
│                                                    │
└────────────────────────────────────────────────────┘
```

### Database Access Layer (RLS)

```
┌──────────────────────────────────────────────────────────┐
│  Row Level Security Policies (Access Control)            │
├──────────────────────────────────────────────────────────┤
│                                                          │
│  profiles (Least Privilege)                             │
│  ├─ SELECT: user_id = auth.uid() [OWN PROFILE ONLY]    │
│  ├─ INSERT: user_id = auth.uid() [OWN PROFILE ONLY]    │
│  ├─ UPDATE: user_id = auth.uid() [OWN PROFILE ONLY]    │
│  ├─ DELETE: user_id = auth.uid() [OWN PROFILE ONLY]    │
│  └─ Trigger: Protect user_id & id from modifications   │
│                                                          │
│  learning_modules (Public Read-Only)                    │
│  ├─ SELECT: status = 'published' [PUBLIC MODULES ONLY] │
│  ├─ INSERT: ❌ DENIED for anon/authenticated           │
│  ├─ UPDATE: ❌ DENIED for anon/authenticated           │
│  ├─ DELETE: ❌ DENIED for anon/authenticated           │
│  └─ Note: service_role can manage content              │
│                                                          │
│  learning_materials (Public Read-Only)                  │
│  ├─ SELECT: status = 'published' [PUBLIC MATERIALS]    │
│  ├─ INSERT: ❌ DENIED for anon/authenticated           │
│  ├─ UPDATE: ❌ DENIED for anon/authenticated           │
│  └─ DELETE: ❌ DENIED for anon/authenticated           │
│                                                          │
│  quiz_questions (Public Read-Only, No Answers)          │
│  ├─ SELECT: is_active = true [ACTIVE QUESTIONS ONLY]   │
│  │           Note: correct_option_index NOT selected   │
│  ├─ INSERT: ❌ DENIED for anon/authenticated           │
│  ├─ UPDATE: ❌ DENIED for anon/authenticated           │
│  └─ DELETE: ❌ DENIED for anon/authenticated           │
│                                                          │
│  quiz_answers (PROTECTED - RPC Only)                    │
│  ├─ SELECT: ❌ REVOKE ALL from anon/authenticated      │
│  ├─ INSERT: ❌ REVOKE ALL from anon/authenticated      │
│  ├─ UPDATE: ❌ REVOKE ALL from anon/authenticated      │
│  ├─ DELETE: ❌ REVOKE ALL from anon/authenticated      │
│  └─ Note: Only RPC functions can access via SECURITY DEFINER
│                                                          │
│  user_module_progress (User Owns Only)                  │
│  ├─ SELECT: user_id = auth.uid() [OWN PROGRESS ONLY]   │
│  ├─ INSERT: user_id = auth.uid() [OWN PROGRESS ONLY]   │
│  ├─ UPDATE: user_id = auth.uid() AND status != 'completed'
│  ├─ DELETE: user_id = auth.uid() [OWN PROGRESS ONLY]   │
│  └─ Trigger: Prevent user_id/module_id modification    │
│                                                          │
│  assessment_results (User Owns, RPC Insert)             │
│  ├─ SELECT: user_id = auth.uid() [OWN RESULTS ONLY]    │
│  ├─ INSERT: ❌ DENIED for anon/authenticated (RPC only)│
│  ├─ UPDATE: ❌ DENIED for anon/authenticated           │
│  ├─ DELETE: ❌ DENIED for anon/authenticated           │
│  └─ Note: submit_quiz() RPC function inserts           │
│                                                          │
│  simulation_attempts (User Insert-Only, Immutable)      │
│  ├─ SELECT: user_id = auth.uid() [OWN ATTEMPTS ONLY]   │
│  ├─ INSERT: user_id = auth.uid() [OWN ATTEMPTS ONLY]   │
│  ├─ UPDATE: ❌ DENIED for anon/authenticated (IMMUTABLE)
│  ├─ DELETE: ❌ DENIED for anon/authenticated (IMMUTABLE)
│  └─ Note: Audit trail - cannot be modified             │
│                                                          │
│  certificates (User Owns, RPC Insert)                   │
│  ├─ SELECT: user_id = auth.uid() [OWN CERTIFICATES]    │
│  ├─ INSERT: ❌ DENIED for anon/authenticated (RPC only)│
│  ├─ UPDATE: ❌ DENIED for anon/authenticated           │
│  ├─ DELETE: ❌ DENIED for anon/authenticated           │
│  └─ Note: issue_certificate() RPC function inserts    │
│                                                          │
└──────────────────────────────────────────────────────────┘
```

---

## Data Flow Diagrams

### Authentication Flow

```
┌─────────────────────────────┐
│  User Registration/Login    │
└──────────────┬──────────────┘
               │
               ▼
┌─────────────────────────────────────────────────┐
│  Flutter: AuthService.register() / signIn()     │
│  - Validate input (email, password)             │
│  - Call Supabase.auth.signUp() / signInWithPassword()
└──────────────┬──────────────────────────────────┘
               │ HTTPS
               ▼
┌─────────────────────────────────────────────────┐
│  Supabase Auth                                  │
│  - Hash password with bcrypt (cost = 12)       │
│  - Create auth.users record                    │
│  - Generate JWT token (access + refresh)       │
└──────────────┬──────────────────────────────────┘
               │ Trigger: on_auth_user_created
               ▼
┌─────────────────────────────────────────────────┐
│  PostgreSQL Trigger: handle_new_user()          │
│  - Extract name from raw_user_meta_data        │
│  - Insert into profiles table                  │
│  - Set community_name, avatar_url              │
│  - Return NEW                                  │
└──────────────┬──────────────────────────────────┘
               │ JWT Token Response
               ▼
┌─────────────────────────────┐
│  Flutter: Store JWT Token   │
│  - Supabase session manager │
│  - Used for all RPC calls   │
└─────────────────────────────┘

LOGOUT FLOW:
┌─────────────────────────────┐
│  Flutter: signOut()         │
└──────────────┬──────────────┘
               │ HTTPS
               ▼
┌─────────────────────────────────────────────────┐
│  Supabase Auth: Invalidate session              │
│  - Clear JWT tokens                            │
│  - Revoke refresh token                        │
└──────────────┬──────────────────────────────────┘
               │ Clear local state
               ▼
┌─────────────────────────────┐
│  Flutter: Clear local state │
│  - Remove profile data      │
│  - Clear cached credentials │
│  - Reset UI                 │
└─────────────────────────────┘
```

### Quiz Submission Flow (Secure Pattern)

```
CLIENT SIDE:
┌────────────────────────────────────┐
│  User selects quiz answers         │
│  answers = [                       │
│    {question_id, selected_option}  │
│    ...                             │
│  ]                                 │
└──────────────┬─────────────────────┘
               │
               ▼
┌────────────────────────────────────┐
│  Client-side Validation            │
│  - Check all questions answered    │
│  - Format validation               │
│  - User feedback (immediate)       │
└──────────────┬─────────────────────┘
               │ HTTPS POST
               ▼

SERVER SIDE:
┌────────────────────────────────────┐
│  submit_quiz RPC Function          │
│  - Authenticate: auth.uid()        │
│  - Validate: Quiz type, module_id  │
│  - Validate: Answers format        │
└──────────────┬─────────────────────┘
               │
               ▼
┌────────────────────────────────────┐
│  Business Logic Validation         │
│  - Check prerequisites (5 modules) │
│  - Rate limit check (max 3/24h)    │
│  - Query quiz_questions (active)   │
│  - Query quiz_answers (PROTECTED)  │
└──────────────┬─────────────────────┘
               │
               ▼
┌────────────────────────────────────┐
│  Score Calculation (Server-Side)   │
│  FOR EACH question:                │
│    - Get correct answer            │
│    - Compare with user answer      │
│    - Track correct count           │
│  - Calculate: score = (correct/total)*100
│  - Determine: is_passed = (score >= 80)
└──────────────┬─────────────────────┘
               │
               ▼
┌────────────────────────────────────┐
│  Persist Results                   │
│  - INSERT assessment_results       │
│    - user_id                       │
│    - assessment_type               │
│    - score, correct_answers        │
│    - is_passed                     │
│    - submitted_answers (JSONB)     │
└──────────────┬─────────────────────┘
               │
               ▼
┌────────────────────────────────────┐
│  Build Response                    │
│  - Collect question evaluations    │
│  - Include explanations            │
│  - Return: {score, is_passed,      │
│      evaluations: [                │
│        {question_id, correct_option,
│         is_correct, explanation}   │
│      ]}                            │
└──────────────┬─────────────────────┘
               │ JSONB Response
               ▼

CLIENT SIDE:
┌────────────────────────────────────┐
│  Receive Results                   │
│  - Update local state              │
│  - Display score & pass/fail       │
│  - Show explanations               │
│  - Unlock next content             │
└────────────────────────────────────┘

SECURITY GUARANTEES:
✅ Client NEVER sees quiz_answers
✅ Score calculated server-side
✅ Tamper-proof (signature: server)
✅ Auditable (assessment_results logged)
✅ No client-side manipulation possible
```

---

## Threat Model

### Identified Threats & Mitigations

| Threat | Risk | Mitigation | Status |
|---|---|---|---|
| **Unauthorized Data Access** | High | RLS policies restrict row access to owner only | ✅ MITIGATED |
| **Quiz Answer Tampering** | High | quiz_answers table REVOKE ALL from client, RPC-only access | ✅ MITIGATED |
| **Score Manipulation** | High | Score calculated server-side, never client-side | ✅ MITIGATED |
| **Module Bypass** | High | Prerequisite validation in complete_module() RPC | ✅ MITIGATED |
| **Certificate Forgery** | High | issue_certificate() validates all conditions server-side | ✅ MITIGATED |
| **SQL Injection** | High | Parameterized queries, no string interpolation | ✅ MITIGATED |
| **Brute Force Auth** | Medium | Rate limiting 5-10 attempts/hour per email | ⚠️ CONFIGURED |
| **Session Hijacking** | Medium | HTTPS + JWT tokens + automatic refresh | ✅ MITIGATED |
| **Man-in-the-Middle (MITM)** | Medium | HTTPS enforced, TLS 1.2+ | ✅ MITIGATED |
| **Information Disclosure** | Medium | Error messages sanitized, no ERRCODE leakage | ⚠️ PARTIAL |
| **Insecure Deserialization** | Low | JSONB validation, type checking | ✅ MITIGATED |
| **Privilege Escalation** | Low | SECURITY DEFINER functions validate privilege | ✅ MITIGATED |
| **Denial of Service (DoS)** | Low | Rate limiting, database timeouts | ⚠️ CONFIGURED |

---

## Security Patterns Applied

### 1. Defense-in-Depth

```
Layer 1: Client-side Validation
├─ Input format checking
├─ Immediate user feedback
└─ Prevents obvious errors

Layer 2: API Validation (RPC Functions)
├─ Parameter validation
├─ Business logic enforcement
├─ Precondition checking
└─ SECURITY DEFINER execution

Layer 3: Database Access Control (RLS)
├─ Row-level filtering
├─ Role-based access
├─ Protected tables (REVOKE ALL)
└─ Trigger-based protection

Layer 4: Encryption & Transport
├─ HTTPS/TLS for all communication
├─ Password hashing (bcrypt)
├─ JWT token management
└─ Session security
```

### 2. Principle of Least Privilege

```
Role: anon (Unauthenticated)
├─ Can: READ published modules/materials
├─ Can: READ active quiz questions (no answers)
├─ Can: Call verify_certificate() RPC
└─ Cannot: Access user data, assessments, certificates

Role: authenticated (Logged-in User)
├─ Can: READ own profile, progress, assessments
├─ Can: INSERT/UPDATE own progress (via RPC)
├─ Can: CALL submit_quiz, complete_module, issue_certificate
└─ Cannot: Access other users' data, modify quiz_answers

Role: service_role (Backend Admin)
├─ Can: ALL operations (seed data, maintenance)
├─ Note: FORCE ROW LEVEL SECURITY = false (intentional)
└─ Requires: Separate secure key management
```

### 3. Secure-by-Default Configuration

```
✅ RLS Enabled: ALL 9 tables
✅ Protected Tables: quiz_answers with REVOKE ALL
✅ SECURITY DEFINER: ALL 5 RPC functions
✅ HTTPS Only: All Supabase communication
✅ Parameter Binding: No string interpolation
✅ Input Validation: Format, type, bounds checking
✅ Error Handling: Sanitized messages
✅ Session Management: Server-side JWT
✅ Rate Limiting: Configured on auth endpoints
✅ Audit Trail: Immutable simulation_attempts log
```

### 4. Separation of Concerns

```
Client Responsibility:
├─ User input collection
├─ Client-side validation
├─ Local state management
└─ UI rendering

Server Responsibility:
├─ Authentication & authorization
├─ Business logic enforcement
├─ Data persistence
├─ Audit logging
└─ Security policy enforcement

Database Responsibility:
├─ Access control (RLS)
├─ Data integrity (constraints)
├─ Immutability (audit logs)
└─ Performance (indices)
```

---

## Defense-in-Depth Layers

### Complete Security Stack

```
┌─────────────────────────────────────────────────────────┐
│ LAYER 1: NETWORK SECURITY                              │
├─────────────────────────────────────────────────────────┤
│ - HTTPS/TLS 1.2+ enforcement                            │
│ - Certificate validation                               │
│ - Secure headers (HSTS, etc.)                           │
│ - DDoS protection (Supabase CDN)                        │
└─────────────────────────────────────────────────────────┘
                            ▼
┌─────────────────────────────────────────────────────────┐
│ LAYER 2: APPLICATION SECURITY (Flutter Client)         │
├─────────────────────────────────────────────────────────┤
│ - Input validation & sanitization                       │
│ - Client-side error handling                            │
│ - Secure credential storage (Supabase session)          │
│ - Sensitive data not logged                             │
└─────────────────────────────────────────────────────────┘
                            ▼
┌─────────────────────────────────────────────────────────┐
│ LAYER 3: API SECURITY (RPC Functions)                  │
├─────────────────────────────────────────────────────────┤
│ - Authentication enforcement (auth.uid())              │
│ - Parameter validation & type checking                  │
│ - Business logic enforcement (preconditions)            │
│ - Rate limiting (attempt throttling)                    │
│ - Error handling (safe error messages)                  │
│ - Audit logging (operation tracking)                    │
│ - SECURITY DEFINER privilege escalation                 │
└─────────────────────────────────────────────────────────┘
                            ▼
┌─────────────────────────────────────────────────────────┐
│ LAYER 4: DATABASE ACCESS CONTROL (RLS)                 │
├─────────────────────────────────────────────────────────┤
│ - Row-level filtering (user_id = auth.uid())            │
│ - Protected tables (REVOKE ALL from client)             │
│ - Role-based access (anon/authenticated/service_role)   │
│ - Trigger-based protection (key immutability)           │
│ - Constraint validation (CHECK, UNIQUE, etc.)           │
└─────────────────────────────────────────────────────────┘
                            ▼
┌─────────────────────────────────────────────────────────┐
│ LAYER 5: DATA SECURITY (Encryption & Storage)          │
├─────────────────────────────────────────────────────────┤
│ - Password hashing (bcrypt, cost=12)                    │
│ - Encrypted connections (all data in-transit)           │
│ - Secure session storage (server-side)                  │
│ - Immutable audit logs (simulation_attempts)            │
│ - Backups (encrypted at-rest via Supabase)              │
└─────────────────────────────────────────────────────────┘
                            ▼
┌─────────────────────────────────────────────────────────┐
│ LAYER 6: INCIDENT RESPONSE & MONITORING                │
├─────────────────────────────────────────────────────────┤
│ - Security audit logs                                   │
│ - Anomaly detection (unusual patterns)                  │
│ - Alert notifications (escalation)                      │
│ - Incident response plan (documented)                   │
│ - Recovery procedures (backups tested)                  │
└─────────────────────────────────────────────────────────┘
```

---

**Document Version:** 1.0  
**Last Updated:** 2026-12-13  
**Status:** Complete  
**Next Review:** Post-deployment to production
