-- ============================================================
-- PROJECT 01: SCHOOL RESULT PORTAL SECURITY INVESTIGATION
-- Title: Who Changed the Grades?
-- Role: Junior SOC Analyst / Database Security Analyst
-- Tool: MySQL Workbench (MySQL 8.0.16 or later)
--
-- This is a simulated incident. All data is synthetic.
-- WARNING: This script drops and recreates its own tables.
-- Run it only in a learning database.
-- ============================================================

-- Optional: if Workbench blocks an UPDATE with error 1175
-- (safe update mode), uncomment the next line.
-- SET SQL_SAFE_UPDATES = 0;


-- ============================================================
-- SECTION 1: SETUP
-- ============================================================

CREATE DATABASE IF NOT EXISTS school_portal;
USE school_portal;

DROP TABLE IF EXISTS grade_audit;
DROP TABLE IF EXISTS grade_baseline;
DROP TABLE IF EXISTS login_logs;
DROP TABLE IF EXISTS grades;
DROP TABLE IF EXISTS students;

CREATE TABLE students (
    student_id INT PRIMARY KEY,
    name       VARCHAR(50) NOT NULL,
    class      VARCHAR(20) NOT NULL
);

CREATE TABLE grades (
    student_id   INT NOT NULL,
    subject      VARCHAR(50) NOT NULL,
    score        INT NOT NULL,
    last_updated DATETIME NOT NULL,
    updated_by   VARCHAR(50) NOT NULL,
    PRIMARY KEY (student_id, subject),
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    CHECK (score BETWEEN 0 AND 100)
);

CREATE TABLE login_logs (
    log_id     INT AUTO_INCREMENT PRIMARY KEY,
    username   VARCHAR(50) NOT NULL,
    ip_address VARCHAR(45) NOT NULL,
    login_time DATETIME NOT NULL,
    status     VARCHAR(20) NOT NULL,
    CHECK (status IN ('SUCCESS', 'FAILED'))
);

-- Simulated audit table. In production, triggers or audit tools
-- would fill this automatically, and it would be protected
-- from editing.
CREATE TABLE grade_audit (
    audit_id    INT AUTO_INCREMENT PRIMARY KEY,
    student_id  INT NOT NULL,
    subject     VARCHAR(50) NOT NULL,
    old_score   INT NOT NULL,
    new_score   INT NOT NULL,
    changed_by  VARCHAR(50) NOT NULL,
    change_time DATETIME NOT NULL
);


-- ============================================================
-- SECTION 2: SYNTHETIC DATA
-- ============================================================

INSERT INTO students (student_id, name, class) VALUES
(1,'Ada','SS2'),(2,'Chidi','SS2'),(3,'Mary','SS2'),(4,'Emeka','SS2'),
(5,'Fatima','SS2'),(6,'Tunde','SS1'),(7,'Grace','SS1'),(8,'Ibrahim','SS1'),
(9,'Ngozi','SS2'),(10,'Samuel','SS1'),(11,'Blessing','SS2'),(12,'Yusuf','SS1');

-- CROSS JOIN pairs every student with every subject:
-- 12 students x 4 subjects = 48 grade records.
-- RAND(42) gives pseudo-random scores that repeat on every run.
-- Scores range from 30 to 95.
INSERT INTO grades (student_id, subject, score, last_updated, updated_by)
SELECT s.student_id, t.subject, 30 + FLOOR(RAND(42) * 66),
       '2026-12-10 10:00:00', t.teacher
FROM students s
CROSS JOIN (
    SELECT 'Maths' AS subject, 'teacher_okon' AS teacher
    UNION ALL SELECT 'English', 'teacher_bello'
    UNION ALL SELECT 'Basic Science', 'teacher_eze'
    UNION ALL SELECT 'Civic Education', 'teacher_musa'
) AS t;

-- Three students genuinely failed Maths before the incident.
UPDATE grades SET score = 28 WHERE student_id = 2 AND subject = 'Maths';
UPDATE grades SET score = 31 WHERE student_id = 5 AND subject = 'Maths';
UPDATE grades SET score = 24 WHERE student_id = 9 AND subject = 'Maths';

-- Preserve the original grades before the incident.
-- (Simulated evidence preservation. A real case needs
-- protected backups.)
CREATE TABLE grade_baseline AS
SELECT * FROM grades;

-- Normal login activity from the school network.
INSERT INTO login_logs (username, ip_address, login_time, status) VALUES
('teacher_okon',  '192.168.1.21', '2026-12-10 08:05:00', 'SUCCESS'),
('teacher_bello', '192.168.1.22', '2026-12-10 08:20:00', 'FAILED'),
('teacher_bello', '192.168.1.22', '2026-12-10 08:21:00', 'SUCCESS'),
('teacher_eze',   '192.168.1.23', '2026-12-10 09:10:00', 'SUCCESS'),
('teacher_musa',  '192.168.1.24', '2026-12-10 09:45:00', 'SUCCESS'),
('admin',         '192.168.1.10', '2026-12-10 11:30:00', 'SUCCESS');

-- Suspicious login activity from an external IP.
INSERT INTO login_logs (username, ip_address, login_time, status) VALUES
('teacher_okon', '45.23.11.5', '2026-12-11 02:05:00', 'FAILED'),
('admin',        '45.23.11.5', '2026-12-11 02:10:00', 'FAILED'),
('admin',        '45.23.11.5', '2026-12-11 02:11:00', 'FAILED'),
('admin',        '45.23.11.5', '2026-12-11 02:12:00', 'FAILED'),
('admin',        '45.23.11.5', '2026-12-11 02:13:00', 'FAILED'),
('admin',        '45.23.11.5', '2026-12-11 02:14:00', 'FAILED'),
('admin',        '45.23.11.5', '2026-12-11 02:15:00', 'SUCCESS');

-- Simulated grade modifications recorded under the admin account.
UPDATE grades SET score = 92, last_updated = '2026-12-11 02:16:00', updated_by = 'admin'
WHERE student_id = 2 AND subject = 'Maths';
UPDATE grades SET score = 78, last_updated = '2026-12-11 02:17:00', updated_by = 'admin'
WHERE student_id = 5 AND subject = 'Maths';
UPDATE grades SET score = 85, last_updated = '2026-12-11 02:18:00', updated_by = 'admin'
WHERE student_id = 9 AND subject = 'Maths';

-- Build the simulated audit records by comparing the baseline
-- with the current grades.
INSERT INTO grade_audit (student_id, subject, old_score, new_score, changed_by, change_time)
SELECT b.student_id, b.subject, b.score, g.score, g.updated_by, g.last_updated
FROM grade_baseline b
JOIN grades g ON b.student_id = g.student_id AND b.subject = g.subject
WHERE b.score <> g.score;


-- ============================================================
-- SECTION 3: INVESTIGATION
-- ============================================================

-- QUERY 1: Which grades changed, and by how much?
SELECT s.name, b.subject,
       b.score AS original_score,
       g.score AS modified_score,
       g.score - b.score AS score_difference,
       g.updated_by, g.last_updated
FROM grade_baseline b
JOIN grades g   ON b.student_id = g.student_id AND b.subject = g.subject
JOIN students s ON s.student_id = g.student_id
WHERE b.score <> g.score;

-- QUERY 2: Repeated failed logins within 10 minutes.
-- TIMESTAMPDIFF shows how long the failures lasted.
-- DATE_ADD in HAVING checks all failures fall within
-- 10 minutes of the first one.
SELECT username, ip_address,
       COUNT(*) AS failed_attempts,
       MIN(login_time) AS first_attempt,
       MAX(login_time) AS last_attempt,
       TIMESTAMPDIFF(SECOND, MIN(login_time), MAX(login_time)) AS duration_seconds
FROM login_logs
WHERE status = 'FAILED'
GROUP BY username, ip_address
HAVING COUNT(*) >= 5
   AND MAX(login_time) <= DATE_ADD(MIN(login_time), INTERVAL 10 MINUTE);

-- QUERY 3: Successful logins that followed 5+ failures
-- from the same account and IP within the previous 10 minutes.
SELECT success.username, success.ip_address,
       success.login_time AS successful_login_time, success.status
FROM login_logs success
WHERE success.status = 'SUCCESS'
  AND EXISTS (
      SELECT 1
      FROM login_logs failed
      WHERE failed.username   = success.username
        AND failed.ip_address = success.ip_address
        AND failed.status = 'FAILED'
        AND failed.login_time <  success.login_time
        AND failed.login_time >= DATE_SUB(success.login_time, INTERVAL 10 MINUTE)
      GROUP BY failed.username, failed.ip_address
      HAVING COUNT(*) >= 5
  );

-- QUERY 4: Incident timeline (logins and grade changes together).
SELECT login_time AS event_time,
       'AUTHENTICATION' AS event_type,
       username AS account_name,
       ip_address AS source,
       status AS event_description
FROM login_logs
WHERE login_time BETWEEN '2026-12-11 02:00:00' AND '2026-12-11 03:00:00'
UNION ALL
SELECT change_time,
       'GRADE MODIFICATION',
       changed_by,
       CAST(student_id AS CHAR),
       CONCAT(subject, ': ', old_score, ' changed to ', new_score)
FROM grade_audit
WHERE change_time BETWEEN '2026-12-11 02:00:00' AND '2026-12-11 03:00:00'
ORDER BY event_time;

-- QUERY 5: Everything changed under the admin account.
SELECT s.name, a.subject, a.old_score, a.new_score,
       a.changed_by, a.change_time
FROM grade_audit a
JOIN students s ON a.student_id = s.student_id
WHERE a.changed_by = 'admin'
ORDER BY a.change_time;

-- QUERY 6: Everything the suspicious IP did, in time order.
SELECT login_time, username, status
FROM login_logs
WHERE ip_address = '45.23.11.5'
ORDER BY login_time;

-- QUERY 7: Summary of the damage.
SELECT COUNT(*) AS modified_grade_records,
       ROUND(AVG(old_score), 2) AS average_original_score,
       ROUND(AVG(new_score), 2) AS average_modified_score
FROM grade_audit;


-- ============================================================
-- SECTION 4: VERIFICATION
-- ============================================================
SELECT COUNT(*) AS total_grade_rows FROM grades;   -- expect 48
SELECT * FROM grade_audit;                         -- expect 3 rows
SELECT * FROM login_logs;                          -- expect 13 rows

-- END OF PROJECT 01
