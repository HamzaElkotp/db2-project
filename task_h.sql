-- Make sure to run this script after connecting as USER1.
-- Password: User1Pass
-- Service name: FREEPDB1

-- Enable output in SQL Developer
SET SERVEROUTPUT ON;



-- View 1: Enrollment Details

CREATE OR REPLACE VIEW V_Enrollments_DETAILS AS

SELECT
    E.ENROLLMENTS_ID,
    E.STUDENT_ID,
    S.STUDENT_NAME,
    E.COURSE_ID,
    C.TITLE AS COURSE_TITLE,
    C.CATEGORY,
    E.ENROLLMENT_DATE,
    E.AMOUNT,
    E.STATUS

FROM ENROLLMENTS E

JOIN STUDENTS S
    ON E.STUDENT_ID = S.STUDENT_ID

JOIN COURSES C
    ON E.COURSE_ID = C.COURSE_ID;



--Testing View 1
SELECT *
FROM V_Enrollments_DETAILS;






-- View 2: Enrollment Summary by Category

CREATE OR REPLACE VIEW V_Enrollments_SUMMARY AS

SELECT
    C.CATEGORY,

    COUNT(E.ENROLLMENTS_ID) AS NUMBER_OF_ENROLLMENTS,

    NVL(SUM(E.AMOUNT), 0) AS TOTAL_AMOUNT

FROM COURSES C

LEFT JOIN ENROLLMENTS E
    ON C.COURSE_ID = E.COURSE_ID

GROUP BY C.CATEGORY;


--Testing View Number 2
SELECT *
FROM V_Enrollments_SUMMARY
ORDER BY CATEGORY;
