-- ==============================
-- ONLINE EXAMINATION SYSTEM
-- SQLite Compatible | One-Time Run
-- ==============================

-- ---------- TABLE CREATION ----------

CREATE TABLE Students (
    student_id INTEGER PRIMARY KEY AUTOINCREMENT,
    student_name TEXT,
    email TEXT,
    created_at TEXT DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Exams (
    exam_id INTEGER PRIMARY KEY AUTOINCREMENT,
    exam_name TEXT,
    subject TEXT,
    total_marks INTEGER,
    pass_marks INTEGER
);

CREATE TABLE Questions (
    question_id INTEGER PRIMARY KEY AUTOINCREMENT,
    exam_id INTEGER,
    question_text TEXT,
    correct_option TEXT,
    marks INTEGER,
    FOREIGN KEY (exam_id) REFERENCES Exams(exam_id)
);

CREATE TABLE Responses (
    response_id INTEGER PRIMARY KEY AUTOINCREMENT,
    student_id INTEGER,
    question_id INTEGER,
    selected_option TEXT,
    FOREIGN KEY (student_id) REFERENCES Students(student_id),
    FOREIGN KEY (question_id) REFERENCES Questions(question_id)
);

CREATE TABLE Results (
    result_id INTEGER PRIMARY KEY AUTOINCREMENT,
    student_id INTEGER,
    exam_id INTEGER,
    total_score INTEGER,
    result_status TEXT,
    FOREIGN KEY (student_id) REFERENCES Students(student_id),
    FOREIGN KEY (exam_id) REFERENCES Exams(exam_id)
);

-- ---------- MASTER DATA ----------

INSERT INTO Students (student_name, email) VALUES
('Amit Kumar', 'amit@gmail.com'),
('Ravi Singh', 'ravi@gmail.com');

INSERT INTO Exams (exam_name, subject, total_marks, pass_marks) VALUES
('Mid Term Exam', 'Mathematics', 100, 40);

INSERT INTO Questions (exam_id, question_text, correct_option, marks) VALUES
(1, '2 + 2 = ?', 'A', 10),
(1, '5 x 2 = ?', 'B', 10);

-- ---------- STUDENT RESPONSES ----------

INSERT INTO Responses (student_id, question_id, selected_option) VALUES
(1, 1, 'A'),
(1, 2, 'B'),
(2, 1, 'C'),
(2, 2, 'B');

-- ---------- RESULT CALCULATION ----------

INSERT INTO Results (student_id, exam_id, total_score, result_status)
SELECT
    r.student_id,
    q.exam_id,
    SUM(
        CASE
            WHEN r.selected_option = q.correct_option
            THEN q.marks
            ELSE 0
        END
    ) AS total_score,
    CASE
        WHEN SUM(
            CASE
                WHEN r.selected_option = q.correct_option
                THEN q.marks
                ELSE 0
            END
        ) >= e.pass_marks
        THEN 'PASS'
        ELSE 'FAIL'
    END AS result_status
FROM Responses r
JOIN Questions q ON r.question_id = q.question_id
JOIN Exams e ON q.exam_id = e.exam_id
GROUP BY r.student_id, q.exam_id;

-- ---------- REPORTING QUERIES ----------

-- Students scoring above threshold
SELECT s.student_name, res.total_score
FROM Results res
JOIN Students s ON res.student_id = s.student_id
WHERE res.total_score > 15;

-- Top performers
SELECT s.student_name, res.total_score
FROM Results res
JOIN Students s ON res.student_id = s.student_id
ORDER BY res.total_score DESC;

-- Pass rate report
SELECT
    COUNT(*) AS total_students,
    SUM(CASE WHEN result_status = 'PASS' THEN 1 ELSE 0 END) AS passed_students,
    ROUND(
        (SUM(CASE WHEN result_status = 'PASS' THEN 1 ELSE 0 END) * 100.0) / COUNT(*),
        2
    ) AS pass_percentage
FROM Results;

-- Subject-wise average score
SELECT
    e.subject,
    AVG(res.total_score) AS average_score
FROM Results res
JOIN Exams e ON res.exam_id = e.exam_id
GROUP BY e.subject;
