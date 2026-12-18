# PROJECT 01: SCHOOL RESULT PORTAL SECURITY INVESTIGATION

## Project Title: Who Changed the Grades?

**Role:** Junior SOC Analyst / Database Security Analyst  
**Tools:** MySQL Server, MySQL Workbench, SQL  
**Project Type:** Simulated Security Incident Investigation

## 1. Project Overview

This project demonstrates how SQL can be used to investigate suspicious activity in a school result management database.

The scenario involves three students whose Mathematics scores were unexpectedly modified. The investigation examines login records, identifies repeated failed authentication attempts, compares original and modified grades, and builds a timeline of suspicious activity.

All records used in this project are synthetic and created for educational purposes.

## 2. Problem Statement

A school reported unexpected changes to three students' Mathematics scores.

The investigation was designed to answer these questions:

- Were there repeated failed login attempts?
- Did a successful login follow the failed attempts?
- Which student records were modified?
- What accounts were recorded as responsible for the changes?
- What security controls could help prevent similar incidents?

## 3. Database Architecture

The project uses five tables.

| Table | Purpose |
|---|---|
| students | Stores student information |
| grades | Stores student examination scores |
| login_logs | Stores authentication activity |
| grade_baseline | Preserves the original grade snapshot |
| grade_audit | Records simulated grade modifications |

## 4. Investigation Findings

The investigation identified the following suspicious activity.

### Authentication activity

- Five failed administrator login attempts.
- Source IP address: `45.23.11.5`.
- A successful administrator login followed the failed attempts.

### Grade modifications

| Student | Original Maths Score | Modified Score |
|---|---:|---:|
| Chidi | 28 | 92 |
| Fatima | 31 | 78 |
| Ngozi | 24 | 85 |

The three grade modifications occurred shortly after the successful login.

**Security observation:** This sequence indicates suspicious activity requiring further investigation. It does not independently prove account compromise or establish that the successful login caused the grade modifications.

## 5. SQL Investigation Techniques

| SQL command or function | Purpose |
|---|---|
| SELECT | Retrieves records from database tables |
| WHERE | Filters records based on conditions |
| GROUP BY | Groups login attempts by username and IP address |
| COUNT() | Counts failed login attempts |
| MIN() | Identifies the earliest recorded attempt |
| MAX() | Identifies the latest recorded attempt |
| HAVING | Filters grouped results |
| DATE_ADD() | Defines a time-window boundary |
| JOIN | Combines related records from different tables |
| EXISTS | Checks whether matching records exist |
| UNION ALL | Combines different event types into an incident timeline |

### Example: Detect repeated failed logins

```sql
SELECT
    username,
    ip_address,
    COUNT(*) AS failed_attempts,
    MIN(login_time) AS first_attempt,
    MAX(login_time) AS last_attempt
FROM login_logs
WHERE status = 'FAILED'
GROUP BY username, ip_address
HAVING COUNT(*) >= 5
   AND MAX(login_time) <=
       DATE_ADD(MIN(login_time), INTERVAL 10 MINUTE);
```

**Explanation:**

- `SELECT` retrieves the account, IP and login statistics.
- `WHERE` selects only failed login attempts.
- `GROUP BY` groups attempts by account and source IP.
- `COUNT(*)` counts the failures.
- `HAVING` identifies groups with at least five failures within ten minutes.
- `DATE_ADD()` checks the exact ten-minute boundary.

This query identifies a suspicious authentication pattern. It does not prove that an attack was successful.

## 6. Security Recommendations

1. Enable multi-factor authentication for administrator accounts.
2. Apply role-based access control (RBAC).
3. Restrict access to sensitive student records.
4. Monitor repeated failed login attempts.
5. Maintain protected database audit logs.
6. Alert on unusual grade modifications.
7. Review administrator permissions regularly.
8. Require approval for sensitive grade changes.

## 7. Investigation Evidence

The following screenshots document the investigation results.

### 7.1 Grade Records

Shows the grade records used in the investigation.

![Grade Records](GRADES.JPG)

### 7.2 Grade Audit

Shows the original and modified scores.

![Grade Audit](GRADE_AUDIT.JPG)

### 7.3 Suspicious Login Attempts

Shows repeated failed administrator login attempts.

![Suspicious Login Attempts](suspicious-login-attempts.JPG)

### 7.4 Incident Timeline

Shows the sequence of authentication activity and subsequent grade modifications.

![Incident Timeline](incident-timeline.JPG)

### 7.5 Change Attribution

Shows the account recorded in the simulated grade-change records.

![Change Attribution](CHANGE_BY.JPG)

**Evidence limitation:** The data is synthetic. The grade audit was created through SQL comparison for demonstration and is not a production-grade independent audit mechanism. The available records do not establish the identity of an attacker or prove causation.

## 8. How to Run the Project

1. Install MySQL Server and MySQL Workbench.
2. Open `solution.sql` in MySQL Workbench.
3. Connect to your local MySQL instance.
4. Review the SQL script before executing it.
5. Run the script in a dedicated learning database.
6. Execute the investigation queries and compare the results with the screenshots.

**Important:** The script drops and recreates project tables. Do not execute it in a production database or a database containing important information.

MySQL 8.0.16 or later is recommended for enforced CHECK constraints.

## 9. Project Limitations

- All records are synthetic.
- No real school database was accessed.
- The audit process is simulated.
- The investigation does not identify an actual attacker.
- Production deployment would require protected logging, stronger access controls and independent evidence preservation.
The simulated grade audit records were generated by comparing the original grade snapshot with the modified grade table. In a production environment, database-native auditing and independently protected logs would be required to establish a reliable audit trail.

## 10. Skills Demonstrated

- MySQL database management.
- SQL querying and filtering.
- Data aggregation and joins.
- Authentication log investigation.
- Time-window detection.
- Database change auditing.
- Incident timeline analysis.
- Database security recommendations.
- Technical documentation.

## 11. Project Files

| File | Description |
|---|---|
| `solution.sql` | Database setup, simulated records and investigation queries |
| `README.md` | Project documentation |
| `GRADES.JPG` | Grade records |
| `GRADE_AUDIT.JPG` | Grade modification evidence |
| `suspicious-login-attempts.JPG` | Authentication evidence |
| `incident-timeline.JPG` | Incident timeline |
| `CHANGE_BY.JPG` | Change attribution evidence |

---

**Author:** Aniedi Etim | CyberLady

*I build. I secure. I teach.*
