# INCIDENT RESPONSE PLAN — ROOVEYLEARN

**Tanggal Dibuat:** 13 Desember 2026  
**Referensi:** SECURITY_AUDIT_REPORT.md, SECURITY_ARCHITECTURE.md  
**Status:** Incident Response Documentation

---

## Daftar Isi

1. [Incident Response Overview](#incident-response-overview)
2. [Contact & Escalation](#contact--escalation)
3. [Incident Classification](#incident-classification)
4. [Response Procedures](#response-procedures)
5. [Data Breach Protocol](#data-breach-protocol)
6. [Post-Incident Analysis](#post-incident-analysis)
7. [Data Retention & Compliance](#data-retention--compliance)

---

## Incident Response Overview

### Purpose

Dokumen ini mendefinisikan prosedur untuk mendeteksi, merespons, dan memulihkan dari security incidents pada RooveyLearn. Tujuannya adalah:

1. **Minimize Impact** — Kurangi durasi dan dampak dari incident
2. **Contain Threat** — Isolasi masalah untuk mencegah penyebaran
3. **Investigate Root Cause** — Pahami apa yang terjadi dan kenapa
4. **Implement Fixes** — Perbaiki kerentanan yang ditemukan
5. **Document Lessons** — Pelajari untuk mencegah di masa depan
6. **Maintain Compliance** — Patuhi kewajiban hukum dan regulasi

### Scope

Incident response plan ini mencakup:

- Security breaches (unauthorized access, data theft)
- Data integrity issues (data tampering, corruption)
- Availability incidents (DoS, outages)
- Configuration errors (exposed secrets, wrong permissions)
- Malicious activity (hacking attempts, exploits)
- Accidental exposure (misconfigured storage, logging errors)

---

## Contact & Escalation

### Incident Response Team

| Role | Name | Email | Phone | On-Call |
|---|---|---|---|---|
| **Security Lead** | ________________ | ________________ | ________________ | ________________ |
| **Project Lead** | ________________ | ________________ | ________________ | ________________ |
| **DevOps/Infrastructure** | ________________ | ________________ | ________________ | ________________ |
| **Database Administrator** | ________________ | ________________ | ________________ | ________________ |
| **Legal/Compliance** | ________________ | ________________ | ________________ | ________________ |

### Escalation Path

```
LEVEL 1: Initial Detection
├─ Who: DevOps, Security team
├─ Action: Assess severity
└─ Time: Immediate

LEVEL 2: Team Notification (if Severity >= Medium)
├─ Who: Security Lead, Project Lead
├─ Action: Activate incident response
├─ Notify: DevOps, Database Admin, Legal
└─ Time: Within 15 minutes

LEVEL 3: Leadership Notification (if Severity = High/Critical)
├─ Who: Executive sponsor
├─ Action: Business impact assessment
├─ Notify: Management, stakeholders
└─ Time: Within 1 hour

LEVEL 4: External Notification (if Data Breach Confirmed)
├─ Who: Legal/Compliance team
├─ Action: Assess notification requirements
├─ Notify: Affected users, regulators (if required)
└─ Time: Per regulatory requirements (typically 72 hours)
```

### Communication Channels

- **Immediate Alert:** Slack #security-incidents channel
- **War Room:** Microsoft Teams call (link: ________________)
- **Documentation:** Shared incident tracking system (link: ________________)
- **Updates:** Email summary at start, mid-point, resolution

---

## Incident Classification

### Severity Levels

#### SEVERITY LEVEL 1: CRITICAL
- **Definition:** Active compromise of authentication, widespread data breach, or service outage
- **Examples:**
  - Unauthorized access to quiz_answers table
  - Attacker creating fake certificates
  - Attackers bulk-modifying assessment scores
  - Service completely down (all users affected)
- **Response Time:** Immediate (within minutes)
- **Team:** Full incident response team
- **Escalation:** Level 3 (executives) + Level 4 (external)

#### SEVERITY LEVEL 2: HIGH
- **Definition:** Potential security issue affecting significant user segment or sensitive data
- **Examples:**
  - One user's profile data leaked
  - Rate limiting not working (potential brute force)
  - RLS policy incorrectly configured
  - Exposed database credentials in logs
- **Response Time:** Urgent (within 30 minutes)
- **Team:** Security Lead, Project Lead, DevOps
- **Escalation:** Level 2 (team) + Level 3 (leadership)

#### SEVERITY LEVEL 3: MEDIUM
- **Definition:** Security issue with limited impact, non-critical systems affected
- **Examples:**
  - Error messages leaking technical info
  - Unpatched third-party dependency
  - Configuration drift detected
  - Failed backup detected
- **Response Time:** Timely (within 4 hours)
- **Team:** Security Lead, assigned developer
- **Escalation:** Level 2 (team notification)

#### SEVERITY LEVEL 4: LOW
- **Definition:** Minor security issue, no immediate user impact
- **Examples:**
  - SSL certificate expiring in 3+ months
  - Weak password policy on test account
  - Non-essential security warning from scanner
  - Documentation update needed
- **Response Time:** Standard (within 1-2 weeks)
- **Team:** Assigned developer
- **Escalation:** Level 1 (logging only)

---

## Response Procedures

### Phase 1: DETECT & ASSESS (0-15 minutes)

#### Indicators of Compromise (IOC)

```
System Monitoring:
✓ Database query slowdowns (potential DoS)
✓ Unusual RPC function call patterns
✓ High failed authentication attempts
✓ Large data exports (quiz_answers, assessment_results)
✓ Service unavailability alerts
✓ Backup failures

Application Monitoring:
✓ Sudden spike in error rates
✓ 500 errors from RPC functions
✓ Connection pool exhaustion
✓ Memory/CPU spikes

User Reports:
✓ "I can see other users' data"
✓ "My scores changed without submitting quiz"
✓ "Cannot login to my account"
✓ "Received certificate I didn't earn"
✓ "Saw error messages with SQL code"

Security Alerts:
✓ Failed RLS policy enforcement
✓ Unauthorized table access attempts
✓ Anomalous data modification patterns
✓ Failed intrusion detection alerts
```

#### Assessment Steps

1. **Identify what happened:**
   ```
   - What system is affected?
   - What data is involved?
   - How many users impacted?
   - When was it first detected?
   - Is it ongoing or contained?
   ```

2. **Determine scope:**
   ```
   - How much data accessed/modified?
   - Which tables compromised?
   - How long was access possible?
   - Are other systems affected?
   ```

3. **Assign severity:**
   ```
   - Is authentication compromised? → Severity 1
   - Is sensitive data exposed? → Severity 1-2
   - Is service down? → Severity 1
   - Is single user affected? → Severity 2-3
   - Is config issue? → Severity 3-4
   ```

4. **Activate response:**
   ```
   - Notify appropriate team members (based on severity)
   - Create incident ticket with details
   - Start incident log (timestamp everything)
   - Set up war room if severity >= 2
   ```

**Documentation:** Create ticket in incident tracking system with:
- Incident ID (timestamp-based, e.g., INC-20261213-001)
- Severity level
- Initial description
- Assigned responders
- Timeline of events

---

### Phase 2: CONTAIN (15-60 minutes)

#### Containment Actions by Severity

**SEVERITY 1 (CRITICAL):**

```
Immediate Actions (within 5 minutes):
1. [ ] Isolate affected service/database if possible
2. [ ] Revoke compromised credentials
3. [ ] Enable enhanced logging
4. [ ] Snapshot current state for forensics
5. [ ] Notify team immediately

Short-term Actions (within 30 minutes):
1. [ ] Force logout all active sessions (if necessary)
2. [ ] Block suspicious IP addresses (if applicable)
3. [ ] Enable additional monitoring/alerting
4. [ ] Prepare rollback procedure if needed
5. [ ] Begin incident log documentation

```

**SEVERITY 2 (HIGH):**

```
Actions (within 30 minutes):
1. [ ] Identify and isolate affected component
2. [ ] Review access logs (who accessed what)
3. [ ] Enable additional logging
4. [ ] Prepare fix/mitigation
5. [ ] Document timeline of events
```

**SEVERITY 3-4 (MEDIUM/LOW):**

```
Actions (within 4 hours):
1. [ ] Gather incident details
2. [ ] Assign to on-call engineer
3. [ ] Create ticket for tracking
4. [ ] Plan remediation
```

#### Containment Specific Actions

**If Quiz Answers Compromised:**
```
1. [ ] Query: SELECT * FROM information_schema.table_privileges 
        WHERE table_name='quiz_answers'
2. [ ] Verify: Confirm anon/authenticated still cannot access
3. [ ] Review: Check if any RPC functions called with unauthorized data
4. [ ] Action: If breached, consider invalidating all recent assessments
5. [ ] Action: Notify users of potential score tampering
```

**If Assessment Scores Modified:**
```
1. [ ] Query: SELECT * FROM assessment_results WHERE modified_at > NOW() - INTERVAL '1 hour'
2. [ ] Identify: Which scores were tampered with
3. [ ] Action: Flag modified records for review
4. [ ] Action: Revoke certificates issued with tampered scores
5. [ ] Notify: Affected users of score invalidation
```

**If Credentials Exposed:**
```
1. [ ] Query: SELECT * FROM pg_roles WHERE rolname IN ('service_role', ...)
2. [ ] Action: Revoke all roles/permissions
3. [ ] Action: Create new credentials
4. [ ] Action: Rotate all keys and passwords
5. [ ] Action: Review access logs (who used exposed credentials)
```

**If RLS Misconfigured:**
```
1. [ ] Query: SELECT * FROM pg_policies WHERE tablename='profiles'
2. [ ] Review: Verify all 9 tables have correct policies
3. [ ] Action: Restore from backup if policies corrupted
4. [ ] Action: Re-apply security migrations
5. [ ] Action: Run comprehensive permission audit
```

---

### Phase 3: INVESTIGATE (60+ minutes)

#### Forensic Questions

```
Timeline:
1. When did the incident occur?
2. When was it first detected?
3. How long was the vulnerability active?

Root Cause:
1. What was the underlying vulnerability?
2. How was it exploited?
3. Could it have been prevented?

Impact:
1. What data was accessed?
2. What data was modified?
3. How many users affected?
4. What is the business impact?

Attacker:
1. Was it external or internal?
2. How did they gain access?
3. What tools/techniques were used?
4. Are they still active?
```

#### Investigation Steps

1. **Review Logs:**
   ```
   - Application logs (ERROR entries)
   - Database logs (failed queries, permission errors)
   - Authentication logs (failed login attempts)
   - RPC function logs (unusual parameters)
   - Access logs (unusual patterns)
   ```

2. **Query Data Anomalies:**
   ```sql
   -- Check for unusual assessment scores
   SELECT * FROM assessment_results 
   WHERE score = 100 AND is_passed = true 
   ORDER BY completed_at DESC LIMIT 10;
   
   -- Check for rapid module completion
   SELECT user_id, COUNT(*) as modules_completed, 
          MAX(completed_at) - MIN(completed_at) as time_span
   FROM user_module_progress
   WHERE status = 'completed'
   GROUP BY user_id
   HAVING COUNT(*) = 5 AND (MAX(completed_at) - MIN(completed_at)) < INTERVAL '1 hour';
   
   -- Check for certificates issued without quiz passing
   SELECT c.*, ar.score 
   FROM certificates c
   LEFT JOIN assessment_results ar ON ar.id = c.assessment_result_id
   WHERE ar.score < 80 OR ar.id IS NULL;
   
   -- Check for profile modifications by unusual accounts
   SELECT * FROM profiles 
   WHERE updated_at > NOW() - INTERVAL '24 hours'
   AND updated_at != created_at
   ORDER BY updated_at DESC;
   ```

3. **Determine Impact Scope:**
   ```sql
   -- How many users potentially affected?
   SELECT COUNT(DISTINCT user_id) FROM assessment_results 
   WHERE completed_at > NOW() - INTERVAL '24 hours';
   
   -- How many records modified?
   SELECT COUNT(*) FROM audit_log 
   WHERE changed_at > NOW() - INTERVAL '24 hours' 
   AND role_name = 'service_role';
   
   -- Any unauthorized RPC calls?
   SELECT * FROM rpc_function_calls 
   WHERE created_at > NOW() - INTERVAL '24 hours' 
   AND role_name IN ('anon', 'authenticated')
   AND function_name IN ('submit_quiz', 'issue_certificate');
   ```

4. **Document Findings:**
   - Timeline of events
   - Specific data affected
   - Root cause analysis
   - Lessons learned

---

### Phase 4: ERADICATE (varies by incident)

#### Fix & Remediation

**For RLS Issues:**
```sql
-- Verify RLS is enabled
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quiz_answers ENABLE ROW LEVEL SECURITY;
-- [repeat for all 9 tables]

-- Verify REVOKE is in place
REVOKE ALL ON public.quiz_answers FROM anon, authenticated;

-- Re-apply policies
CREATE POLICY IF NOT EXISTS profiles_select_own 
ON public.profiles 
FOR SELECT 
TO authenticated 
USING (auth.uid() = id);
-- [repeat for all policies]
```

**For Exposed Credentials:**
```
1. [ ] Generate new Supabase API keys
2. [ ] Update .env files in deployment
3. [ ] Rotate database password
4. [ ] Restart all application instances
5. [ ] Verify new credentials working
6. [ ] Archive old credentials securely (for audit trail)
```

**For Code Vulnerabilities:**
```
1. [ ] Identify vulnerable code
2. [ ] Write fix
3. [ ] Test in staging
4. [ ] Deploy to production
5. [ ] Verify fix working
6. [ ] Add test case to prevent regression
```

**For Data Corruption:**
```
1. [ ] Identify corrupted records
2. [ ] Stop application (if necessary)
3. [ ] Restore from backup
4. [ ] Verify data integrity
5. [ ] Reapply legitimate changes since backup
6. [ ] Restart application
```

---

### Phase 5: RECOVER (varies by incident)

#### Recovery Steps

1. **Verify System Health:**
   ```
   - All services responding
   - Database connectivity OK
   - RLS policies working
   - Authentication functional
   - No error spikes
   ```

2. **User Communication:**
   ```
   For Severity 1-2 incidents:
   - Notify affected users
   - Explain what happened
   - Explain remediation taken
   - Provide support contact info
   
   For Severity 3-4 incidents:
   - Internal logging only
   - Fix documented
   - No user notification needed
   ```

3. **Service Restoration:**
   ```
   - Confirm all services operational
   - Run smoke tests
   - Monitor for 24 hours
   - Return to normal operations
   ```

---

### Phase 6: LEARN & IMPROVE (post-incident)

#### Lessons Learned

**Within 48 Hours:**
- Schedule incident post-mortem meeting
- Document what happened
- Identify root cause

**Within 1 Week:**
- Complete post-mortem report
- Identify action items
- Assign owners
- Track improvements

**Post-Mortem Template:**

```markdown
# Incident Post-Mortem

## Incident Summary
- Incident ID: INC-20261213-001
- Severity: [1-4]
- Duration: [X hours/minutes]
- Users Affected: [number]
- Timeline: [start to end time]

## What Happened
[Detailed description of incident]

## Root Cause
[Technical analysis of underlying issue]

## Impact
[What was affected, data/users involved]

## What Went Well
- [Thing 1]
- [Thing 2]

## What Could Be Improved
- [Area 1]
- [Area 2]

## Action Items
| Item | Owner | Due Date | Status |
|---|---|---|---|
| Implement X fix | Person A | 2026-12-20 | [ ] |
| Add test case Y | Person B | 2026-12-20 | [ ] |
| Update Z documentation | Person C | 2026-12-27 | [ ] |

## Prevention Measures
- [Prevention 1]: How to prevent this in future
- [Prevention 2]: How to detect faster
- [Prevention 3]: How to contain better
```

---

## Data Breach Protocol

### Breach Detection & Verification

```
Step 1: Identify Potential Breach
├─ Unexpected data access
├─ User reports unauthorized access
├─ Security alert triggered
└─ Unusual data modification

Step 2: Verify Data Breach
├─ Query: What data was accessed?
├─ Query: How many records affected?
├─ Query: Who accessed it?
├─ Determine: Is it confirmed breach?

Step 3: Assess Personal Data Involved
├─ Email addresses? (collected)
├─ Names? (collected)
├─ Assessment scores? (possibly sensitive)
├─ Other PII? (review)

Step 4: Determine Regulatory Requirements
├─ GDPR? (if EU users)
├─ CCPA? (if California users)
├─ Local regulations? (check)
├─ Notification timeframe? (typically 72 hours)
```

### Notification Requirements

```
IF Personal Data Breached:

1. GDPR (EU):
   - Notify DPA within 72 hours
   - Notify affected users without undue delay
   - Provide breach details and mitigation

2. CCPA (California):
   - Notify users without unreasonable delay
   - Provide breach details
   - Offer credit monitoring if applicable

3. Other US States:
   - Follow state-specific laws
   - Typically notify "without unreasonable delay"

4. Non-EU/US:
   - Follow local requirements
   - Consider industry best practices
```

### Notification Template

```
Subject: Important Security Notice - RooveyLearn

Dear [User],

We are writing to notify you of a security incident that may have affected your personal information.

Incident Details:
- Date Discovered: [date]
- Type of Incident: [description]
- Data Affected: [what data]
- Number of Records: [number]

What We Did:
- [action 1]
- [action 2]
- [action 3]

What You Should Do:
- Monitor your accounts
- Change your password
- Contact support if concerned

Resources:
- Detailed FAQ: [link]
- Support Contact: [email/phone]
- Privacy Policy: [link]

We sincerely regret this incident and have implemented additional security measures.

Sincerely,
RooveyLearn Security Team
```

---

## Post-Incident Analysis

### Incident Report Template

```markdown
# Incident Report: [Incident ID]

## Executive Summary
[One paragraph summary of what happened]

## Incident Details
- Incident ID: INC-YYYYMMDD-###
- Severity Level: [1-4]
- Date/Time Detected: [timestamp]
- Date/Time Resolved: [timestamp]
- Duration: [X hours/minutes]
- Status: [RESOLVED / ONGOING / ESCALATED]

## Timeline
| Time | Event |
|---|---|
| 2026-12-13 10:00 | Alert triggered: unusual RPC call pattern |
| 2026-12-13 10:15 | Team notified, war room opened |
| 2026-12-13 10:30 | Root cause identified: RLS policy misconfigured |
| 2026-12-13 11:00 | Fix implemented and tested |
| 2026-12-13 11:15 | Service restored and verified |

## Root Cause Analysis
[Technical analysis of what caused the incident]

## Impact Assessment
- Users Affected: [number]
- Data Exposed: [what data]
- Duration of Exposure: [X hours]
- Business Impact: [description]

## Containment & Recovery
- Containment Actions: [list]
- Recovery Actions: [list]
- Mitigation Measures: [list]

## Preventive Measures
1. [Implementation of safeguard 1]
2. [Implementation of safeguard 2]
3. [Implementation of safeguard 3]

## Action Items
| Item | Owner | Due Date |
|---|---|---|
| [Action 1] | [Person] | [Date] |
| [Action 2] | [Person] | [Date] |

## Follow-up
- Post-Mortem Meeting: [date/time]
- Post-Mortem Report: [link/status]
- Regression Tests Added: [yes/no]
```

---

## Data Retention & Compliance

### Incident Log Retention

```
Retention Period:

Critical Incidents (Severity 1):
- Keep all logs for: 7 years
- Archive: Offline encrypted storage
- Review: Annually

High Incidents (Severity 2):
- Keep all logs for: 3 years
- Archive: Monthly
- Review: Annually

Medium Incidents (Severity 3):
- Keep all logs for: 1 year
- Archive: Quarterly
- Review: Annually

Low Incidents (Severity 4):
- Keep all logs for: 90 days
- Archive: Monthly
- Purge: After retention period
```

### Audit Trail Requirements

```
Maintain for all incidents:
✓ Incident ID and timestamp
✓ Severity level and classification
✓ Initial detection details
✓ All action taken and by whom
✓ Timeline of events
✓ Root cause analysis
✓ Data affected and users impacted
✓ Mitigation and remediation
✓ Post-incident review
✓ Lessons learned
✓ Action items and owner assignments
✓ Follow-up verification

Storage:
- Encrypted at-rest (AES-256)
- Access restricted to security team
- Versioning enabled
- Regular backup (tested quarterly)
```

### Compliance Checklist

```
Post-Incident Compliance:

GDPR (if EU users involved):
- [ ] Notified DPA within 72 hours
- [ ] Notified users
- [ ] Documented breach in register
- [ ] Demonstrated risk assessment

CCPA (if California users involved):
- [ ] Notified users without unreasonable delay
- [ ] Provided data breach notice
- [ ] Documented compliance steps
- [ ] Maintained records

Internal Requirements:
- [ ] Security team notified
- [ ] Incident report completed
- [ ] Post-mortem conducted
- [ ] Action items tracked
- [ ] Preventive measures implemented
```

---

## Incident Response Checklist (Quick Reference)

```
DETECT (0-5 min):
[ ] Alert received/incident reported
[ ] Initial assessment completed
[ ] Severity level assigned
[ ] Incident ID created

NOTIFY (5-15 min):
[ ] Appropriate team members contacted
[ ] War room created (if severity >= 2)
[ ] Incident log started
[ ] Manager/Leadership notified (if severity >= 1)

CONTAIN (15-60 min):
[ ] Affected system isolated (if necessary)
[ ] Credentials revoked (if necessary)
[ ] Logging enhanced
[ ] Access reviewed

INVESTIGATE (60+ min):
[ ] Forensic analysis completed
[ ] Root cause identified
[ ] Scope of impact determined
[ ] Data affected quantified

ERADICATE (varies):
[ ] Vulnerability fixed
[ ] Code changes tested
[ ] Credentials rotated
[ ] Backups verified

RECOVER (varies):
[ ] Services restored
[ ] Verification tests passed
[ ] 24-hour monitoring completed
[ ] User communication sent (if needed)

LEARN (post-incident):
[ ] Post-mortem scheduled
[ ] Incident report completed
[ ] Action items assigned
[ ] Preventive measures identified
[ ] Follow-up verification scheduled
```

---

## Appendix: Emergency Contacts

### Internal Escalation

```
Security Lead: _________________________ Phone: _____________
Project Lead: __________________________ Phone: _____________
CTO: __________________________________ Phone: _____________
DevOps Lead: ___________________________ Phone: _____________
Legal Counsel: _________________________ Phone: _____________
```

### External Contacts

```
Supabase Support: https://supabase.com/support
PostgreSQL Community: https://www.postgresql.org/
Cloud Provider Support: [link]
Legal Advisor: [name & contact]
Insurance Provider: [name & contact]
```

### Useful Resources

```
Database Backup Location: [link/path]
Incident Tracking System: [link]
War Room Call Link: [link]
Security Documentation: [link]
Runbooks: [link]
```

---

**Document Version:** 1.0  
**Last Updated:** 2026-12-13  
**Status:** Complete  
**Next Review:** Quarterly / After incident

**Approval Sign-Off:**

| Role | Name | Date | Signature |
|---|---|---|---|
| Security Lead | ________________ | ________________ | ________________ |
| Project Lead | ________________ | ________________ | ________________ |
| Compliance Officer | ________________ | ________________ | ________________ |
