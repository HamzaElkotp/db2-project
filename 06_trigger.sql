-- Part K: Enrollment Audit Trigger
-- Run as USER1 on FREEPDB1.

SHOW USER;

CREATE OR REPLACE TRIGGER TRG_Enrollments_Audit
AFTER INSERT OR UPDATE ON Enrollments
FOR EACH ROW
BEGIN
    IF INSERTING THEN
        INSERT INTO Enrollments_LOG
            (Log_ID, Enrollment_ID, Action_Type, Old_Status, New_Status, Action_User)
        VALUES
            (Enrollments_LOG_SEQ.NEXTVAL, :NEW.Enrollments_ID, 'INSERT', NULL,
             :NEW.Status, SYS_CONTEXT('USERENV', 'SESSION_USER'));

    ELSIF UPDATING THEN
        INSERT INTO Enrollments_LOG
            (Log_ID, Enrollment_ID, Action_Type, Old_Status, New_Status, Action_User)
        VALUES
            (Enrollments_LOG_SEQ.NEXTVAL, :NEW.Enrollments_ID, 'UPDATE', :OLD.Status,
             :NEW.Status, SYS_CONTEXT('USERENV', 'SESSION_USER'));
    END IF;
END;
/

SHOW ERRORS TRIGGER TRG_Enrollments_Audit

-- Verify trigger
SELECT
    OBJECT_NAME,
    STATUS
FROM USER_OBJECTS
WHERE OBJECT_TYPE = 'TRIGGER'
AND OBJECT_NAME = 'TRG_ENROLLMENTS_AUDIT';

SELECT
    NAME,
    LINE,
    POSITION,
    TEXT
FROM USER_ERRORS
WHERE TYPE = 'TRIGGER'
AND NAME = 'TRG_ENROLLMENTS_AUDIT'
ORDER BY SEQUENCE;

-- Test trigger
SAVEPOINT trigger_test_start;

-- DO NOT COMMIT before the final rollback.

UPDATE Enrollments
SET Status = CASE
                 WHEN Status = 'ACTIVE' THEN 'COMPLETED'
                 ELSE 'ACTIVE'
             END
WHERE Enrollments_ID = (
    SELECT MIN(Enrollments_ID)
    FROM Enrollments
);

INSERT INTO Enrollments
    (Enrollments_ID, Student_ID, Course_ID, Enrollment_Date, Amount, Status)
SELECT
    Enrollments_SEQ.NEXTVAL,
    E.Student_ID,
    E.Course_ID,
    SYSDATE,
    E.Amount,
    'ACTIVE'
FROM Enrollments E
WHERE E.Enrollments_ID = (
    SELECT MIN(Enrollments_ID)
    FROM Enrollments
);

-- Check audit log
SELECT
    Log_ID,
    Enrollment_ID,
    Action_Type,
    Old_Status,
    New_Status,
    Action_Timestamp,
    Action_User
FROM Enrollments_LOG
ORDER BY Log_ID;

-- Roll back test
ROLLBACK TO trigger_test_start;
