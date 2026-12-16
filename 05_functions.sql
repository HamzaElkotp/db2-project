
-- =============================================
-- PROJECT 20: ONLINE COURSE PLATFORM SYSTEM
-- Part (d): Three Functions
-- Owner: USER1
-- Database: FREEPDB1
-- =============================================

SHOW USER;

-- =============================================
-- FUNCTION 1:
-- Average Enrollment Amount by Category
-- Excludes CANCELLED enrollments
-- Returns 0 if no matching records exist
-- =============================================

CREATE OR REPLACE FUNCTION FN_AVG_AMOUNT_BY_CATEGORY (
    P_CATEGORY IN VARCHAR2
)
RETURN NUMBER
IS
    V_AVG_AMOUNT NUMBER;
BEGIN

    SELECT NVL(AVG(E.AMOUNT), 0)
    INTO V_AVG_AMOUNT
    FROM ENROLLMENTS E
    JOIN COURSES C
        ON E.COURSE_ID = C.COURSE_ID
    WHERE UPPER(C.CATEGORY) = UPPER(P_CATEGORY)
      AND E.STATUS <> 'CANCELLED';

    RETURN V_AVG_AMOUNT;

END;
/

-- =============================================
-- FUNCTION 2:
-- Total Amount Paid by a Student
-- Excludes CANCELLED enrollments
-- Returns 0 if no matching records exist
-- =============================================

CREATE OR REPLACE FUNCTION FN_TOTAL_AMOUNT_BY_STUDENT (
    P_STUDENT_ID IN NUMBER
)
RETURN NUMBER
IS
    V_TOTAL_AMOUNT NUMBER;
BEGIN

    SELECT NVL(SUM(AMOUNT), 0)
    INTO V_TOTAL_AMOUNT
    FROM ENROLLMENTS
    WHERE STUDENT_ID = P_STUDENT_ID
      AND STATUS <> 'CANCELLED';

    RETURN V_TOTAL_AMOUNT;

END;
/

-- =============================================
-- FUNCTION 3:
-- Most Enrolled Course Title
-- Excludes CANCELLED enrollments
-- Ties are broken by the smallest COURSE_ID
-- Returns NULL if no matching records exist
-- =============================================

CREATE OR REPLACE FUNCTION FN_MOST_ENROLLED_COURSE
RETURN VARCHAR2
IS
    V_COURSE_TITLE COURSES.TITLE%TYPE;
BEGIN

    SELECT TITLE
    INTO V_COURSE_TITLE
    FROM (
        SELECT
            C.TITLE,
            C.COURSE_ID,
            COUNT(E.ENROLLMENTS_ID) AS ENROLLMENT_COUNT
        FROM COURSES C
        JOIN ENROLLMENTS E
            ON C.COURSE_ID = E.COURSE_ID
        WHERE E.STATUS <> 'CANCELLED'
        GROUP BY C.COURSE_ID, C.TITLE
        ORDER BY
            COUNT(E.ENROLLMENTS_ID) DESC,
            C.COURSE_ID ASC
    )
    WHERE ROWNUM = 1;

    RETURN V_COURSE_TITLE;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN NULL;

END;
/

-- =============================================
-- TESTING THE THREE FUNCTIONS
-- =============================================

-- Test 1: Average Amount for an existing category
SELECT FN_AVG_AMOUNT_BY_CATEGORY('Database')
       AS AVG_AMOUNT
FROM DUAL;

-- Test 1: Non-existing category (Expected: 0)
SELECT FN_AVG_AMOUNT_BY_CATEGORY('NonExisting')
       AS AVG_AMOUNT
FROM DUAL;


-- Test 2: Total Amount for a student
-- Replace 1 with a student having ACTIVE
-- or COMPLETED enrollments
SELECT FN_TOTAL_AMOUNT_BY_STUDENT(1)
       AS TOTAL_AMOUNT
FROM DUAL;

-- Test 2: Student 3 (Expected: 0 if all
-- their enrollments are CANCELLED)
SELECT FN_TOTAL_AMOUNT_BY_STUDENT(3)
       AS TOTAL_AMOUNT
FROM DUAL;


-- Test 3: Most enrolled course
SELECT FN_MOST_ENROLLED_COURSE()
       AS MOST_ENROLLED_COURSE
FROM DUAL;


-- =============================================
-- ADDITIONAL VERIFICATION QUERIES
-- =============================================

-- Check enrollment counts and ranking
SELECT
    C.COURSE_ID,
    C.TITLE,
    COUNT(E.ENROLLMENTS_ID) AS TOTAL_ENROLLMENTS
FROM COURSES C
JOIN ENROLLMENTS E
    ON C.COURSE_ID = E.COURSE_ID
WHERE E.STATUS <> 'CANCELLED'
GROUP BY C.COURSE_ID, C.TITLE
ORDER BY TOTAL_ENROLLMENTS DESC, C.COURSE_ID ASC;


-- Check compilation status
SELECT
    OBJECT_NAME,
    STATUS
FROM USER_OBJECTS
WHERE OBJECT_TYPE = 'FUNCTION'
AND OBJECT_NAME IN (
    'FN_AVG_AMOUNT_BY_CATEGORY',
    'FN_TOTAL_AMOUNT_BY_STUDENT',
    'FN_MOST_ENROLLED_COURSE'
)
ORDER BY OBJECT_NAME;


-- Check compilation errors
SELECT
    NAME,
    LINE,
    POSITION,
    TEXT
FROM USER_ERRORS
WHERE TYPE = 'FUNCTION'
AND NAME IN (
    'FN_AVG_AMOUNT_BY_CATEGORY',
    'FN_TOTAL_AMOUNT_BY_STUDENT',
    'FN_MOST_ENROLLED_COURSE'
)
ORDER BY NAME, SEQUENCE;


SELECT
    OBJECT_NAME,
    STATUS
FROM USER_OBJECTS
WHERE OBJECT_TYPE = 'FUNCTION'
ORDER BY OBJECT_NAME;
