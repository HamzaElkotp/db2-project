-- Enable output in SQL Developer
SET SERVEROUTPUT ON;

-- Course Capacity and Available Seats Report
SELECT
    C.COURSE_ID,
    C.TITLE AS COURSE_TITLE,
    C.CATEGORY,
    C.CAPACITY,

    COUNT(
        CASE
            WHEN E.STATUS = 'ACTIVE'
            THEN E.ENROLLMENTS_ID
        END
    ) AS ACTIVE_ENROLLMENTS,

    C.CAPACITY -
    COUNT(
        CASE
            WHEN E.STATUS = 'ACTIVE'
            THEN E.ENROLLMENTS_ID
        END
    ) AS AVAILABLE_SEATS

FROM COURSES C

LEFT JOIN ENROLLMENTS E
    ON C.COURSE_ID = E.COURSE_ID

GROUP BY
    C.COURSE_ID,
    C.TITLE,
    C.CATEGORY,
    C.CAPACITY

ORDER BY C.COURSE_ID;
