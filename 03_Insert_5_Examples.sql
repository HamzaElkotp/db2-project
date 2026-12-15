-- Switch to USER2 and Insert 5 Valid Enrollments --
CONNECT USER2@"//localhost:1521/FREEPDB1"
-- Enrollment 1: ACTIVE
INSERT INTO Enrollments
(Enrollments_ID, Student_ID, Course_ID, Enrollment_Date, Amount, Status)
VALUES
(Enrollments_SEQ.NEXTVAL, 1, 1, DATE '2026-12-15', 1500, 'ACTIVE');


-- Enrollment 2: COMPLETED
INSERT INTO Enrollments
(Enrollments_ID, Student_ID, Course_ID, Enrollment_Date, Amount, Status)
VALUES
(Enrollments_SEQ.NEXTVAL, 2, 2, DATE '2026-12-15', 2000, 'COMPLETED');


-- Enrollment 3: CANCELLED
INSERT INTO Enrollments
(Enrollments_ID, Student_ID, Course_ID, Enrollment_Date, Amount, Status)
VALUES
(Enrollments_SEQ.NEXTVAL, 3, 3, DATE '2026-12-15', 1800, 'CANCELLED');


-- Enrollment 4: ACTIVE
INSERT INTO Enrollments
(Enrollments_ID, Student_ID, Course_ID, Enrollment_Date, Amount, Status)
VALUES
(Enrollments_SEQ.NEXTVAL, 4, 4, DATE '2026-12-15', 2500, 'ACTIVE');


-- Enrollment 5: COMPLETED
INSERT INTO Enrollments
(Enrollments_ID, Student_ID, Course_ID, Enrollment_Date, Amount, Status)
VALUES
(Enrollments_SEQ.NEXTVAL, 5, 5, DATE '2026-12-15', 3000, 'COMPLETED');

COMMIT;

SELECT *
FROM Enrollments
ORDER BY Enrollments_ID;

