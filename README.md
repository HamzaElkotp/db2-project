# db2-project

# Run notes
| File | Run Notes |
| :--- | :--- |
| 00_Create_Manager_user.sql | Make sure to run it after connecting as `SYS` |
| 01_Create_User1.sql | Make sure to run it after connecting as `MANAGER_USER`, Password is: `Manager123`, Service name = `FREEPDB1`|
| 02_Create_Tables_and_USER2.sql | Make sure to run it after connecting as `USER1`, Password is: `User1Pass`, Service name = `FREEPDB1` |
| 03_Insert_5_Examples.sql | Make sure to run it after connecting as `USER2`, Password is: `User2Pass`, Service name = `FREEPDB1` |
| 04_Verify_and_qouta.sql | Make sure to run it after connecting as `MANAGER_USER`, Password is: `Manager123`, Service name = `FREEPDB1` |
| 05_functions.sql | Make sure to run it after connecting as `USER1`, Password is: `User1Pass`, Service name = `FREEPDB1` |
| 05_functions.sql | Make sure to run it after connecting as `USER1`, Password is: `User1Pass`, Service name = `FREEPDB1` |
| 06_procedure.sql | Make sure to run it after connecting as `USER1`, Password is: `User1Pass`, Service name = `FREEPDB1` |
| 07_Formated_Report.sql | Make sure to run it after connecting as `USER1`, Password is: `User1Pass`, Service name = `FREEPDB1` |
| 08_Course Capacity.sql | Make sure to run it after connecting as `USER1`, Password is: `User1Pass`, Service name = `FREEPDB1` |
| 09_View_and_Summary.sql | Make sure to run it after connecting as `USER1`, Password is: `User1Pass`, Service name = `FREEPDB1` |
| 10_trigger.sql | Make sure to run it after connecting as `USER1`, Password is: `User1Pass`, Service name = `FREEPDB1` |
| 11_blocking_deadlock.sql | Mote the comment before running bro! some parts are on `USER1` others on `USER2` others on `MANAGER_USER` |
