-- Create USER1 (Schema Owner)
CREATE USER USER1 IDENTIFIED BY User1Pass
DEFAULT TABLESPACE USERS
QUOTA UNLIMITED ON USERS;

-- Grant privileges needed by USER1 to build tables, functions, procedures, views, triggers
GRANT CREATE SESSION,
      CREATE TABLE,
      CREATE VIEW,
      CREATE SEQUENCE,
      CREATE PROCEDURE,
      CREATE TRIGGER
TO USER1;

-- Create USER2 (Application / Transaction User)
CREATE USER USER2 IDENTIFIED BY User2Pass
DEFAULT TABLESPACE USERS
QUOTA 10M ON USERS;

-- Grant basic login privilege to USER2
GRANT CREATE SESSION TO USER2;
GRANT CREATE SYNONYM TO USER2;
