-- COMPLETE EDTECH EXAM MANAGEMENT SCRIPT
-- AI-Driven Descriptive Answer Evaluation System for Multi-Institutional Exam Management
-- Aditya Semwal | Roll No. 2510992904 | Section G-8

-- PHASE 3 SCHEMA AND SAMPLE DATA
CREATE DATABASE IF NOT EXISTS edtech_exam_management;

USE edtech_exam_management;

CREATE TABLE institution (
    InstitutionID BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    InstitutionCode VARCHAR(32) NOT NULL UNIQUE,
    Name VARCHAR(150) NOT NULL CHECK (TRIM(Name) != ''),
    Address VARCHAR(500) NOT NULL CHECK (TRIM(Address) != ''),
    Email VARCHAR(254) NOT NULL CHECK (TRIM(Email) != ''),
    Phone VARCHAR(30)
);

CREATE TABLE admin_user (
    AdminID BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    InstitutionID BIGINT UNSIGNED NOT NULL,
    Name VARCHAR(150) NOT NULL CHECK (TRIM(Name) != ''),
    Email VARCHAR(254) NOT NULL CHECK (TRIM(Email) != ''),
    Role VARCHAR(50),
    
    CONSTRAINT fk_admin_institution 
        FOREIGN KEY (InstitutionID) 
        REFERENCES institution(InstitutionID) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
        
    CONSTRAINT uq_institution_email 
        UNIQUE (InstitutionID, Email),
        
    CONSTRAINT uq_admin_institution 
        UNIQUE (AdminID, InstitutionID)
);

CREATE TABLE teacher (
    TeacherID BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    InstitutionID BIGINT UNSIGNED NOT NULL,
    Name VARCHAR(150) NOT NULL CHECK (TRIM(Name) != ''),
    Email VARCHAR(254) NOT NULL CHECK (TRIM(Email) != ''),
    Specialisation VARCHAR(120) NOT NULL CHECK (TRIM(Specialisation) != ''),
    Phone VARCHAR(30),  
    
    CONSTRAINT fk_teacher_institution
        FOREIGN KEY (InstitutionID) 
        REFERENCES institution(InstitutionID) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
        
    CONSTRAINT uq_teacher_institution_email 
        UNIQUE (InstitutionID, Email)
);

CREATE TABLE student (
    StudentID BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    InstitutionID BIGINT UNSIGNED NOT NULL,
    Name VARCHAR(150) NOT NULL CHECK (TRIM(Name) != ''),
    Email VARCHAR(254) NOT NULL CHECK (TRIM(Email) != ''),
    EnrollmentStatus VARCHAR(30) NOT NULL CHECK (TRIM(EnrollmentStatus) != ''),
    Phone VARCHAR(30),
    
    CONSTRAINT fk_student_institution 
        FOREIGN KEY (InstitutionID) 
        REFERENCES institution(InstitutionID) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
        
    CONSTRAINT uq_student_email 
        UNIQUE (InstitutionID, Email)
);

CREATE TABLE course (
    CourseID BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    InstitutionID BIGINT UNSIGNED NOT NULL,
    AdminID BIGINT UNSIGNED NOT NULL,
    Name VARCHAR(150) NOT NULL CHECK (TRIM(Name) != ''),
    CourseCode VARCHAR(40) NOT NULL CHECK (TRIM(CourseCode) != ''),
    DateCreatedOn DATE NOT NULL,
    EndDate DATE NOT NULL,
    Details TEXT NULL,

    CONSTRAINT chk_course_dates
        CHECK (EndDate > DateCreatedOn),

    CONSTRAINT fk_course_institution 
        FOREIGN KEY (InstitutionID) 
        REFERENCES institution(InstitutionID) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
        
    CONSTRAINT fk_course_admin_institution 
        FOREIGN KEY (AdminID, InstitutionID) 
        REFERENCES admin_user(AdminID, InstitutionID) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
        
    CONSTRAINT uq_course_code 
        UNIQUE (InstitutionID, CourseCode)
);

CREATE TABLE exam (
    ExamID BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    CourseID BIGINT UNSIGNED NOT NULL,
    TeacherID BIGINT UNSIGNED NOT NULL,
    Title VARCHAR(200) NOT NULL CHECK (TRIM(Title) != ''),
    Status VARCHAR(20) NOT NULL CHECK (Status IN ('DRAFT', 'PUBLISHED', 'CLOSED')),
    StartDateTime DATETIME NOT NULL,
    EndDateTime DATETIME NOT NULL,
    NumberOfQuestions SMALLINT UNSIGNED NOT NULL CHECK (NumberOfQuestions >= 1),
	
    CONSTRAINT chk_exam_date
		CHECK (EndDateTime > StartDateTime),

    CONSTRAINT fk_exam_course 
        FOREIGN KEY (CourseID) 
        REFERENCES course(CourseID) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
        
    CONSTRAINT fk_exam_teacher 
        FOREIGN KEY (TeacherID) 
        REFERENCES teacher(TeacherID) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE
);

CREATE TABLE question (
    QuestionID BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    ExamID BIGINT UNSIGNED NOT NULL,
    QuestionNumber SMALLINT UNSIGNED NOT NULL CHECK (QuestionNumber >= 1),
    QuestionText TEXT NOT NULL CHECK (CHAR_LENGTH(TRIM(QuestionText)) > 0),
    IdealAnswer TEXT NOT NULL CHECK (CHAR_LENGTH(TRIM(IdealAnswer)) > 0),
    Marks DECIMAL(7,2) NOT NULL CHECK (Marks > 0),

    CONSTRAINT fk_question_exam 
        FOREIGN KEY (ExamID) 
        REFERENCES exam(ExamID) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
        
    CONSTRAINT uq_question_number 
        UNIQUE (ExamID, QuestionNumber)
);

CREATE TABLE enrollment (
    StudentID BIGINT UNSIGNED NOT NULL,
    CourseID BIGINT UNSIGNED NOT NULL,
    DateOfEnrollment DATE NOT NULL,
    Status VARCHAR(20) NOT NULL CHECK (Status IN ('ACTIVE', 'COMPLETED')),
    
    PRIMARY KEY (StudentID, CourseID),

    CONSTRAINT fk_enrollment_student 
        FOREIGN KEY (StudentID) 
        REFERENCES student(StudentID) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
        
    CONSTRAINT fk_enrollment_course 
        FOREIGN KEY (CourseID) 
        REFERENCES course(CourseID) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE
);

CREATE TABLE submission (
    SubmissionID BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    StudentID BIGINT UNSIGNED NOT NULL,
    ExamID BIGINT UNSIGNED NOT NULL,
    StartedAt DATETIME NOT NULL,
    SubmittedAt DATETIME NULL,
    Status VARCHAR(20) NOT NULL CHECK (Status IN ('IN_PROGRESS', 'SUBMITTED', 'GRADED')),

    CONSTRAINT fk_submission_student 
        FOREIGN KEY (StudentID) 
        REFERENCES student(StudentID) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
        
    CONSTRAINT fk_submission_exam 
        FOREIGN KEY (ExamID) 
        REFERENCES exam(ExamID) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
        
    CONSTRAINT uq_submission_student_exam UNIQUE (StudentID, ExamID),

    CONSTRAINT chk_submission_time 
        CHECK (SubmittedAt IS NULL OR SubmittedAt > StartedAt)
);

CREATE TABLE answer (
    AnswerID BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    SubmissionID BIGINT UNSIGNED NOT NULL,
    QuestionID BIGINT UNSIGNED NOT NULL,
    AnswerText TEXT NOT NULL CHECK (CHAR_LENGTH(TRIM(AnswerText)) > 0),
    LastUpdatedAt DATETIME NOT NULL,

    CONSTRAINT fk_answer_submission 
        FOREIGN KEY (SubmissionID) 
        REFERENCES submission(SubmissionID) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
        
    CONSTRAINT fk_answer_question 
        FOREIGN KEY (QuestionID) 
        REFERENCES question(QuestionID) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
        
    CONSTRAINT uq_answer_question_submission 
        UNIQUE (SubmissionID, QuestionID)
);

CREATE TABLE ai_evaluation (
    EvaluationID BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    AnswerID BIGINT UNSIGNED NOT NULL,
    AIScore DECIMAL(7,2) NULL CHECK (AIScore IS NULL OR AIScore >= 0),
    AIFeedback TEXT NULL,
    ModelVersion VARCHAR(80) NOT NULL,
    Status VARCHAR(20) NOT NULL CHECK (Status IN ('PENDING', 'PROCESSING', 'COMPLETED', 'FAILED')),
    EvaluatedAt DATETIME NULL,

    CONSTRAINT fk_ai_evaluation_answer 
        FOREIGN KEY (AnswerID) 
        REFERENCES answer(AnswerID) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
        
    CONSTRAINT chk_ai_feedback_completion 
        CHECK (
            (Status = 'COMPLETED' AND AIScore IS NOT NULL AND AIFeedback IS NOT NULL)
            OR (Status <> 'COMPLETED' AND AIScore IS NULL AND AIFeedback IS NULL)
        )
);

CREATE TABLE score_override (
    OverrideID BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    AnswerID BIGINT UNSIGNED NOT NULL,
    TeacherID BIGINT UNSIGNED NOT NULL,
    OverrideScore DECIMAL(7,2) NOT NULL CHECK (OverrideScore >= 0),
    OverrideFeedback TEXT NULL,
    OverriddenAt DATETIME NOT NULL,

    CONSTRAINT fk_override_answer 
        FOREIGN KEY (AnswerID) 
        REFERENCES answer(AnswerID) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
        
    CONSTRAINT fk_override_teacher 
        FOREIGN KEY (TeacherID) 
        REFERENCES teacher(TeacherID) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
        
    CONSTRAINT uq_override_answer 
        UNIQUE (AnswerID)
);
-- Sample records for demonstrations
INSERT INTO institution (InstitutionCode, Name, Address, Email, Phone) VALUES
('NORTH-01', 'Northfield Learning Institute', '12 College Road', 'office@northfield.example', '555-0101');

INSERT INTO admin_user (InstitutionID, Name, Email, Role) VALUES
(1, 'Asha Mehta', 'asha.admin@northfield.example', 'Institution Admin');

INSERT INTO teacher (InstitutionID, Name, Email, Specialisation, Phone) VALUES
(1, 'Ravi Kapoor', 'ravi.teacher@northfield.example', 'Computer Science', '555-0102');

INSERT INTO student (InstitutionID, Name, Email, EnrollmentStatus, Phone) VALUES
(1, 'Mira Shah', 'mira.student@northfield.example', 'ACTIVE', '555-0103'),
(1, 'Kabir Rao', 'kabir.student@northfield.example', 'ACTIVE', '555-0104');

INSERT INTO course (InstitutionID, AdminID, Name, CourseCode, DateCreatedOn, EndDate, Details) VALUES
(1, 1, 'Database Systems', 'DBMS-301', '2026-01-01', '2026-12-31', 'Relational design and SQL');

INSERT INTO exam (CourseID, TeacherID, Title, Status, StartDateTime, EndDateTime, NumberOfQuestions) VALUES
(1, 1, 'Normalization and SQL Assessment', 'PUBLISHED', '2026-11-01 09:00:00', '2026-11-01 10:00:00', 2);

INSERT INTO question (ExamID, QuestionNumber, QuestionText, IdealAnswer, Marks) VALUES
(1, 1, 'What is a functional dependency?', 'A relationship in which one attribute set determines another attribute set.', 10.00),
(1, 2, 'Why is a composite key used?', 'It identifies a row using more than one attribute when no single attribute is sufficient.', 10.00);

INSERT INTO enrollment (StudentID, CourseID, DateOfEnrollment, Status) VALUES
(1, 1, '2026-01-10', 'ACTIVE'),
(2, 1, '2026-01-12', 'ACTIVE');

INSERT INTO submission (StudentID, ExamID, StartedAt, SubmittedAt, Status) VALUES
(1, 1, '2026-11-01 09:05:00', '2026-11-01 09:42:00', 'SUBMITTED');

INSERT INTO answer (SubmissionID, QuestionID, AnswerText, LastUpdatedAt) VALUES
(1, 1, 'A functional dependency means the value of one determinant uniquely identifies the dependent value.', '2026-11-01 09:20:00'),
(1, 2, 'A composite key combines attributes to uniquely identify a row.', '2026-11-01 09:40:00');

INSERT INTO ai_evaluation (AnswerID, AIScore, AIFeedback, ModelVersion, Status, EvaluatedAt) VALUES
(1, 8.50, 'Accurate definition; add a concrete example for full credit.', 'demo-1.0', 'COMPLETED', '2026-11-01 09:45:00'),
(2, NULL, NULL, 'demo-1.0', 'PENDING', NULL);

INSERT INTO score_override (AnswerID, TeacherID, OverrideScore, OverrideFeedback, OverriddenAt) VALUES
(2, 1, 9.00, 'Awarded credit for the correct explanation.', '2026-11-01 10:15:00');

-- PHASE 3 VERIFICATION AND REPORTING QUERIES
SHOW TABLES;

-- Enrollments by course
SELECT c.CourseCode, c.Name AS CourseName, s.Name AS StudentName,
       e.DateOfEnrollment, e.Status AS CourseEnrollmentStatus
FROM enrollment e
JOIN student s ON s.StudentID = e.StudentID
JOIN course c ON c.CourseID = e.CourseID
ORDER BY c.CourseCode, s.Name;

-- Questions and maximum marks by exam
SELECT ex.Title, q.QuestionNumber, q.QuestionText, q.Marks
FROM exam ex
JOIN question q ON q.ExamID = ex.ExamID
ORDER BY ex.ExamID, q.QuestionNumber;

-- Students and their submissions, including students with no submission yet
SELECT s.Name AS StudentName,
       sub.Status AS SubmissionStatus,
       sub.StartedAt,
       sub.SubmittedAt
FROM student s
LEFT JOIN submission sub ON sub.StudentID = s.StudentID
ORDER BY s.StudentID;

SELECT a.AnswerID
FROM answer a
JOIN submission sub ON sub.SubmissionID = a.SubmissionID
JOIN question q ON q.QuestionID = a.QuestionID
WHERE sub.ExamID <> q.ExamID;

-- Uncomment and run individually to demonstrate constraint failures:
-- INSERT INTO enrollment (StudentID, CourseID, DateOfEnrollment, Status)
-- VALUES (999, 1, '2026-02-01', 'ACTIVE'); -- invalid student foreign key
-- INSERT INTO question (ExamID, QuestionNumber, QuestionText, IdealAnswer, Marks)
-- VALUES (1, 1, 'Duplicate number', 'Example', 5.00); -- duplicate (ExamID, QuestionNumber)

-- PHASE 4 STORED PROGRAMS
DROP TRIGGER IF EXISTS trg_score_override_validate;
DROP TRIGGER IF EXISTS trg_ai_evaluation_autograde;
DROP PROCEDURE IF EXISTS sp_submission_readiness_report;
DROP PROCEDURE IF EXISTS sp_exam_score_report;
DROP PROCEDURE IF EXISTS sp_finalize_submission;
DROP PROCEDURE IF EXISTS sp_apply_score_override;
DROP FUNCTION IF EXISTS fn_final_answer_score;
DROP FUNCTION IF EXISTS fn_submission_score;

DELIMITER $$

-- Function 1: teacher override takes precedence; otherwise use latest completed AI score.
CREATE FUNCTION fn_final_answer_score(p_answer_id BIGINT UNSIGNED)
RETURNS DECIMAL(7,2)
READS SQL DATA
BEGIN
  DECLARE v_score DECIMAL(7,2) DEFAULT NULL;
  SELECT COALESCE(
    (SELECT so.OverrideScore
       FROM score_override so
      WHERE so.AnswerID = p_answer_id),
    (SELECT ae.AIScore
       FROM ai_evaluation ae
      WHERE ae.AnswerID = p_answer_id AND ae.Status = 'COMPLETED'
      ORDER BY ae.EvaluatedAt DESC, ae.EvaluationID DESC
      LIMIT 1)
  ) INTO v_score;
  RETURN v_score;
END$$

-- Function 2: sum the effective answer scores for one submission.
CREATE FUNCTION fn_submission_score(p_submission_id BIGINT UNSIGNED)
RETURNS DECIMAL(9,2)
READS SQL DATA
BEGIN
  DECLARE v_total DECIMAL(9,2) DEFAULT 0.00;
  SELECT COALESCE(SUM(fn_final_answer_score(a.AnswerID)), 0.00)
    INTO v_total
    FROM answer a
   WHERE a.SubmissionID = p_submission_id;
  RETURN v_total;
END$$

-- Procedure 1: finalize only a submitted attempt with a score for every answer.
CREATE PROCEDURE sp_finalize_submission(IN p_submission_id BIGINT UNSIGNED)
main: BEGIN
  DECLARE v_status VARCHAR(20) DEFAULT NULL;
  DECLARE v_answers INT DEFAULT 0;
  DECLARE v_unscored INT DEFAULT 0;
  SELECT Status INTO v_status
    FROM submission WHERE SubmissionID = p_submission_id;
  IF v_status IS NULL THEN
    SELECT 'ERROR: submission not found' AS message;
    LEAVE main;
  END IF;
  IF v_status = 'IN_PROGRESS' THEN
    SELECT 'ERROR: submission has not been submitted' AS message;
    LEAVE main;
  END IF;
  SELECT COUNT(*),
         COALESCE(SUM(fn_final_answer_score(a.AnswerID) IS NULL), 0)
    INTO v_answers, v_unscored
    FROM answer a WHERE a.SubmissionID = p_submission_id;
  IF v_answers = 0 OR v_unscored > 0 THEN
    SELECT 'WAITING: answers are missing final scores' AS message,
           v_answers AS answer_count, v_unscored AS unscored_answers;
    LEAVE main;
  END IF;
  UPDATE submission SET Status = 'GRADED'
   WHERE SubmissionID = p_submission_id;
  SELECT p_submission_id AS SubmissionID, 'GRADED' AS Status,
         fn_submission_score(p_submission_id) AS FinalScore,
         v_answers AS ScoredAnswers;
END$$

-- Procedure 2: add or replace a teacher override; the trigger checks the mark limit.
CREATE PROCEDURE sp_apply_score_override(
  IN p_answer_id BIGINT UNSIGNED,
  IN p_teacher_id BIGINT UNSIGNED,
  IN p_override_score DECIMAL(7,2),
  IN p_feedback TEXT
)
BEGIN
  DECLARE v_max_marks DECIMAL(7,2) DEFAULT NULL;
  DECLARE v_submission_status VARCHAR(20) DEFAULT NULL;

  -- Validate before the upsert. A duplicate AnswerID takes the UPDATE path,
  -- so the BEFORE INSERT trigger alone would not check its new score.
  SELECT q.Marks, s.Status INTO v_max_marks, v_submission_status
  FROM answer a
  JOIN question q ON q.QuestionID = a.QuestionID
  JOIN submission s ON s.SubmissionID = a.SubmissionID
  WHERE a.AnswerID = p_answer_id;

  IF v_max_marks IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Answer does not exist';
  END IF;
  IF p_override_score IS NULL OR p_override_score < 0
     OR p_override_score > v_max_marks THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Override score must be within question marks';
  END IF;
  IF v_submission_status = 'IN_PROGRESS' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot override an in-progress answer';
  END IF;

  INSERT INTO score_override
    (AnswerID, TeacherID, OverrideScore, OverrideFeedback, OverriddenAt)
  VALUES
    (p_answer_id, p_teacher_id, p_override_score, p_feedback, NOW())
  ON DUPLICATE KEY UPDATE
    TeacherID = VALUES(TeacherID),
    OverrideScore = VALUES(OverrideScore),
    OverrideFeedback = VALUES(OverrideFeedback),
    OverriddenAt = VALUES(OverriddenAt);
  SELECT AnswerID, TeacherID, OverrideScore, OverrideFeedback, OverriddenAt
    FROM score_override WHERE AnswerID = p_answer_id;
END$$

-- Cursor 1: report readiness and score for every submitted attempt.
CREATE PROCEDURE sp_submission_readiness_report()
BEGIN
  DECLARE v_done TINYINT DEFAULT 0;
  DECLARE v_submission BIGINT UNSIGNED;
  DECLARE v_student BIGINT UNSIGNED;
  DECLARE v_exam BIGINT UNSIGNED;
  DECLARE v_status VARCHAR(20);
  DECLARE v_answer_count INT;
  DECLARE v_unscored INT;
  DECLARE cur_sub CURSOR FOR
    SELECT SubmissionID, StudentID, ExamID, Status
      FROM submission WHERE Status IN ('SUBMITTED','GRADED')
     ORDER BY ExamID, SubmissionID;
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
  DROP TEMPORARY TABLE IF EXISTS tmp_submission_readiness;
  CREATE TEMPORARY TABLE tmp_submission_readiness (
    SubmissionID BIGINT UNSIGNED,
    StudentID BIGINT UNSIGNED,
    ExamID BIGINT UNSIGNED,
    CurrentStatus VARCHAR(20),
    AnswerCount INT,
    UnscoredAnswers INT,
    FinalScore DECIMAL(9,2),
    Readiness VARCHAR(20)
  );
  OPEN cur_sub;
  read_loop: LOOP
    FETCH cur_sub INTO v_submission, v_student, v_exam, v_status;
    IF v_done = 1 THEN LEAVE read_loop; END IF;
    SELECT COUNT(*), COALESCE(SUM(fn_final_answer_score(a.AnswerID) IS NULL),0)
      INTO v_answer_count, v_unscored
      FROM answer a WHERE a.SubmissionID = v_submission;
    INSERT INTO tmp_submission_readiness
    VALUES (v_submission, v_student, v_exam, v_status,
            v_answer_count, v_unscored,
            fn_submission_score(v_submission),
            CASE WHEN v_answer_count > 0 AND v_unscored = 0
                 THEN 'READY' ELSE 'WAITING' END);
  END LOOP;
  CLOSE cur_sub;
  SELECT * FROM tmp_submission_readiness
   ORDER BY ExamID, SubmissionID;
  DROP TEMPORARY TABLE tmp_submission_readiness;
END$$

-- Cursor 2: one row per submitted student attempt for the selected exam.
CREATE PROCEDURE sp_exam_score_report(IN p_exam_id BIGINT UNSIGNED)
BEGIN
  DECLARE v_done TINYINT DEFAULT 0;
  DECLARE v_submission BIGINT UNSIGNED;
  DECLARE v_student BIGINT UNSIGNED;
  DECLARE v_status VARCHAR(20);
  DECLARE v_score DECIMAL(9,2);
  DECLARE cur_exam CURSOR FOR
    SELECT SubmissionID, StudentID, Status
      FROM submission
     WHERE ExamID = p_exam_id AND Status IN ('SUBMITTED','GRADED')
     ORDER BY StudentID;
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
  DROP TEMPORARY TABLE IF EXISTS tmp_exam_scores;
  CREATE TEMPORARY TABLE tmp_exam_scores (
    SubmissionID BIGINT UNSIGNED,
    StudentID BIGINT UNSIGNED,
    StudentName VARCHAR(150),
    Status VARCHAR(20),
    FinalScore DECIMAL(9,2),
    MaximumMarks DECIMAL(9,2)
  );
  OPEN cur_exam;
  read_loop: LOOP
    FETCH cur_exam INTO v_submission, v_student, v_status;
    IF v_done = 1 THEN LEAVE read_loop; END IF;
    SET v_score = fn_submission_score(v_submission);
    INSERT INTO tmp_exam_scores
    SELECT v_submission, v_student, s.Name, v_status, v_score,
           (SELECT COALESCE(SUM(q.Marks),0)
              FROM question q WHERE q.ExamID = p_exam_id)
      FROM student s WHERE s.StudentID = v_student;
  END LOOP;
  CLOSE cur_exam;
  SELECT * FROM tmp_exam_scores ORDER BY StudentID;
  DROP TEMPORARY TABLE tmp_exam_scores;
END$$

-- Trigger 1: reject override scores above the question's maximum marks.
CREATE TRIGGER trg_score_override_validate
BEFORE INSERT ON score_override
FOR EACH ROW
BEGIN
  DECLARE v_max_marks DECIMAL(7,2) DEFAULT NULL;
  DECLARE v_status VARCHAR(20) DEFAULT NULL;
  SELECT q.Marks, s.Status INTO v_max_marks, v_status
    FROM answer a
    JOIN question q ON q.QuestionID = a.QuestionID
    JOIN submission s ON s.SubmissionID = a.SubmissionID
   WHERE a.AnswerID = NEW.AnswerID;
  IF v_max_marks IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Answer does not exist';
  END IF;
  IF NEW.OverrideScore < 0 OR NEW.OverrideScore > v_max_marks THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Override score must be within question marks';
  END IF;
  IF v_status = 'IN_PROGRESS' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot override an in-progress answer';
  END IF;
END$$

-- Trigger 2: after a completed AI evaluation, mark the attempt GRADED when every
-- answer has either a completed AI score or a teacher override.
CREATE TRIGGER trg_ai_evaluation_autograde
AFTER INSERT ON ai_evaluation
FOR EACH ROW
BEGIN
  DECLARE v_submission BIGINT UNSIGNED DEFAULT NULL;
  IF NEW.Status = 'COMPLETED' THEN
    SELECT a.SubmissionID INTO v_submission
      FROM answer a WHERE a.AnswerID = NEW.AnswerID;
    IF v_submission IS NOT NULL AND NOT EXISTS (
      SELECT 1 FROM answer a
       WHERE a.SubmissionID = v_submission
         AND NOT EXISTS (SELECT 1 FROM score_override so WHERE so.AnswerID = a.AnswerID)
         AND NOT EXISTS (SELECT 1 FROM ai_evaluation ae
                          WHERE ae.AnswerID = a.AnswerID
                            AND ae.Status = 'COMPLETED'
                            AND ae.AIScore IS NOT NULL)
    ) THEN
      UPDATE submission SET Status = 'GRADED'
       WHERE SubmissionID = v_submission AND Status = 'SUBMITTED';
    END IF;
  END IF;
END$$

DELIMITER ;

-- PART 3. READ-ONLY CHECKS (safe to repeat)
USE edtech_exam_management;
SELECT DATABASE() AS ActiveSchema;
SHOW TABLES;
SHOW PROCEDURE STATUS WHERE Db = 'edtech_exam_management';
SHOW FUNCTION STATUS WHERE Db = 'edtech_exam_management';
SHOW TRIGGERS FROM edtech_exam_management;

-- The original sample has submission 1 with two answers.
-- Answer 1 has AI score 8.50. Answer 2 has override 9.00.
-- Initial FinalScore should therefore be 17.50 of 20.00.
CALL sp_submission_readiness_report();
CALL sp_exam_score_report(1);
SELECT AnswerID, fn_final_answer_score(AnswerID) AS FinalAnswerScore
FROM answer ORDER BY AnswerID;
SELECT SubmissionID, fn_submission_score(SubmissionID) AS FinalScore
FROM submission ORDER BY SubmissionID;
SELECT s.SubmissionID, st.Name AS StudentName, s.Status,
       fn_submission_score(s.SubmissionID) AS FinalScore
FROM submission s
JOIN student st ON st.StudentID = s.StudentID
ORDER BY s.SubmissionID;

-- PART 4. OPTIONAL DATA-CHANGING DEMONSTRATIONS
-- A. Finalize the already-scored sample submission.
-- CALL sp_finalize_submission(1);
-- SELECT SubmissionID, Status FROM submission WHERE SubmissionID = 1;

-- B. Change Answer 2's override from 9.00 to 8.75.
-- The score becomes 8.50 + 8.75 = 17.25.
-- CALL sp_apply_score_override(
--   2, 1, 8.75, 'Teacher reviewed and adjusted the score.'
-- );
-- SELECT SubmissionID, fn_submission_score(SubmissionID) AS FinalScore
-- FROM submission WHERE SubmissionID = 1;

-- C. Trigger 1: run this statement by itself. Error 1644 is expected.
-- INSERT INTO score_override
--   (AnswerID, TeacherID, OverrideScore, OverrideFeedback, OverriddenAt)
-- VALUES (1, 1, 11.00, 'Invalid test score', NOW());
-- Expected: Override score must be within question marks.

-- D. Trigger 2: run on a fresh copy BEFORE block A if you want to see
-- the automatic change from SUBMITTED to GRADED for submission 1.
-- Answer 2 already has an override, so both answers have final scores.
-- INSERT INTO ai_evaluation
--   (AnswerID, AIScore, AIFeedback, ModelVersion, Status, EvaluatedAt)
-- VALUES (2, 8.00, 'Completed test evaluation.',
--         'demo-phase4', 'COMPLETED', NOW());
-- SELECT SubmissionID, Status FROM submission WHERE SubmissionID = 1;

-- E. Verify the override procedure also rejects an invalid UPDATE value.
-- Run by itself; its existing Answer 2 override must remain unchanged.
-- CALL sp_apply_score_override(2, 1, 11.00, 'Invalid test score');
-- Expected: Override score must be within question marks.
