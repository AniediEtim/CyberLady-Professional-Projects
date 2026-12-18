# Week 3: SQL School Result Security Investigation

**Project Title:** Who Changed the Grades?

**Role:** Junior SOC Analyst / Database Security Analyst

**Tools:** MySQL Server and MySQL Workbench

## 1. Project Overview

This project simulates a security incident involving a school result management database.

The investigation focuses on suspicious login activities and unauthorised-looking changes to students' examination scores.

The objective is to use SQL queries to examine login records, identify unusual authentication patterns, compare original and modified grades, and recommend security controls.

## 2. Problem Statement

Three students' Mathematics scores were changed from their original failing scores to significantly higher scores.

The investigation examines:
- Suspicious login attempts.
- Successful login following repeated failures.
- Changes to students' grades.
- The relationship between login activity and grade modifications.

## 3. Tools and Technologies

- MySQL
- MySQL Workbench
- SQL
- Git and GitHub

## 4. Database Structure

The project uses five tables:

| Table | Purpose |
|---|---|
| students | Stores student information |
| grades | Stores examination scores |
| login_logs | Records login activities |
| grade_baseline | Preserves original grades |
| grade_audit | Records simulated grade changes |

## 5. Investigation Findings

The simulated investigation identified:

- Five failed administrator login attempts from the same IP address.
- A successful administrator login following those failed attempts.
- Three Mathematics scores changed shortly after the successful login.

| Student | Original Score | Modified Score |
|---|---:|---:|
| Chidi | 28 | 92 |
| Fatima | 31 | 78 |
| Ngozi | 24 | 85 |

The activity is suspicious and consistent with possible account compromise. However, the available simulated records do not independently prove who performed the changes or whether the administrator account was compromised.

## 6. Security Recommendations

1. Enforce multi-factor authentication (MFA).
2. Apply role-based access control (RBAC).
3. Restrict administrator access.
4. Maintain protected and independently stored audit logs.
5. Monitor repeated failed login attempts.
6. Alert on unusual grade modifications.
7. Review administrator privileges regularly.

## 7. Project Limitations

- All records are synthetic and created for learning purposes.
- The grade audit table is populated through SQL comparison for simulation; it is not a production database audit mechanism.
- The investigation does not establish the real identity of an attacker.
- No real school database was accessed.

## 8. Evidence

## 8. Investigation Evidence

The following screenshots capture the results of the SQL investigation.

### 8.1 Grade Records
Shows the students' grade records used during the investigation.

![Grade Records](GRADES.JPG)

### 8.2 Grade Audit
Shows the original and modified scores for the affected students.

![Grade Audit](GRADE_AUDIT.JPG)

### 8.3 Suspicious Login Attempts
Shows repeated failed administrator login attempts from the same IP address.

![Suspicious Login Attempts](suspicious-login-attempts.JPG)

### 8.4 Incident Timeline
Shows the sequence of suspicious login activity and subsequent grade modifications.

![Incident Timeline](incident-timeline.JPG)

### 8.5 Change Attribution
Shows the account recorded in the simulated grade-change records.

![Change Attribution](CHANGE_BY.JPG)

**Evidence limitation:** These screenshots represent synthetic investigation data. The close timing between the successful login and grade changes indicates a suspicious correlation, but does not independently establish that the login caused the changes or identify the person responsible.
## 9. Skills Demonstrated

- SQL database creation and management.
- Data filtering and aggregation.
- SQL joins and subqueries.
- Login activity investigation.
- Audit comparison.
- Basic security incident analysis.
- Security recommendations.

---

**Author:** Aniedi Etim | CyberLady

*I build. I secure. I teach.*
