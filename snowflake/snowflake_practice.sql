- 1. Create an Employee  table in database bootcamp and in schema snow.
use database bootcamp;
create or replace schema bootcamp.snow;
create or replace table employee (employee_id int, name varchar, salary bigint, department_id int, joining_date date); 

-- loaded snowflake table using UI 
select * from employee limit 5;
