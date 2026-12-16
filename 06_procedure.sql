-- =====================================================================
-- 04_procedure.sql      (Part e - ENROLL_STUDENT)
-- Run as: USER1 on FREEPDB1 (the procedure must be owned by USER1)
-- Uses: Courses(Course_ID, Capacity, Price), Students(Student_ID),
--       Enrollments(Enrollments_ID, Student_ID, Course_ID,
--                   Enrollment_Date, Amount, Status), Enrollments_SEQ
-- =====================================================================
SET SERVEROUTPUT ON

-- ---------------------------------------------------------------------
-- 1) Stored procedure
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE ENROLL_STUDENT (
    p_course_id  IN Courses.Course_ID%TYPE,
    p_student_id IN Students.Student_ID%TYPE
) AS
    v_capacity  Courses.Capacity%TYPE;
    v_price     Courses.Price%TYPE;
    v_active    NUMBER;
    v_already   NUMBER;
BEGIN
    -- Look up Capacity and Price. FOR UPDATE locks the course row so two
    -- sessions cannot take the last seat at the same time.
    BEGIN
        SELECT Capacity, Price
          INTO v_capacity, v_price
          FROM Courses
         WHERE Course_ID = p_course_id
           FOR UPDATE;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20003,
                'Course ' || p_course_id || ' does not exist.');
    END;

    -- Rule 1: capacity check (only ACTIVE enrollments count)
    SELECT COUNT(*)
      INTO v_active
      FROM Enrollments
     WHERE Course_ID = p_course_id
       AND Status    = 'ACTIVE';

    IF v_active >= v_capacity THEN
        RAISE_APPLICATION_ERROR(-20001,
            'Course ' || p_course_id || ' is full (' || v_active ||
            '/' || v_capacity || ' ACTIVE enrollments).');
    END IF;

    -- Rule 2: duplicate ACTIVE enrollment check
    SELECT COUNT(*)
      INTO v_already
      FROM Enrollments
     WHERE Course_ID  = p_course_id
       AND Student_ID = p_student_id
       AND Status     = 'ACTIVE';

    IF v_already > 0 THEN
        RAISE_APPLICATION_ERROR(-20002,
            'Student ' || p_student_id ||
            ' already has an ACTIVE enrollment in course ' || p_course_id || '.');
    END IF;

    -- Insert the row: Amount = course Price, Status = ACTIVE
    INSERT INTO Enrollments
        (Enrollments_ID, Student_ID, Course_ID, Enrollment_Date, Amount, Status)
    VALUES
        (Enrollments_SEQ.NEXTVAL, p_student_id, p_course_id, SYSDATE, v_price, 'ACTIVE');

    -- No COMMIT here: the caller decides commit / rollback.
END ENROLL_STUDENT;
/
SHOW ERRORS PROCEDURE ENROLL_STUDENT

-- Allow USER2 (data entry) to call it as USER1.ENROLL_STUDENT(...)
GRANT EXECUTE ON ENROLL_STUDENT TO USER2;

-- ---------------------------------------------------------------------
-- 2) Tests
-- ---------------------------------------------------------------------
PROMPT === Enrollments BEFORE the tests ===
SELECT Enrollments_ID, Student_ID, Course_ID, Enrollment_Date, Amount, Status
  FROM Enrollments ORDER BY Enrollments_ID;

-- Test 1: SUCCESS - Student 1 in Course 2 (Java, capacity 20, no ACTIVE for student 1)
BEGIN
    ENROLL_STUDENT(2, 1);
    DBMS_OUTPUT.PUT_LINE('Test 1 OK : student 1 enrolled in course 2');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Test 1 FAILED: ' || SQLCODE || ' ' || SQLERRM);
END;
/

PROMPT === New row: Amount must equal the course Price (2000) and Status ACTIVE ===
SELECT e.Enrollments_ID, e.Student_ID, e.Course_ID, e.Enrollment_Date,
       e.Amount, c.Price, e.Status
  FROM Enrollments e
  JOIN Courses c ON c.Course_ID = e.Course_ID
 WHERE e.Student_ID = 1 AND e.Course_ID = 2;

-- Test 2: FAIL -20001 - Student 2 in Course 1 (Python, capacity 1, already 1 ACTIVE)
BEGIN
    ENROLL_STUDENT(1, 2);
    DBMS_OUTPUT.PUT_LINE('Test 2: no error (unexpected)');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Test 2 expected error: ' || SQLCODE || ' ' || SQLERRM);
END;
/

-- Test 3: FAIL -20002 - Student 4 in Course 4 (open capacity, but student 4 is already ACTIVE)
BEGIN
    ENROLL_STUDENT(4, 4);
    DBMS_OUTPUT.PUT_LINE('Test 3: no error (unexpected)');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Test 3 expected error: ' || SQLCODE || ' ' || SQLERRM);
END;
/

PROMPT === Enrollments AFTER the tests (only Test 1 added a row) ===
SELECT Enrollments_ID, Student_ID, Course_ID, Enrollment_Date, Amount, Status
  FROM Enrollments ORDER BY Enrollments_ID;

-- Undo the test row so the seed data stays clean for the other members.
-- (Remove this line if you want the new row to stay in the table.)
ROLLBACK;
