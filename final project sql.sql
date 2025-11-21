create database finalproject;
use finalproject;

CREATE TABLE Students (
  StudentID INT PRIMARY KEY,
  FirstName VARCHAR(50),
  LastName VARCHAR(50),
  Email VARCHAR(150),
  BirthDate DATE,
  EnrollmentDate DATE
);
INSERT INTO Students (StudentID, FirstName, LastName, Email, BirthDate, EnrollmentDate) VALUES
(1, 'John',  'Doe',    'john.doe@email.com',    '2000-01-15', '2022-08-01'),
(2, 'Jane',  'Smith',  'jane.smith@email.com',  '1999-05-25', '2021-08-01'),
(3, 'Raj',   'Patel',  'raj.patel@email.com',   '2001-06-10', '2023-01-15'),
(4, 'Priya', 'Shah',   'priya.shah@email.com',  '2000-11-20', '2023-03-05'),
(5, 'Amit',  'Verma',  'amit.verma@email.com',  '1998-09-14', '2020-07-20');

CREATE TABLE Departments (
  DepartmentID INT PRIMARY KEY,
  DepartmentName VARCHAR(100) NOT NULL
);
INSERT INTO Departments (DepartmentID, DepartmentName) VALUES
(1, 'Computer Science'),
(2, 'Mathematics'),
(3, 'Physics');

CREATE TABLE Courses (
  CourseID INT PRIMARY KEY,
  CourseName VARCHAR(150),
  DepartmentID INT,
  Credits INT,
  FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID)
);

INSERT INTO Courses (CourseID, CourseName, DepartmentID, Credits) VALUES
(101, 'Introduction to SQL',    1, 3),
(102, 'Data Structures',        2, 4),
(103, 'Database Systems',       1, 4),
(104, 'Calculus I',             2, 3),
(105, 'Linear Algebra',         2, 3);

CREATE TABLE Instructors (
  InstructorID INT PRIMARY KEY,
  FirstName VARCHAR(50),
  LastName VARCHAR(50),
  Email VARCHAR(150),
  DepartmentID INT,
  Salary DECIMAL(10,2),
  FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID)
);

INSERT INTO Instructors (InstructorID, FirstName, LastName, Email, DepartmentID, Salary) VALUES
(1, 'Alice', 'Johnson', 'alice.johnson@univ.com', 1, 85000.00),
(2, 'Bob',   'Lee',     'bob.lee@univ.com',       2, 75000.00),
(3, 'Sam',   'Wilson',  'sam.wilson@univ.com',    1, 92000.00),
(4, 'Maya',  'Rao',     'maya.rao@univ.com',      3, 70000.00);

CREATE TABLE Enrollments (
  EnrollmentID INT PRIMARY KEY,
  StudentID INT,
  CourseID INT,
  EnrollmentDate DATE,
  FOREIGN KEY (StudentID) REFERENCES Students(StudentID),
  FOREIGN KEY (CourseID) REFERENCES Courses(CourseID)
);
INSERT INTO Enrollments (EnrollmentID, StudentID, CourseID, EnrollmentDate) VALUES
(1, 1, 101, '2022-08-01'),   
(2, 2, 102, '2021-08-01'),   
(3, 3, 103, '2023-01-15'),   
(4, 4, 104, '2023-03-05'),   
(5, 5, 105, '2020-07-20');   

-- 1st query
UPDATE Students
SET Email = 'john.doe.new@email.com', LastName = 'Doe-Smith'
WHERE StudentID = 1;

DELETE FROM Students
WHERE StudentID = 5;


UPDATE Courses
SET Credits = 5
WHERE CourseID = 103;

DELETE FROM Courses
WHERE CourseID = 105;


UPDATE Instructors
SET LastName = 'Johns', Email = 'alice.johns@univ.com'
WHERE InstructorID = 1;

DELETE FROM Instructors
WHERE InstructorID = 4;

UPDATE Enrollments
SET CourseID = 103
WHERE EnrollmentID = 1; 

DELETE FROM Enrollments
WHERE EnrollmentID = 5;

UPDATE Departments
SET DepartmentName = 'Computer & Information Science'
WHERE DepartmentID = 1;

DELETE FROM Departments
WHERE DepartmentID = 3;

-- 2 query

SELECT *
FROM Students
WHERE EnrollmentDate > '2022-12-31';

-- 3

SELECT *
FROM Courses
WHERE DepartmentID = 2
LIMIT 5;

-- 4

SELECT c.CourseID, c.CourseName, COUNT(e.StudentID) AS StudentCount
FROM Courses c
LEFT JOIN Enrollments e ON c.CourseID = e.CourseID
GROUP BY c.CourseID, c.CourseName
HAVING COUNT(e.StudentID) > 5;

-- 5
SELECT s.StudentID, s.FirstName, s.LastName
FROM Students s
JOIN Enrollments e ON s.StudentID = e.StudentID
WHERE e.CourseID IN (101, 102)
GROUP BY s.StudentID, s.FirstName, s.LastName
HAVING COUNT(DISTINCT e.CourseID) = 2;

-- 6
SELECT DISTINCT s.StudentID, s.FirstName, s.LastName
FROM Students s
JOIN Enrollments e ON s.StudentID = e.StudentID
WHERE e.CourseID IN (101, 102);

-- 7
SELECT ROUND(AVG(Credits),2) AS AverageCredits
FROM Courses;

-- 8 
SELECT d.DepartmentID, d.DepartmentName, COUNT(DISTINCT e.StudentID) AS TotalStudents
FROM Departments d
JOIN Courses c ON d.DepartmentID = c.DepartmentID
LEFT JOIN Enrollments e ON c.CourseID = e.CourseID
GROUP BY d.DepartmentID, d.DepartmentName;

-- 9
SELECT s.StudentID, s.FirstName, s.LastName, c.CourseID, c.CourseName, e.EnrollmentDate
FROM Students s
INNER JOIN Enrollments e ON s.StudentID = e.StudentID
INNER JOIN Courses c ON e.CourseID = c.CourseID
ORDER BY s.StudentID;

-- 10
SELECT s.StudentID, s.FirstName, s.LastName, c.CourseName, e.EnrollmentDate
FROM Students s
LEFT JOIN Enrollments e ON s.StudentID = e.StudentID
LEFT JOIN Courses c ON e.CourseID = c.CourseID
ORDER BY s.StudentID;

-- 11
SELECT DISTINCT s.StudentID, s.FirstName, s.LastName
FROM Students s
WHERE s.StudentID IN (
    SELECT e.StudentID
    FROM Enrollments e
    WHERE e.CourseID IN (
        SELECT CourseID
        FROM Enrollments
        GROUP BY CourseID
        HAVING COUNT(*) > 1
    )
);

-- 12
SELECT StudentID, FirstName, LastName, EnrollmentDate, YEAR(EnrollmentDate) AS EnrollmentYear
FROM Students;

-- 13
SELECT InstructorID, CONCAT(FirstName, ' ', LastName) AS FullName, Email, DepartmentID
FROM Instructors;

-- 14 
SELECT
  EnrollmentID,
  StudentID,
  CourseID,
  EnrollmentDate,
  COUNT(*) OVER (
    PARTITION BY CourseID
    ORDER BY EnrollmentDate
    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
  ) AS RunningTotalPerCourse
FROM Enrollments
ORDER BY CourseID, EnrollmentDate;

-- 15
SELECT
  StudentID,
  FirstName,
  LastName,
  EnrollmentDate,
  CASE
    WHEN TIMESTAMPDIFF(YEAR, EnrollmentDate, CURDATE()) >= 4 THEN 'Senior'
    ELSE 'Junior'
  END AS Level
FROM Students;







