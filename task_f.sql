-- Make sure to run this script after connecting as USER1.
-- Password: User1Pass
-- Service name: FREEPDB1


-- Enable output in SQL Developer
SET SERVEROUTPUT ON;

DECLARE
    V_STATUS_LABEL VARCHAR2(30);

BEGIN
    FOR REC IN (
        SELECT
            S.STUDENT_NAME,
            C.TITLE AS COURSE_TITLE,
            C.CATEGORY,
            E.ENROLLMENT_DATE,
            E.AMOUNT,
            E.STATUS
        FROM ENROLLMENTS E
        JOIN STUDENTS S
            ON E.STUDENT_ID = S.STUDENT_ID
        JOIN COURSES C
            ON E.COURSE_ID = C.COURSE_ID
        ORDER BY E.ENROLLMENTS_ID
    )
    LOOP

        -- Determine the enrollment status label
        IF REC.STATUS = 'ACTIVE' THEN
            V_STATUS_LABEL := 'In progress';

        ELSIF REC.STATUS = 'COMPLETED' THEN
            V_STATUS_LABEL := 'Completed';

        ELSIF REC.STATUS = 'CANCELLED' THEN
            V_STATUS_LABEL := 'Cancelled';

        END IF;

        -- Display enrollment information
        DBMS_OUTPUT.PUT_LINE('-----------------------------------');

        DBMS_OUTPUT.PUT_LINE(
            'Student Name: ' || REC.STUDENT_NAME
        );

        DBMS_OUTPUT.PUT_LINE(
            'Course Title: ' || REC.COURSE_TITLE
        );

        DBMS_OUTPUT.PUT_LINE(
            'Category: ' || REC.CATEGORY
        );

        DBMS_OUTPUT.PUT_LINE(
            'Enrollment Date: ' ||
            TO_CHAR(REC.ENROLLMENT_DATE, 'DD-MON-YYYY')
        );

        DBMS_OUTPUT.PUT_LINE(
            'Amount: ' || REC.AMOUNT
        );

        DBMS_OUTPUT.PUT_LINE(
            'Status: ' || REC.STATUS ||
            ' (' || V_STATUS_LABEL || ')'
        );

    END LOOP;

    DBMS_OUTPUT.PUT_LINE('-----------------------------------');
    DBMS_OUTPUT.PUT_LINE('Report completed successfully.');

END;
/
