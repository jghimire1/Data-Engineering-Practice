- 1. Create an Employee  table in database bootcamp and in schema snow.
use database bootcamp;
create or replace schema bootcamp.snow;
create or replace table employee (employee_id int, name varchar, salary bigint, department_id int, joining_date date); 

-- loaded snowflake table using UI 
select * from employee limit 5;

--CREATE STAGE 
create or replace stage bootcamp.snow.employee_stage
URL = 's3://janardan-bootcamp-123/snowflake_data/'
FILE_FORMAT = (TYPE = CSV);

LIST @bootcamp.snow.employee_stage;

-- COPYING DATA FROM SNOWFLAKE TABLE TO S3 DIRECTORY 
USE SCHEMA bootcamp.snow;

-- Unload the table data into your S3 stage
COPY INTO @bootcamp.snow.employee_stage/employee_data_
FROM employee
FILE_FORMAT = (
  TYPE = 'CSV'
  FIELD_DELIMITER = ','
  FIELD_OPTIONALLY_ENCLOSED_BY = '"'
  COMPRESSION = 'NONE'
)
HEADER = TRUE
OVERWRITE = TRUE;

-- 2. Create a listing table in database bootcamp and in schema snow.
-- sql command in redshift 
create database IF NOT EXISTS bootcamp; 
create SCHEMA IF NOT EXISTS bootcamp.snow;


-- creating employee_listing table 
CREATE TABLE IF NOT EXISTS snow.employee_listing (
    employee_id   INT NOT NULL,
    name          VARCHAR(50),
    salary        BIGINT,
    department_id INT,
    joining_date  DATE
);

-- copying data from the s3 bucket to redshift table
COPY bootcamp.snow.employee_listing
FROM 's3://janardan-bootcamp-123/snowflake_data/employee_data__0_0_0.csv'
IAM_ROLE 'arn:aws:iam::169523632313:role/redshift_admin'
FORMAT AS CSV
IGNOREHEADER 1
DATEFORMAT 'YYYY-MM-DD';

select * from snow.employee_listing;

-- unloading data from redshift table to s3 directory 
UNLOAD ('SELECT * FROM snow.employee_listing')
TO 's3://janardan-bootcamp-123/redshift/output/employee_listing/'
IAM_ROLE 'arn:aws:iam::169523632313:role/redshift_admin'
FORMAT AS PARQUET;

CREATE OR REPLACE STAGE bootcamp.snow.employee_listing_parquet_stage
  URL = 's3://janardan-bootcamp-123/redshift/output/employee_listing/'
  FILE_FORMAT = (TYPE = 'PARQUET');

-- Confirm Snowflake sees the Parquet chunks
LIST @bootcamp.snow.employee_listing_parquet_stage;

-- creating destination table to copy data from parquet stage. 
CREATE OR REPLACE TABLE bootcamp.snow.employee_listing (
    employee_id   INT,
    name          VARCHAR(50),
    salary        BIGINT,
    department_id INT,
    joining_date  DATE
);

-- copying data from parquet stage to employee_listing table 
COPY INTO bootcamp.snow.employee_listing 
FROM (
  SELECT 
    $1:employee_id::INT,
    $1:name::VARCHAR(50),
    $1:salary::BIGINT,
    $1:department_id::INT,
    $1:joining_date::DATE
  FROM @bootcamp.snow.employee_listing_parquet_stage
)
FILE_FORMAT = (TYPE = 'PARQUET')
PATTERN= '.*.parquet';

SELECT * 
FROM bootcamp.snow.employee_listing;
