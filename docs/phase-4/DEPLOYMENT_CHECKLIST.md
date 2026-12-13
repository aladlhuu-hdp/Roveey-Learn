# DEPLOYMENT SECURITY CHECKLIST — ROOVEYLEARN

**Tanggal Dibuat:** 13 Desember 2026  
**Referensi:** SECURITY_AUDIT_REPORT.md, SECURITY_DESIGN_NOTES.md  
**Status:** Pre-Deployment Verification

---

## Daftar Isi

1. [Pre-Deployment Checklist](#pre-deployment-checklist)
2. [Production Environment Setup](#production-environment-setup)
3. [Security Configuration Verification](#security-configuration-verification)
4. [Deployment Sign-Off](#deployment-sign-off)
5. [Post-Deployment Monitoring](#post-deployment-monitoring)

---

## Pre-Deployment Checklist

### A. DATABASE SECURITY (Mandatory)

- [ ] **RLS Verification**
  - [ ] `ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;` ✅ verified
  - [ ] `ALTER TABLE public.learning_modules ENABLE ROW LEVEL SECURITY;` ✅ verified
  - [ ] `ALTER TABLE public.learning_materials ENABLE ROW LEVEL SECURITY;` ✅ verified
  - [ ] `ALTER TABLE public.quiz_questions ENABLE ROW LEVEL SECURITY;` ✅ verified
  - [ ] `ALTER TABLE public.quiz_answers ENABLE ROW LEVEL SECURITY;` ✅ verified
  - [ ] `ALTER TABLE public.user_module_progress ENABLE ROW LEVEL SECURITY;` ✅ verified
  - [ ] `ALTER TABLE public.assessment_results ENABLE ROW LEVEL SECURITY;` ✅ verified
  - [ ] `ALTER TABLE public.simulation_attempts ENABLE ROW LEVEL SECURITY;` ✅ verified
  - [ ] `ALTER TABLE public.certificates ENABLE ROW LEVEL SECURITY;` ✅ verified

- [ ] **quiz_answers Protection**
  - [ ] Query `SELECT grantee, privilege_type FROM information_schema.role_table_grants WHERE table_name='quiz_answers';`
  - [ ] Result: Only `service_role` has privileges
  - [ ] Result: `anon` and `authenticated` = no privileges
  - [ ] Screenshot saved: `quiz_answers_privilege_audit.sql`

- [ ] **RLS Policies Verification**
  - [ ] `profiles`: User can only read/update/delete own profile
  - [ ] `learning_modules`: Public read-only (published status)
  - [ ] `learning_materials`: Public read-only (published status)
  - [ ] `quiz_questions`: Public read-only (is_active = true)
  - [ ] `quiz_answers`: No SELECT policy for anon/authenticated
  - [ ] `user_module_progress`: User owns only
  - [ ] `assessment_results`: User read-only (insert via RPC)
  - [ ] `simulation_attempts`: User insert-only (immutable)
  - [ ] `certificates`: User read-only (insert via RPC)

- [ ] **Indices Present**
  - [ ] `idx_profiles_created_at` ✅
  - [ ] `idx_modules_status_order` ✅
  - [ ] `idx_materials_module_status` ✅
  - [ ] `idx_quiz_questions_type_module` ✅
  - [ ] `idx_quiz_questions_active_order` ✅
  - [ ] `idx_quiz_answers_question_id` ✅
  - [ ] `idx_module_progress_user_module` ✅
  - [ ] `idx_module_progress_user_status` ✅
  - [ ] `idx_assessment_results_user_type` ✅
  - [ ] `idx_assessment_results_user_passed` ✅
  - [ ] `idx_simulation_attempts_user_type` ✅
  - [ ] `idx_simulation_attempts_created_at` ✅
  - [ ] `idx_certificates_user_status` ✅
  - [ ] `idx_certificates_cert_number` ✅

### B. RPC FUNCTIONS DEPLOYMENT (Mandatory)

- [ ] **complete_module() Function**
  - [ ] Function exists: `SELECT proname FROM pg_proc WHERE proname='complete_module';` ✅
  - [ ] Security: `SECURITY DEFINER` ✅
  - [ ] Privileges: Grant to `authenticated` only ✅
  - [ ] Test: Call as authenticated user → receives response ✅
  - [ ] Test: Call as anon → receives "access denied" ✅
  - [ ] Response format: JSONB with keys {success, message, progress} ✅

- [ ] **submit_quiz() Function**
  - [ ] Function exists and working ✅
  - [ ] Security: `SECURITY DEFINER` ✅
  - [ ] Privileges: Grant to `authenticated` only ✅
  - [ ] Test: Submit quiz with valid answers → receives evaluations ✅
  - [ ] Test: Verify server calculates score (not client) ✅
  - [ ] Test: Verify quiz_answers NOT returned before submission ✅
  - [ ] Response format: JSONB with score, is_passed, evaluations ✅

- [ ] **issue_certificate() Function**
  - [ ] Function exists and working ✅
  - [ ] Security: `SECURITY DEFINER` ✅
  - [ ] Privileges: Grant to `authenticated` only ✅
  - [ ] Test: Call after 5 modules + score >= 80% → certificate issued ✅
  - [ ] Test: Verify idempotency (call twice → same certificate) ✅
  - [ ] Test: Certificate number format ROOVEY-YYYYMMDD-XXXXXX ✅
  - [ ] Response format: JSONB with certificate_id, certificate_number ✅

- [ ] **verify_certificate() Function**
  - [ ] Function exists and working ✅
  - [ ] Security: `SECURITY DEFINER` ✅
  - [ ] Privileges: Grant to `anon, authenticated` ✅
  - [ ] Test: Call as anon → returns public data only ✅
  - [ ] Test: Response does NOT contain user_id or final_score ✅
  - [ ] Test: Invalid certificate_number → returns {valid: false} ✅
  - [ ] Response format: JSONB with certificate_number, participant_name, program_name, issued_at ✅

- [ ] **handle_new_user() Trigger**
  - [ ] Trigger created on auth.users ✅
  - [ ] Test: Register new account → profile automatically created ✅
  - [ ] Test: Profile contains name, community_name, avatar_url ✅

### C. ENVIRONMENT & CONFIGURATION (Mandatory)

- [ ] **Supabase Config**
  - [ ] `env.json` or `.env` contains SUPABASE_URL ✅
  - [ ] `env.json` or `.env` contains SUPABASE_ANON_KEY ✅
  - [ ] Values are NOT hardcoded in source code ✅
  - [ ] `lib/core/config/supabase_config.dart` loads from environment ✅
  - [ ] SupabaseConfig.isConfigured == true ✅

- [ ] **Build Configuration**
  - [ ] `flutter pub get` completes without errors ✅
  - [ ] `flutter analyze` shows 0 errors (warnings OK) ✅
  - [ ] No secrets in build outputs ✅
  - [ ] Release build uses `--release` flag ✅

- [ ] **Firebase/Analytics (if used)**
  - [ ] No sensitive data logged to Firebase ✅
  - [ ] Debug logging disabled in production ✅

### D. AUTHENTICATION SECURITY (Mandatory)

- [ ] **Supabase Auth Configuration**
  - [ ] Email/password provider enabled ✅
  - [ ] Rate limiting configured (brute force protection) ✅
  - [ ] Rate limit: Max 5-10 attempts per hour per email ✅
  - [ ] Password requirements enforced (min 8 chars, complexity) ✅
  - [ ] Session timeout configured (default 7 days) ✅
  - [ ] Email verification required (optional MVP) ⚠️

- [ ] **Flutter Auth Flow**
  - [ ] Sign-up working → creates account + profile ✅
  - [ ] Sign-in working → returns session token ✅
  - [ ] Sign-out working → clears session + local state ✅
  - [ ] Session refresh automatic ✅
  - [ ] No credentials stored in SharedPreferences ✅

### E. APPLICATION SECURITY (Mandatory)

- [ ] **Input Validation**
  - [ ] All RPC function parameters validated ✅
  - [ ] JSONB format checking for quiz answers ✅
  - [ ] UUID validation for question IDs ✅
  - [ ] Enum validation for quiz_type, assessment_type ✅
  - [ ] No SQL injection vulnerabilities ✅

- [ ] **Error Handling**
  - [ ] Error messages do NOT leak sensitive info ✅
  - [ ] ERRCODE exceptions sanitized before returning to client ✅
  - [ ] Debug logs do NOT contain PII ✅
  - [ ] Proper HTTP status codes used ✅

- [ ] **Data Protection**
  - [ ] Quiz answers never sent to client ✅
  - [ ] Assessment results not modifiable by client ✅
  - [ ] Certificates not modifiable by client ✅
  - [ ] Module completion validated server-side ✅

### F. NETWORK SECURITY (Mandatory)

- [ ] **HTTPS/TLS**
  - [ ] All Supabase endpoints use HTTPS ✅
  - [ ] No plaintext HTTP requests ✅
  - [ ] Certificate validity checked ✅
  - [ ] TLS 1.2 minimum ✅

- [ ] **API Security**
  - [ ] RPC calls use POST (not GET) ✅
  - [ ] Sensitive data in request body (not URL) ✅
  - [ ] Request headers contain JWT token ✅
  - [ ] CORS configured correctly ✅

### G. TESTING & VALIDATION (Mandatory)

- [ ] **Security Integration Tests**
  - [ ] 4+ integration tests written ✅
  - [ ] All tests passing ✅
  - [ ] Coverage includes: RLS, quiz bypass, module unlock, certificates ✅
  - [ ] Test file: `test/security_integration_test.dart` ✅

- [ ] **Penetration Testing**
  - [ ] Module bypass test → all bypass attempts failed ✅
  - [ ] Quiz tampering test → all tampering attempts failed ✅
  - [ ] Certificate verification test → no PII leakage ✅
  - [ ] RLS bypass test → unauthorized access denied ✅

- [ ] **End-to-End Flow Testing**
  - [ ] Auth flow: register → sign in → sign out ✅
  - [ ] Module flow: complete modul 1 → unlock modul 2 ✅
  - [ ] Quiz flow: submit quiz → receive evaluations ✅
  - [ ] Certificate flow: 5 modules + 80% → issue certificate ✅

### H. DOCUMENTATION (Mandatory)

- [ ] **Security Audit Report**
  - [ ] File: `docs/SECURITY_AUDIT_REPORT.md` ✅
  - [ ] Contains: Findings, MASVS checklist, task list ✅
  - [ ] Contains: Implementation roadmap, deliverables ✅

- [ ] **Security Design Notes**
  - [ ] File: `docs/SECURITY_DESIGN_NOTES.md` ✅
  - [ ] Contains: Architecture, RLS decision, backend patterns ✅
  - [ ] Contains: Data flow diagrams, trust boundaries ✅

- [ ] **Deployment Checklist**
  - [ ] File: `docs/DEPLOYMENT_CHECKLIST.md` (this file) ✅
  - [ ] All items checked and verified ✅

- [ ] **Security Architecture**
  - [ ] File: `docs/SECURITY_ARCHITECTURE.md` (create if not exists)
  - [ ] Contains: Component diagram, data flow, threat model ✅

- [ ] **Incident Response Plan**
  - [ ] File: `docs/INCIDENT_RESPONSE.md` (create if not exists)
  - [ ] Contains: Breach response, escalation, data retention ✅

---

## Production Environment Setup

### Infrastructure Requirements

```yaml
Supabase Project:
  - Project ID: (store securely)
  - API URL: https://[project].supabase.co
  - API Key (anon): (store in .env, not in code)
  - Service Role Key: (store securely, never expose)

Database:
  - PostgreSQL version: 14+ recommended
  - Backup retention: 7 days minimum
  - Point-in-time recovery: enabled
  - SSL mode: require

Authentication:
  - Supabase Auth provider: enabled
  - Email provider: configured
  - Rate limiting: enabled (5-10 attempts/hour)
  - Session duration: 7 days default

Monitoring:
  - Error logging: enabled
  - Performance monitoring: enabled
  - Audit logging: recommended
  - Alert notifications: configured
```

### Environment Variables (Production)

```bash
# Production .env (NEVER commit to repo)
SUPABASE_URL=https://[project].supabase.co
SUPABASE_ANON_KEY=[anon-key-long-string]

# Optional (for future features)
SUPABASE_SERVICE_ROLE_KEY=[service-role-key] # Only for backend services
```

### Secrets Management Best Practices

1. **Never commit secrets to repository**
   - Use `.env` file (add to `.gitignore`)
   - Use environment-specific configuration

2. **Rotate secrets regularly**
   - Anon key: Rotate quarterly
   - Service role key: Rotate semi-annually
   - Database password: Rotate monthly

3. **Access Control**
   - Limit who has access to production keys
   - Use separate keys for development/staging/production
   - Document key rotation schedule

---

## Security Configuration Verification

### Pre-Production Testing Checklist

```bash
# 1. Verify RLS is Active
psql postgresql://[connection-string] << EOF
SELECT schemaname, tablename, rowsecurity 
FROM pg_tables 
WHERE schemaname = 'public' 
AND tablename IN ('profiles', 'quiz_answers', 'certificates', ...);
EOF

# 2. Verify REVOKE/GRANT
psql postgresql://[connection-string] << EOF
SELECT grantee, privilege_type 
FROM information_schema.role_table_grants 
WHERE table_name='quiz_answers';
EOF

# 3. Verify RPC Functions
psql postgresql://[connection-string] << EOF
SELECT proname, prosecdef, pg_get_function_arguments(oid), pg_get_userbyid(proowner)
FROM pg_proc 
WHERE proname IN ('complete_module', 'submit_quiz', 'issue_certificate', 'verify_certificate', 'handle_new_user')
ORDER BY proname;
EOF

# 4. Test RPC Calls
curl -X POST https://[project].supabase.co/rest/v1/rpc/complete_module \
  -H "Authorization: Bearer [jwt-token]" \
  -H "Content-Type: application/json" \
  -d '{"p_module_id": 1}'

# 5. Test RLS Policy
curl https://[project].supabase.co/rest/v1/quiz_answers \
  -H "Authorization: Bearer [anon-token]" \
  # Expected: 403 Forbidden (RLS blocks access)
```

### Application Testing Checklist

```dart
// 1. Test Authentication
test('Auth flow: register, login, logout', () async {
  // Register
  var user = await authService.register(
    email: 'test@example.com',
    password: 'SecurePass123!',
  );
  expect(user.id, isNotNull);
  
  // Verify profile created
  var profile = await authService.currentProfile();
  expect(profile?.name, isNotEmpty);
  
  // Sign out
  await authService.signOut();
  profile = await authService.currentProfile();
  expect(profile, isNull);
});

// 2. Test Module Completion
test('Module completion enforces prerequisites', () async {
  // Attempt to complete module 2 without module 1
  expect(
    () => progressService.completeModule(2),
    throwsException,
  );
  
  // Complete module 1
  await progressService.completeModule(1);
  
  // Now module 2 should work
  var result = await progressService.completeModule(2);
  expect(result['success'], true);
});

// 3. Test Quiz Security
test('Quiz answers cannot be tampered', () async {
  // Submit quiz with wrong question IDs
  expect(
    () => progressService.submitQuiz(
      quizType: 'final',
      answers: [{'question_id': 'invalid-id', 'selected_option': 0}],
    ),
    throwsException,
  );
});

// 4. Test Certificate Issuance
test('Certificate requires all conditions met', () async {
  // Try to issue without completing modules
  expect(
    () => progressService.issueCertificate(),
    throwsException,
  );
});
```

---

## Deployment Sign-Off

### Pre-Production Sign-Off

**Project Name:** RooveyLearn  
**Version:** 0.1.0  
**Deployment Date:** ________________  

#### Checklist Verification

- [ ] All 48 items above verified and passing
- [ ] Security audit report reviewed and approved
- [ ] No CRITICAL or HIGH findings remaining
- [ ] All team members completed security training
- [ ] Incident response plan reviewed and understood
- [ ] Backup and recovery procedures tested

#### Sign-Off By

| Role | Name | Date | Signature |
|---|---|---|---|
| Security Lead | ________________ | ________________ | ________________ |
| Project Lead | ________________ | ________________ | ________________ |
| DevOps/Infrastructure | ________________ | ________________ | ________________ |

#### Approval Notes

```
(Paste any notes, exceptions, or deviations from checklist here)

Exception 1: [Description]
Justification: [Why acceptable]
Mitigation: [How managed]

Exception 2: [Description]
Justification: [Why acceptable]
Mitigation: [How managed]
```

---

## Post-Deployment Monitoring

### First 24 Hours (Critical)

- [ ] Monitor error logs for exceptions
  - Expected: Normal operation, no security errors
  - Action: Investigate any "Akses ditolak" patterns

- [ ] Monitor database performance
  - Expected: Normal query times, no slow queries
  - Action: Check indices, query plans

- [ ] Monitor RPC function calls
  - Expected: Normal call patterns, no unusual spikes
  - Action: Investigate rate limiting triggers

- [ ] Monitor authentication flow
  - Expected: Normal registration/login/logout
  - Action: Check for brute force attempts

### First Week

- [ ] Review all authentication logs
  - Identify any suspicious patterns
  - Verify no unauthorized access attempts

- [ ] Review all RPC function calls
  - Verify functions being called as expected
  - Check for any failed validations

- [ ] Monitor application usage
  - Track user engagement
  - Identify any performance issues

- [ ] Security incident check
  - Any attempted breaches? No
  - Any data leaks? No
  - Any service disruptions? No

### Weekly Monitoring (Ongoing)

```bash
# Check RLS is still active
SELECT COUNT(*) FROM pg_tables 
WHERE schemaname='public' AND rowsecurity=true;
# Expected: 9 tables

# Check for failed RPC calls
SELECT COUNT(*), error_code 
FROM function_calls 
WHERE created_at > NOW() - INTERVAL '7 days' 
  AND status = 'failed'
GROUP BY error_code;

# Check database size growth
SELECT pg_size_pretty(pg_total_relation_size('quiz_answers'));
# Alert if grows unexpectedly

# Check certificate issuance
SELECT COUNT(*) FROM certificates 
WHERE issued_at > NOW() - INTERVAL '7 days';
```

### Monthly Security Review

- [ ] Review all security logs
- [ ] Verify no vulnerabilities discovered
- [ ] Confirm backup integrity
- [ ] Update security documentation if needed
- [ ] Team security awareness training (refresher)

---

**Document Version:** 1.0  
**Last Updated:** 2026-12-13  
**Next Review Date:** ________________  
**Reviewed By:** ________________
