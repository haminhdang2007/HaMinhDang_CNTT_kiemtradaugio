CREATE DATABASE kiemtradaugio;
USE kiemtradaugio;

CREATE TABLE Department (
    DeptID VARCHAR(5) PRIMARY KEY,
    DeptName VARCHAR(50)
);

CREATE TABLE Student (
    StudentID VARCHAR(6) PRIMARY KEY,
    FullName VARCHAR(50),
    Gender VARCHAR(10),
    BirthDate DATE,
    DeptID VARCHAR(5),
    FOREIGN KEY (DeptID) REFERENCES Department(DeptID)
);

CREATE TABLE Course (
    CourseID VARCHAR(6) PRIMARY KEY,
    CourseName VARCHAR(50),
    Credits INT
);

CREATE TABLE Enrollment (
    StudentID VARCHAR(6),
    CourseID VARCHAR(6),
    Score DECIMAL(4,2),
    PRIMARY KEY (StudentID, CourseID),
    FOREIGN KEY (StudentID) REFERENCES Student(StudentID),
    FOREIGN KEY (CourseID) REFERENCES Course(CourseID)
);

INSERT INTO Department VALUES
('D001', 'Information Technology'),
('D002', 'Business Administration'),
('D003', 'English');

INSERT INTO Student VALUES
('S00001', 'Nguyen Van A', 'Male', '2003-01-15', 'D001'),
('S00002', 'Tran Thi B', 'Female', '2003-05-20', 'D001'),
('S00003', 'Le Van C', 'Male', '2002-11-10', 'D002'),
('S00004', 'Pham Thi D', 'Female', '2003-07-01', 'D003');

INSERT INTO Course VALUES
('C00001', 'Database Systems', 3),
('C00002', 'Programming', 4),
('C00003', 'Marketing', 2);

INSERT INTO Enrollment VALUES
('S00001', 'C00001', 8.50),
('S00002', 'C00001', 9.25),
('S00003', 'C00001', 7.00),
('S00001', 'C00002', 8.00);

CREATE VIEW ViewStudentBasic AS
SELECT 
    s.StudentID,
    s.FullName,
    d.DeptName
FROM Student s
JOIN Department d
ON s.DeptID = d.DeptID;

SELECT * FROM ViewStudentBasic;

CREATE INDEX idxFullName
ON Student(FullName);

DELIMITER $$

CREATE PROCEDURE GetStudentsIT()
BEGIN
    SELECT 
        s.StudentID,
        s.FullName,
        s.Gender,
        s.BirthDate,
        d.DeptName
    FROM Student s
    JOIN Department d
        ON s.DeptID = d.DeptID
    WHERE d.DeptName = 'Information Technology';
END $$

DELIMITER ;

CALL GetStudentsIT();

CREATE VIEW ViewStudentCountByDept AS
SELECT 
    d.DeptName,
    COUNT(s.StudentID) AS TotalStudents
FROM Department d
LEFT JOIN Student s
    ON d.DeptID = s.DeptID
GROUP BY d.DeptName;

SELECT *
FROM ViewStudentCountByDept
WHERE TotalStudents = (
    SELECT MAX(TotalStudents)
    FROM ViewStudentCountByDept
);

DELIMITER $$

CREATE PROCEDURE GetTopScoreStudent(
    IN varCourseID VARCHAR(6)
)
BEGIN
    SELECT 
        s.StudentID,
        s.FullName,
        e.Score,
        c.CourseName
    FROM Enrollment e
    JOIN Student s
        ON e.StudentID = s.StudentID
    JOIN Course c
        ON e.CourseID = c.CourseID
    WHERE e.CourseID = varCourseID
      AND e.Score = (
            SELECT MAX(Score)
            FROM Enrollment
            WHERE CourseID = varCourseID
      );
END $$

DELIMITER ;

CALL GetTopScoreStudent('C00001');

CREATE VIEW ViewITEnrollmentDB AS
SELECT 
    e.StudentID,
    s.FullName,
    d.DeptName,
    e.CourseID,
    e.Score
FROM Enrollment e
JOIN Student s
    ON e.StudentID = s.StudentID
JOIN Department d
    ON s.DeptID = d.DeptID
WHERE d.DeptName = 'Information Technology'
  AND e.CourseID = 'C00001'
WITH CHECK OPTION;

DELIMITER $$

CREATE PROCEDURE UpdateScoreITDB(
    IN varStudentID VARCHAR(6),
    INOUT inoutNewScore DECIMAL(4,2)
)
BEGIN

    IF inoutNewScore > 10 THEN
        SET inoutNewScore = 10;
    END IF;

    UPDATE ViewITEnrollmentDB
    SET Score = inoutNewScore
    WHERE StudentID = varStudentID;

END $$

DELIMITER ;

SET @newScore = 11;

CALL UpdateScoreITDB('S00001', @newScore);

SELECT @newScore AS FinalScore;

SELECT * FROM ViewITEnrollmentDB;