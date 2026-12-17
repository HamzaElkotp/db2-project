SHOW USER;

-- 1. Create Sequences
CREATE SEQUENCE Courses_SEQ START WITH 6 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE Students_SEQ START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE Enrollments_SEQ START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE Enrollments_LOG_SEQ START WITH 1 INCREMENT BY 1 NOCACHE;

-- 2. Create Courses Table
CREATE TABLE Courses (
    Course_ID NUMBER PRIMARY KEY,
    Title     VARCHAR2(50) NOT NULL,
    Category  VARCHAR2(50) NOT NULL,
    Price     NUMBER NOT NULL,
    Capacity  NUMBER(10,0) NOT NULL,
    CONSTRAINT chk_Price CHECK (Price > 0),
    CONSTRAINT chk_Capacity CHECK (Capacity > 0)
);

-- 3. Create Students Table
CREATE TABLE Students (
    Student_ID        NUMBER PRIMARY KEY,
    Student_Name      VARCHAR2(50) NOT NULL,
    Email             VARCHAR2(50) NOT NULL UNIQUE,
    Registration_Date DATE,
    CONSTRAINT chk_Email CHECK (
        REGEXP_LIKE(Email, '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$')
    )
);

-- 4. Create Enrollments Table
CREATE TABLE Enrollments (
    Enrollments_ID  NUMBER PRIMARY KEY,
    Student_ID      NUMBER NOT NULL,
    Course_ID       NUMBER NOT NULL,
    Enrollment_Date DATE NOT NULL,
    Amount          NUMBER(10,0) NOT NULL,
    Status          VARCHAR2(10) NOT NULL,
    CONSTRAINT fk_Student FOREIGN KEY (Student_ID) REFERENCES Students(Student_ID),
    CONSTRAINT fk_Course  FOREIGN KEY (Course_ID)  REFERENCES Courses(Course_ID),
    CONSTRAINT chk_Amount CHECK (Amount > 0),
    CONSTRAINT chk_Status CHECK (Status IN ('ACTIVE', 'COMPLETED', 'CANCELLED'))
);

-- 5. Create Enrollments_LOG Table
CREATE TABLE Enrollments_LOG (
    Log_ID           NUMBER PRIMARY KEY,
    Enrollment_ID    NUMBER NOT NULL,
    Action_Type      VARCHAR2(10) NOT NULL,
    Old_Status       VARCHAR2(10),
    New_Status       VARCHAR2(10),
    Action_Timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    Action_User      VARCHAR2(50),
    CONSTRAINT chk_Action_Type CHECK (Action_Type IN ('INSERT', 'UPDATE'))
);

-- 6. Insert 5 Sample Courses
INSERT INTO Courses (Course_ID, Title, Category, Price, Capacity)
VALUES (Courses_SEQ.NEXTVAL, 'Python Programming', 'Programming', 1500, 1);

INSERT INTO Courses (Course_ID, Title, Category, Price, Capacity)
VALUES (Courses_SEQ.NEXTVAL, 'Java Programming', 'Programming', 2000, 20);

INSERT INTO Courses (Course_ID, Title, Category, Price, Capacity)
VALUES (Courses_SEQ.NEXTVAL, 'Database Fundamentals', 'Database', 1200, 15);

INSERT INTO Courses (Course_ID, Title, Category, Price, Capacity)
VALUES (Courses_SEQ.NEXTVAL, 'Machine Learning', 'AI', 2500, 10);

INSERT INTO Courses (Course_ID, Title, Category, Price, Capacity)
VALUES (Courses_SEQ.NEXTVAL, 'Deep Learning', 'AI', 3000, 12);

COMMIT;

-- 7. Insert 5 Sample Students
INSERT INTO Students (Student_ID, Student_Name, Email, Registration_Date)
VALUES (Students_SEQ.NEXTVAL, 'Hamza Mohamed', 'ham@gmail.com', SYSDATE);

INSERT INTO Students (Student_ID, Student_Name, Email, Registration_Date)
VALUES (Students_SEQ.NEXTVAL, 'Haidy Salem', 'haidy@gmail.com', SYSDATE);

INSERT INTO Students (Student_ID, Student_Name, Email, Registration_Date)
VALUES (Students_SEQ.NEXTVAL, 'Abdo', 'abdo@gmail.com', SYSDATE);

INSERT INTO Students (Student_ID, Student_Name, Email, Registration_Date)
VALUES (Students_SEQ.NEXTVAL, 'Sara Mohamed', 'sara@gmail.com', SYSDATE);

INSERT INTO Students (Student_ID, Student_Name, Email, Registration_Date)
VALUES (Students_SEQ.NEXTVAL, 'Youssef', 'youssef@gmail.com', SYSDATE);

COMMIT;

-- 8. Grant Object Privileges to USER2
GRANT SELECT, INSERT, UPDATE ON Enrollments TO USER2 WITH GRANT OPTION;
GRANT SELECT, UPDATE ON Courses TO USER2 WITH GRANT OPTION;
GRANT SELECT ON Students TO USER2;
GRANT SELECT ON Enrollments_SEQ TO USER2;

-- 9. Verification Queries
SELECT * FROM USER_TAB_PRIVS_MADE WHERE GRANTEE = 'USER2';
SELECT * FROM Courses;
SELECT * FROM Students;
SELECT * FROM Enrollments;
