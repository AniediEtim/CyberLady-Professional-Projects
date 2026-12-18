
-- ============================================================
-- PROJECT 01: SCHOOL RESULT PORTAL SECURITY INVESTIGATION
-- PROJECT TITLE: WHO CHANGED THE GRADES?
--
-- ROLE: Junior SOC Analyst / Database Security Analyst
-- TOOL: MySQL Workbench
-- DATABASE: school_portal
--
-- SCENARIO:
-- Three students' Maths scores were changed overnight.
-- The investigation examines login records and grade changes
-- to identify suspicious activity and establish a timeline.
--
-- IMPORTANT:
-- This is a simulated security incident using synthetic data.
-- ============================================================


-- ============================================================
-- SECTION 1: DATABASE CREATION
-- ============================================================

-- Create the investigation database if it does not exist.
-- A database is a container for related tables.

CREATE DATABASE IF NOT EXISTS school_portal;

-- Select the database for all subsequent operations.

USE school_portal;


-- ============================================================
-- SECTION 2: RESET PREVIOUS TABLES
-- ============================================================

-- Remove existing tables so the script can be rerun.
-- DROP TABLE IF EXISTS avoids an error if a table is absent.
--
-- Tables with foreign-key dependencies must be dropped
-- before the tables they reference.

DROP TABLE IF EXISTS grade_audit;
DROP TABLE IF EXISTS grade_baseline;
DROP TABLE IF EXISTS login_logs;
DROP TABLE IF EXISTS grades;
DROP TABLE IF EXISTS students;


-- ============================================================
-- SECTION 3: CREATE STUDENTS TABLE
-- ============================================================

-- This table stores basic student information.

CREATE TABLE students (

    -- Unique identification number for each student.
    student_id INT PRIMARY KEY,

    -- Student's full name.
    name VARCHAR(50) NOT NULL,

    -- Student's current class.
    class VARCHAR(20) NOT NULL

);


-- ============================================================
-- SECTION 4: CREATE GRADES TABLE
-- ============================================================

-- This table stores examination scores.
-- It also records when and under which account a grade
-- was last updated.

CREATE TABLE grades (

    -- Identifies the student.
    student_id INT NOT NULL,

    -- Examination subject.
    subject VARCHAR(50) NOT NULL,

    -- Student's examination score.
    score INT NOT NULL,

    -- Date and time of the last grade update.
    last_updated DATETIME NOT NULL,

    -- Account recorded as responsible for the update.
    updated_by VARCHAR(50) NOT NULL,

    -- A student can have only one record per subject.
    PRIMARY KEY (student_id, subject),

    -- Connects the grade record to an existing student.
    FOREIGN KEY (student_id)
    REFERENCES students(student_id),

    -- Prevents examination scores outside the 0-100 range.
    CHECK (score BETWEEN 0 AND 100)

);


-- ============================================================
-- SECTION 5: CREATE LOGIN LOGS TABLE
-- ============================================================

-- This table stores authentication attempts.
-- It helps investigate suspicious login behaviour.

CREATE TABLE login_logs (

    -- Unique identifier for each login event.
    log_id INT AUTO_INCREMENT PRIMARY KEY,

    -- Username attempting to access the portal.
    username VARCHAR(50) NOT NULL,

    -- IP address from which the login originated.
    -- 45 characters supports standard IPv4 and IPv6 text.
    ip_address VARCHAR(45) NOT NULL,

    -- Date and time of the authentication attempt.
    login_time DATETIME NOT NULL,

    -- Authentication result: SUCCESS or FAILED.
    status VARCHAR(20) NOT NULL,

    -- Only SUCCESS and FAILED are accepted.
    CHECK (status IN ('SUCCESS', 'FAILED'))

);


-- ============================================================
-- SECTION 6: CREATE GRADE AUDIT TABLE
-- ============================================================

-- This table stores the before-and-after values of grade
-- modifications in our simulated investigation.
--
-- In a real production environment, audit records should
-- be generated automatically and protected from alteration.

CREATE TABLE grade_audit (

    -- Unique identifier for each audit event.
    audit_id INT AUTO_INCREMENT PRIMARY KEY,

    -- Student whose grade was modified.
    student_id INT NOT NULL,

    -- Subject affected by the modification.
    subject VARCHAR(50) NOT NULL,

    -- Score before modification.
    old_score INT NOT NULL,

    -- Score after modification.
    new_score INT NOT NULL,

    -- Account recorded as responsible.
    changed_by VARCHAR(50) NOT NULL,

    -- Date and time of the modification.
    change_time DATETIME NOT NULL

);


-- ============================================================
-- SECTION 7: INSERT STUDENT RECORDS
-- ============================================================

-- Insert 12 synthetic students into the students table.

INSERT INTO students (student_id, name, class)
VALUES
(1, 'Ada', 'SS2'),
(2, 'Chidi', 'SS2'),
(3, 'Mary', 'SS2'),
(4, 'Emeka', 'SS2'),
(5, 'Fatima', 'SS2'),
(6, 'Tunde', 'SS1'),
(7, 'Grace', 'SS1'),
(8, 'Ibrahim', 'SS1'),
(9, 'Ngozi', 'SS2'),
(10, 'Samuel', 'SS1'),
(11, 'Blessing', 'SS2'),
(12, 'Yusuf', 'SS1');


-- ============================================================
-- SECTION 8: GENERATE EXAMINATION RECORDS
-- ============================================================

-- Every student receives a score in four subjects.
--
-- CROSS JOIN combines every student with every subject.
--
-- 12 students x 4 subjects = 48 grade records.
--
-- FLOOR() removes the decimal portion of a number.
-- RAND(42) generates reproducible pseudo-random values
-- for this initial data generation.
--
-- The generated scores range from 30 to 95.

INSERT INTO grades
    (student_id, subject, score, last_updated, updated_by)

SELECT
    s.student_id,
    t.subject,
    30 + FLOOR(RAND(42) * 66),
    '2026-12-10 10:00:00',
    t.teacher

FROM students s

CROSS JOIN (

    SELECT 'Maths' AS subject, 'teacher_okon' AS teacher

    UNION ALL

    SELECT 'English', 'teacher_bello'

    UNION ALL

    SELECT 'Basic Science', 'teacher_eze'

    UNION ALL

    SELECT 'Civic Education', 'teacher_musa'

) AS t;


-- ============================================================
-- SECTION 9: CREATE ORIGINAL FAILING GRADES
-- ============================================================

-- Three students originally failed Maths.
-- These records establish the initial examination situation.

UPDATE grades
SET score = 28
WHERE student_id = 2
AND subject = 'Maths';

UPDATE grades
SET score = 31
WHERE student_id = 5
AND subject = 'Maths';

UPDATE grades
SET score = 24
WHERE student_id = 9
AND subject = 'Maths';


-- ============================================================
-- SECTION 10: PRESERVE ORIGINAL GRADES
-- ============================================================

-- Create a separate table containing the original grades.
-- This allows us to compare the original scores with
-- the scores recorded after the simulated incident.
--
-- This is a simulation of evidence preservation.
-- A production investigation should use immutable backups
-- or independently protected audit records.

CREATE TABLE grade_baseline AS

SELECT *
FROM grades;


-- ============================================================
-- SECTION 11: INSERT NORMAL LOGIN ACTIVITY
-- ============================================================

-- These records represent ordinary school login activity.
-- They provide baseline activity for comparison.

INSERT INTO login_logs
    (username, ip_address, login_time, status)

VALUES

('teacher_okon', '192.168.1.21',
 '2026-12-10 08:05:00', 'SUCCESS'),

('teacher_bello', '192.168.1.22',
 '2026-12-10 08:20:00', 'FAILED'),

('teacher_bello', '192.168.1.22',
 '2026-12-10 08:21:00', 'SUCCESS'),

('teacher_eze', '192.168.1.23',
 '2026-12-10 09:10:00', 'SUCCESS'),

('teacher_musa', '192.168.1.24',
 '2026-12-10 09:45:00', 'SUCCESS'),

('admin', '192.168.1.10',
 '2026-12-10 11:30:00', 'SUCCESS');


-- ============================================================
-- SECTION 12: INSERT SUSPICIOUS LOGIN ACTIVITY
-- ============================================================

-- These records simulate suspicious authentication activity.
--
-- The admin account experiences five failed login attempts
-- from the same external IP address.
--
-- A successful login follows the failed attempts.

INSERT INTO login_logs
    (username, ip_address, login_time, status)

VALUES

('teacher_okon', '45.23.11.5',
 '2026-12-11 02:05:00', 'FAILED'),

('admin', '45.23.11.5',
 '2026-12-11 02:10:00', 'FAILED'),

('admin', '45.23.11.5',
 '2026-12-11 02:11:00', 'FAILED'),

('admin', '45.23.11.5',
 '2026-12-11 02:12:00', 'FAILED'),

('admin', '45.23.11.5',
 '2026-12-11 02:13:00', 'FAILED'),

('admin', '45.23.11.5',
 '2026-12-11 02:14:00', 'FAILED'),

('admin', '45.23.11.5',
 '2026-12-11 02:15:00', 'SUCCESS');


-- ============================================================
-- SECTION 13: SIMULATE UNAUTHORIZED GRADE MODIFICATIONS
-- ============================================================

-- Three previously failing Maths scores are modified.
-- The account recorded as responsible is admin.
--
-- These are simulated database modifications.
-- They do not prove that a real attacker controlled admin.

UPDATE grades
SET score = 92,
    last_updated = '2026-12-11 02:16:00',
    updated_by = 'admin'
WHERE student_id = 2
AND subject = 'Maths';

UPDATE grades
SET score = 78,
    last_updated = '2026-12-11 02:17:00',
    updated_by = 'admin'
WHERE student_id = 5
AND subject = 'Maths';

UPDATE grades
SET score = 85,
    last_updated = '2026-12-11 02:18:00',
    updated_by = 'admin'
WHERE student_id = 9
AND subject = 'Maths';


-- ============================================================
-- SECTION 14: POPULATE SIMULATED GRADE AUDIT RECORDS
-- ============================================================

-- Record the original and modified scores.
-- This represents audit evidence supplied by our simulation.
--
-- Important: These records are inserted manually because
-- we are simulating an existing audit trail.

INSERT INTO grade_audit
    (student_id, subject, old_score, new_score,
     changed_by, change_time)

SELECT
    b.student_id,
    b.subject,
    b.score,
    g.score,
    g.updated_by,
    g.last_updated

FROM grade_baseline b

JOIN grades g
    ON b.student_id = g.student_id
    AND b.subject = g.subject

WHERE b.score <> g.score;


-- ============================================================
-- SECTION 15: INVESTIGATION QUERY 1
-- FIND STUDENTS WHOSE GRADES CHANGED
-- ============================================================

-- Compare original scores with current scores.
-- Only records with different scores are displayed.

SELECT

    s.name,
    b.subject,

    -- Original score before the simulated incident.
    b.score AS original_score,

    -- Current score after the simulated modification.
    g.score AS modified_score,

    -- Difference between the two scores.
    g.score - b.score AS score_difference,

    -- Account recorded as responsible.
    g.updated_by,

    -- Time the modification was recorded.
    g.last_updated

FROM grade_baseline b

JOIN grades g
    ON b.student_id = g.student_id
    AND b.subject = g.subject

JOIN students s
    ON s.student_id = g.student_id

WHERE b.score <> g.score;


-- ============================================================
-- SECTION 16: INVESTIGATION QUERY 2
-- DETECT REPEATED FAILED LOGIN ATTEMPTS
-- ============================================================

-- COUNT(*) counts the number of failed login records.
-- GROUP BY groups the records by username and IP address.
-- HAVING filters groups with at least five failed attempts.
--
-- TIMESTAMPDIFF calculates the time difference in minutes.
-- This checks whether the failures occurred within 10 minutes.


-- SECTION 16: INVESTIGATION QUERY 2
-- DETECT REPEATED FAILED LOGIN ATTEMPTS

SELECT
    username,
    ip_address,
    COUNT(*) AS failed_attempts,
    MIN(login_time) AS first_attempt,
    MAX(login_time) AS last_attempt,
    TIMESTAMPDIFF(
        SECOND,
        MIN(login_time),
        MAX(login_time)
    ) AS duration_seconds
FROM login_logs
WHERE status = 'FAILED'
GROUP BY username, ip_address
HAVING COUNT(*) >= 5
   AND MAX(login_time) <=
       DATE_ADD(MIN(login_time), INTERVAL 10 MINUTE);


-- ============================================================
-- SECTION 17: INVESTIGATION QUERY 3
-- FIND SUCCESSFUL LOGIN AFTER FAILED ATTEMPTS
-- ============================================================

-- Identify successful logins from IP addresses
-- that previously generated five or more failed attempts.
--
-- The EXISTS operator checks whether a matching group of
-- repeated failed attempts exists.

SELECT

    success.username,
    success.ip_address,
    success.login_time AS successful_login_time,
    success.status

FROM login_logs success

WHERE success.status = 'SUCCESS'

AND EXISTS (

    SELECT 1

    FROM login_logs failed

    WHERE failed.username = success.username

    AND failed.ip_address = success.ip_address

    AND failed.status = 'FAILED'

    AND failed.login_time < success.login_time

    AND failed.login_time >=
        DATE_SUB(success.login_time, INTERVAL 10 MINUTE)

    GROUP BY failed.username, failed.ip_address

    HAVING COUNT(*) >= 5

);


-- ============================================================
-- SECTION 18: INVESTIGATION QUERY 4
-- ESTABLISH THE INCIDENT TIMELINE
-- ============================================================

-- Display login activity and grade modification activity
-- in chronological order.
--
-- UNION ALL combines the two event sources.
-- It preserves all records, including duplicates.

SELECT

    login_time AS event_time,
    'AUTHENTICATION' AS event_type,
    username AS account_name,
    ip_address AS source,
    status AS event_description

FROM login_logs

WHERE login_time BETWEEN
    '2026-12-11 02:00:00'
    AND '2026-12-11 03:00:00'

UNION ALL

SELECT

    change_time AS event_time,
    'GRADE MODIFICATION' AS event_type,
    changed_by AS account_name,
    CAST(student_id AS CHAR) AS source,
    CONCAT(
        subject,
        ': ',
        old_score,
        ' changed to ',
        new_score
    ) AS event_description

FROM grade_audit

WHERE change_time BETWEEN
    '2026-12-11 02:00:00'
    AND '2026-12-11 03:00:00'

ORDER BY event_time;


-- ============================================================
-- SECTION 19: INVESTIGATION QUERY 5
-- IDENTIFY ALL MODIFICATIONS MADE UNDER ADMIN
-- ============================================================

-- Find all grade modifications recorded under admin.
-- This helps identify the scope of the simulated incident.

SELECT

    s.name,
    a.subject,
    a.old_score,
    a.new_score,
    a.changed_by,
    a.change_time

FROM grade_audit a

JOIN students s
    ON a.student_id = s.student_id

WHERE a.changed_by = 'admin'

ORDER BY a.change_time;


-- ============================================================
-- SECTION 20: FINAL INVESTIGATION SUMMARY
-- ============================================================

-- Count the number of modified grade records.
-- Calculate the average original and modified scores.

SELECT

    COUNT(*) AS modified_grade_records,

    ROUND(AVG(old_score), 2) AS average_original_score,

    ROUND(AVG(new_score), 2) AS average_modified_score

FROM grade_audit;


-- ============================================================
-- SECTION 21: DATABASE VERIFICATION
-- ============================================================

-- Display the final student records.
SELECT * FROM students;

-- Display all current examination grades.
SELECT * FROM grades;

-- Display all login activities.
SELECT * FROM login_logs;

-- Display all preserved original grades.
SELECT * FROM grade_baseline;

-- Display all simulated grade audit events.
SELECT * FROM grade_audit;


-- ============================================================
-- END OF PROJECT 01 SQL INVESTIGATION
-- ============================================================
