# Project 01: School Result Portal Security Investigation

**Question: Who changed the grades?**

| | |
|---|---|
| **Role** | Junior SOC Analyst / Database Security Analyst |
| **Tools** | MySQL Server, MySQL Workbench, SQL |
| **Type** | Simulated security incident (all data is made up) |

---

## 1. Overview

This project shows how SQL can be used to investigate suspicious activity in a school result database.

In the scenario, three students' Maths scores changed overnight. I used login records and grade records to build a timeline of what happened.

All data in this project is synthetic. No real school or student data was used.

## 2. The Problem

A school found that three Maths scores had been changed. I set out to answer five questions:

1. Were there repeated failed login attempts?
2. Did a successful login follow them?
3. Which student records were changed?
4. Which account was recorded as making the changes?
5. What can the school do to prevent this happening again?

## 3. Database Design

| Table | What it stores |
|---|---|
| `students` | Student names and classes (12 students) |
| `grades` | Current scores (12 students x 4 subjects = 48 records) |
| `login_logs` | Login attempts with time, IP address and result |
| `grade_baseline` | A copy of the original scores, taken before the incident |
| `grade_audit` | Old and new score for each changed grade |

## 4. What I Found

### Login activity

- At 02:05, one failed login was made against a teacher account (`teacher_okon`) from IP `45.23.11.5`.
- From 02:10 to 02:14, the same IP failed five times to log in as `admin`.
- At 02:15, the same IP logged in successfully as `admin`.

### Grade changes

| Student | Subject | Original score | New score | Changed by | Time |
|---|---|---:|---:|---|---|
| Chidi | Maths | 28 | 92 | admin | 02:16 |
| Fatima | Maths | 31 | 78 | admin | 02:17 |
| Ngozi | Maths | 24 | 85 | admin | 02:18 |

All three changes happened within three minutes of the successful login. No other grade was changed.

### What this means

The pattern is a strong warning sign. An outside IP tried a teacher account, failed five times on `admin`, then got in, and three scores changed right after.

The most likely explanation is that the `admin` password was guessed. However, the data cannot prove this. It cannot show who was behind the IP address or prove that this login caused the changes. More checks would be needed, such as finding where the IP came from and testing the strength of the admin password.

## 5. SQL Techniques Used

| Technique | Why I used it |
|---|---|
| `SELECT`, `WHERE` | Pick out the records I needed |
| `CROSS JOIN` | Build sample data: every student paired with every subject |
| `JOIN` | Match grade records to student names and baseline scores |
| `GROUP BY`, `COUNT()` | Count failed logins for each account and IP |
| `MIN()`, `MAX()` | Find the first and last attempt |
| `HAVING` | Keep only groups with 5 or more failures |
| `DATE_ADD()`, `TIMESTAMPDIFF()` | Check the failures fall within 10 minutes and measure how long they lasted |
| `EXISTS` | Find successful logins that followed 5 or more failures |
| `UNION ALL` | Put login events and grade changes into one timeline |

### Example: find repeated failed logins

```sql
SELECT username, ip_address,
       COUNT(*) AS failed_attempts,
       MIN(login_time) AS first_attempt,
       MAX(login_time) AS last_attempt
FROM login_logs
WHERE status = 'FAILED'
GROUP BY username, ip_address
HAVING COUNT(*) >= 5
   AND MAX(login_time) <= DATE_ADD(MIN(login_time), INTERVAL 10 MINUTE);
```

**How it works:**

- `WHERE` keeps only the failed logins.
- `GROUP BY` puts them into groups, one for each account and IP address.
- `COUNT(*)` counts the failures in each group.
- `HAVING` keeps groups with at least 5 failures, all within 10 minutes of the first one.

This query finds a suspicious pattern. It does not prove that an attack happened.

## 6. Recommendations

**Response order (what to do first):**

1. **Preserve the evidence.** Copy the logs and a backup of the database before changing anything.
2. **Reset the `admin` password** and turn on multi-factor authentication (MFA).
3. **Block the IP address** `45.23.11.5` and review the teacher account it also targeted.
4. **Restore the three scores** after checking them against the teachers' original records.

**Longer-term controls:**

- Lock an account after 5 failed logins and alert an administrator.
- Use role-based access control, so only the right people can change grades.
- Keep protected audit logs that record every grade change automatically.
- Require approval for grade changes made outside school hours.
- Review administrator permissions regularly.

## 7. Evidence

| # | Screenshot | What it shows |
|---|---|---|
| 7.1 | `GRADES.JPG` | Current grade records, after the changes |
| 7.2 | `GRADE_AUDIT.JPG` | The audit table with old and new scores |
| 7.3 | `suspicious-login-attempts.JPG` | The login records, including the failed attempts |
| 7.4 | `incident-timeline.JPG` | Login events and grade changes in time order |
| 7.5 | `CHANGE_BY.JPG` | Which account changed each score |

![Grade Records](GRADES.JPG)
![Grade Audit](GRADE_AUDIT.JPG)
![Suspicious Login Attempts](suspicious-login-attempts.JPG)
![Incident Timeline](incident-timeline.JPG)
![Change Attribution](CHANGE_BY.JPG)

## 8. How to Run This Project

1. Install MySQL Server and MySQL Workbench.
2. Open `solution.sql` in Workbench and connect to your local MySQL.
3. Read the script before you run it.
4. Run it in a learning database only.
5. Run the investigation queries and compare your results with the screenshots.

**Warning:** The script deletes and recreates its tables. Never run it on a database that holds real data.

MySQL 8.0.16 or later is recommended. If Workbench blocks an update with error 1175, see the note near the top of the script.

## 9. Limitations

- All data is synthetic, and no real school database was used.
- The audit table was filled by a SQL script that compared the original and changed scores. A real system would record changes automatically, using database triggers or audit tools, and would store the logs where an attacker cannot edit them.
- This project cannot identify a real attacker or prove who made the changes.

## 10. Skills Demonstrated

- MySQL database setup and management
- SQL queries, joins, filtering and grouping
- Login log investigation
- Building an incident timeline
- Database change auditing
- Writing clear security recommendations and documentation

## 11. Files

| File | Description |
|---|---|
| `solution.sql` | Database setup, sample data and investigation queries |
| `README.md` | This document |
| `*.JPG` | Evidence screenshots listed in section 7 |

---

**Author:** Aniedi Etim | CyberLady
*I build. I secure. I teach.*
