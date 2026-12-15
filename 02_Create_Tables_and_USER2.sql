--1.Connect as USER1 on FREEPDB1--
CONNECT USER1@"//localhost:1521/FREEPDB1"
User1Pass
 show user
--2.Create Sequences--
-- 1. Courses Sequence
CREATE SEQUENCE Courses_SEQ
START WITH 6
INCREMENT BY 1
NOCACHE;

-- 2. Students Sequence
CREATE SEQUENCE Students_SEQ
START WITH 1
INCREMENT BY 1
NOCACHE;

-- 3. Enrollments Sequence
CREATE SEQUENCE Enrollments_SEQ
START WITH 1
INCREMENT BY 1
NOCACHE;

-- 4. Enrollments_LOG Sequence
CREATE SEQUENCE Enrollments_LOG_SEQ
START WITH 1
INCREMENT BY 1
NOCACHE;
--3.Create the Courses Table--
create table Courses (Course_ID NUMBER Primary Key , Title VARCHAR2(50) Not Null ,Category VARCHAR2(50) Not Null , Price NUMBER Not Null , CONSTRAINT chk_Price CHECK (Price > 0) , Capacity NUMBER(10,0) Not Null , CONSTRAINT chk_Capacity CHECK (Capacity > 0) );
--4.Create the Students Table--
create table Students (Student_ID NUMBER Primary Key ,Student_Name VARCHAR2(50) Not Null ,Email  VARCHAR2(50) Not Null unique , CONSTRAINT chk_Email CHECK (REGEXP_LIKE(Email, '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$')) , registration_date DATE );
--5.Create the Enrollments Table--
create table Enrollments (Enrollments_ID NUMBER Primary Key ,Course_ID NUMBER ,CONSTRAINT fk_Course FOREIGN KEY (Course_ID) REFERENCES Courses(Course_ID) , Enrollment_Date DATE  Not Null , Amount  NUMBER(10,0) Not Null , CONSTRAINT chk_Amount CHECK (Amount > 0) , Status VARCHAR2(10) Not Null , CONSTRAINT chk_Status CHECK (Status in ('ACTIVE' , 'COMPLETED' ,'CANCELLED') ) );
--6.Create the Enrollments_LOG Table--
create table Enrollments_LOG (Log_ID NUMBER PRIMARY KEY, Enrollment_ID NUMBER NOT NULL, Action_Type VARCHAR2(10) NOT NULL, CONSTRAINT chk_Action_Type CHECK (Action_Type IN ('INSERT', 'UPDATE')) , Old_Status VARCHAR2(10), New_Status VARCHAR2(10), Action_Timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP, Action_User VARCHAR2(50) );
--7.Insert at Least 5 Sample Courses--
INSERT INTO Courses (Course_ID, Title, Category, Price, Capacity)
VALUES (1, 'Python Programming', 'Programming', 1500, 1);

INSERT INTO Courses (Course_ID, Title, Category, Price, Capacity)
VALUES (2, 'Java Programming', 'Programming', 2000, 20);

INSERT INTO Courses (Course_ID, Title, Category, Price, Capacity)
VALUES (3, 'Database Fundamentals', 'Database', 1200, 15);

INSERT INTO Courses (Course_ID, Title, Category, Price, Capacity)
VALUES (4, 'Machine Learning', 'AI', 2500, 10);

INSERT INTO Courses (Course_ID, Title, Category, Price, Capacity)
VALUES (5, 'Deep Learning', 'AI', 3000, 12);

COMMIT;

--8.Insert at Least 5 Sample Students--
INSERT INTO Students (Student_ID, Student_Name, Email, Registration_Date)
VALUES (Students_SEQ.NEXTVAL, 'Hamza Mohamed', 'ham@gmail.com', SYSDATE);

INSERT INTO Students (Student_ID, Student_Name, Email, Registration_Date)
VALUES (Students_SEQ.NEXTVAL, 'Haidy Salem', 'haidy@gmail.com', SYSDATE);

INSERT INTO Students (Student_ID, Student_Name, Email, Registration_Date)
VALUES (Students_SEQ.NEXTVAL, 'Abdo', 'abdo@gmail.com', SYSDATE);

INSERT INTO Students (Student_ID, Student_Name, Email, Registration_Date)
VALUES (Students_SEQ.NEXTVAL, 'Sara Mohamed', 'sara@gmail.com', SYSDATE);

INSERT INTO Students (Student_ID, Student_Name, Email, Registration_Date)
VALUES (Students_SEQ.NEXTVAL, 'Youssef ', 'youssef@gmail.com', SYSDATE);

COMMIT;

--Coordinate Object Privileges for USER2--
CONNECT USER1/password@localhost:1521/FREEPDB1;

-- Permissions on Enrollments
GRANT SELECT, INSERT, UPDATE
ON Enrollments
TO USER2;

-- Permissions on Courses
GRANT SELECT, UPDATE
ON Courses
TO USER2;

SELECT *
FROM USER_TAB_PRIVS_MADE
WHERE GRANTEE = 'USER2';

SELECT * FROM USER1.Enrollments;

SELECT * FROM USER1.Courses;

