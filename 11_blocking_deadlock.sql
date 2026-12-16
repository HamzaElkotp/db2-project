-- Part I: Row-Level Blocking
-- Use three separate SQL Developer connections. Turn off autocommit.

-- SESSION 1 - USER1
-- Connect to FREEPDB1 as USER1. Verify Enrollment 1 exists.
SELECT Enrollments_ID, Student_ID, Course_ID, Amount, Status
FROM USER1.Enrollments
WHERE Enrollments_ID = 1;

UPDATE USER1.Enrollments
SET Amount = Amount + 1
WHERE Enrollments_ID = 1;

-- DO NOT COMMIT or ROLLBACK yet.

-- SESSION 2 - USER2
-- Connect to FREEPDB1 as USER2. Verify Enrollment 1 exists.
SELECT Enrollments_ID, Student_ID, Course_ID, Amount, Status
FROM USER1.Enrollments
WHERE Enrollments_ID = 1;

-- This waits on SESSION 1's row lock. Do not cancel it.
UPDATE USER1.Enrollments
SET Amount = Amount + 1
WHERE Enrollments_ID = 1;

-- SESSION 3 - MANAGER_USER or SYS
-- Connect to FREEPDB1 as MANAGER_USER or SYS while SESSION 2 waits.
-- MANAGER_USER has SELECT ANY DICTIONARY via MANAGER_ROLE.
-- Other users need SELECT on SYS.V_$SESSION or equivalent dictionary access.
SELECT SID, USERNAME, STATUS, EVENT, BLOCKING_SESSION, SQL_ID
FROM V$SESSION
WHERE USERNAME IN ('USER1', 'USER2')
ORDER BY BLOCKING_SESSION NULLS LAST, USERNAME, SID;

-- USER2 should show USER1's SID in BLOCKING_SESSION. Capture a screenshot.

-- SESSION 1 - USER1
ROLLBACK;

-- After SESSION 2 finishes, clean up its transaction.
-- SESSION 2 - USER2
ROLLBACK;


-- Part J: Deadlock Demonstration
-- Use two separate SQL Developer worksheets. Keep autocommit off.
-- DO NOT COMMIT before cleanup.

-- SESSION 1 - USER1
-- Connect to FREEPDB1 as USER1. Verify Enrollment 1 and Course 1 exist.
SELECT Enrollments_ID, Course_ID, Amount
FROM USER1.Enrollments
WHERE Enrollments_ID = 1;

SELECT Course_ID, Title, Price
FROM USER1.Courses
WHERE Course_ID = 1;

-- SESSION 2 - USER2
-- Connect to FREEPDB1 as USER2. Verify Enrollment 1 and Course 1 exist.
SELECT Enrollments_ID, Course_ID, Amount
FROM USER1.Enrollments
WHERE Enrollments_ID = 1;

SELECT Course_ID, Title, Price
FROM USER1.Courses
WHERE Course_ID = 1;

-- If both rows exist, run Steps A-D in order, switching worksheets.

-- Step A - SESSION 1 - USER1
UPDATE USER1.Enrollments
SET Amount = Amount + 1
WHERE Enrollments_ID = 1;

-- Step B - SESSION 2 - USER2
UPDATE USER1.Courses
SET Price = Price + 1
WHERE Course_ID = 1;

-- Step C - SESSION 1 - USER1
-- This waits on SESSION 2's Course 1 lock.
UPDATE USER1.Courses
SET Price = Price + 1
WHERE Course_ID = 1;

-- Step D - SESSION 2 - USER2
-- Run while SESSION 1 waits. Capture the ORA-00060 error.
UPDATE USER1.Enrollments
SET Amount = Amount + 1
WHERE Enrollments_ID = 1;

-- ORA-00060 rolls back the failed statement, not necessarily the transaction.
-- SESSION 2 may still hold its Course 1 lock.

-- SESSION 2 - USER2
ROLLBACK;

-- After SESSION 1's update finishes, roll back its transaction.
-- SESSION 1 - USER1
ROLLBACK;

-- Check for remaining transactions as MANAGER_USER or SYS.
SELECT S.SID, S.USERNAME, T.START_TIME
FROM V$SESSION S
JOIN V$TRANSACTION T
    ON T.SES_ADDR = S.SADDR
WHERE S.USERNAME IN ('USER1', 'USER2');

-- Check for remaining TX locks.
SELECT S.SID, S.USERNAME, L.TYPE, L.ID1, L.ID2, L.LMODE, L.REQUEST
FROM V$LOCK L
JOIN V$SESSION S
    ON S.SID = L.SID
WHERE S.USERNAME IN ('USER1', 'USER2')
AND L.TYPE = 'TX';
