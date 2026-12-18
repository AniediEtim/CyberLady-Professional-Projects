# Week 3: SQL School Result Security Investigation

## Project Title: Who Changed the Grades?

**Role:** Junior SOC Analyst / Database Security Analyst  
**Tools:** MySQL Server, MySQL Workbench, SQL, Git and GitHub

## 1. Project Overview

This project simulates a security investigation involving a school result management database.

Three students' Mathematics scores were modified without an established business justification. The investigation uses SQL to examine authentication records, identify suspicious login patterns, compare original and modified grades, and develop security recommendations.

The project demonstrates how database queries can support security monitoring and incident investigation.

## 2. Problem Statement

A school administrator reported unexpected changes to three students' Mathematics scores.

The investigation examines:

- Repeated failed administrator login attempts.
- A successful login following the failed attempts.
- Changes to students' examination scores.
- The timeline connecting authentication events and grade modifications.

## 3. Tools and Technologies

- MySQL Server
- MySQL Workbench
- Structured Query Language (SQL)
- Git and GitHub

## 4. Database Architecture

The simulated database contains five tables.

| Table | Purpose |
|---|---|
| students | Stores student information |
| grades | Stores examination scores |
| login_logs | Stores authentication activity |
| grade_baseline | Preserves original grade records |
| grade_audit | Stores simulated grade changes |

## 5. Investigation Methodology

The investigation followed these steps:

1. Created the school database and its tables.
2. Inserted synthetic student and grade records.
3. Established a baseline of original grades.
4. Inserted normal and suspicious login records.
5. Simulated three grade modifications.
6. Compared the original and modified grades.
7. Examined repeated failed login attempts.
8. Correlated login activity with grade modification timestamps.

## 6. Investigation Findings

The SQL investigation identified:

- Five failed administrator login attempts from IP address `45.23.11.5`.
- A successful administrator login from the same IP address following those failures.
- Three Mathematics score modifications shortly afterwards.

| Student | Original Score | Modified Score |
|---|---:|---:|
| Chidi | 28 | 92 |
| Fatima | 31 | 78 |
| Ngozi | 24 | 85 |

The sequence is suspicious and warrants further investigation. However, temporal correlation does not establish that the successful login caused the grade changes or identify the person responsible.

## 7. SQL Techniques Demonstrated

| SQL feature | Investigation purpose |
|---|---|
| SELECT and WHERE | Retrieve relevant records |
| GROUP BY | Group failed login attempts by account and IP |
| COUNT() | Count authentication failures |
| MIN() and MAX() | Identify first and last attempts |
| HAVING | Filter groups meeting detection conditions |
| DATE_ADD() | Apply a precise time-window boundary |
| JOIN | Correlate records across tables |
| EXISTS | Check whether matching authentication events exist |
| UNION ALL | Combine different event types into a timeline |

These techniques demonstrate how SQL can be used to investigate suspicious database activity.

## 8. Security Recommendations

1. Enforce multi-factor authentication (MFA).
2. Implement role-based access control (RBAC).
3. Restrict administrator privileges.
4. Maintain protected, independently stored audit logs.
5. Monitor repeated failed authentication attempts.
6. Generate alerts for unusual grade modifications.
7. Review administrator access regularly.
8. Require documented approval for sensitive grade changes.

## 9. Investigation Evidence

The screenshots below document the simulated SQL investigation.

### 9.1 Grade Records

Shows the grade records used in the investigation.

![Grade Records](GRADES.JPG)

### 9.2 Grade Audit

Shows the original and modified scores.

![Grade Audit](GRADE_AUDIT.JPG)

### 9.3 Suspicious Login Attempts

Shows repeated failed administrator login attempts.

![Suspicious Login Attempts](suspicious-login-attempts.JPG)

### 9.4 Incident Timeline

Shows the sequence of suspicious authentication activity and subsequent grade modifications.

![Incident Timeline](INCIDENT_TIMELINE.JPG)

### 9.5 Change Attribution

Shows the account recorded in the simulated grade-change records.

![Change Attribution](CHANGE_BY.JPG)

**Evidence limitation:** All evidence is synthetic. The grade audit was populated through SQL comparison for demonstration; it is not an independently protected production audit mechanism. The available records do not prove account compromise, attacker identity, or causation.

## 10. Project Limitations

- All student, login and grade records are synthetic.
- No real school database was accessed.
- The simulated audit process does not replace database-native auditing.
- The investigation does not establish the identity of an attacker.
- A production deployment would require stronger logging, access controls and independent evidence preservation.

## 11. Skills Demonstrated

- SQL database creation and management.
- Data filtering and aggregation.
- SQL joins and subqueries.
- Authentication log investigation.
- Time-window detection.
- Grade-change auditing.
- Security incident analysis.
- Database security recommendations.
- Technical documentation and evidence presentation.

## 12. Project Files

| File | Description |
|---|---|
| `solution.sql` | SQL database setup, simulated data and investigation queries |
| `README.md` | Project documentation |
| `GRADES.JPG` | Grade records |
| `GRADE_AUDIT.JPG` | Grade-change evidence |
| `suspicious-login-attempts.JPG` | Authentication evidence |
| `INCIDENT_TIMELINE.JPG` | Incident timeline |
| `CHANGE_BY.JPG` | Recorded change attribution |

## 13. How to Run the Project

1. Install MySQL Server and MySQL Workbench.
2. Open `solution.sql` in MySQL Workbench.
3. Connect to your local MySQL instance.
4. Review the script before execution.
5. Execute it in a dedicated learning environment.
6. Run the investigation queries and compare the results with the screenshots.

**Important:** The SQL script drops and recreates project tables. Run it only in the dedicated learning database, never in a production database or a database containing valuable information.

MySQL 8.0.16 or later is recommended for enforced CHECK constraints.

---

**Author:** Aniedi Etim | CyberLady

*I build. I secure. I teach.*
