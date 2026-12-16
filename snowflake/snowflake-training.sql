CREATE DATABASE DEMO;
CREATE SCHEMA DEMO.DEMO_SCHEMA;

-- CREATE WAREHOUSE 
CREATE OR REPLACE WAREHOUSE MY_WH
WITH
    WAREHOUSE_SIZE = 'LARGE'
    AUTO_SUSPEND = 300
    AUTO_RESUME = TRUE
    INITIALLY_SUSPENDED = TRUE;

--CREATE STAGE 
create or replace stage DEMO.DEMO_SCHEMA.weather_stage
URL='s3://janardan-bootcamp-123/snowflake_data/'
FILE_FORMAT = (TYPE=JSON);   -- defaul format is CSV

LIST @DEMO.DEMO_SCHEMA.weather_stage;  --LIST @BOOTCAMP.TEST.S3_STAGE;

--VARIANT TYPE 
create or replace table demo.demo_schema.weathertable(data variant); 

copy into demo.demo_schema.weathertable 
from @demo.demo_schema.weather_stage/weather.json;

-- Querying the weather table 
select * from DEMO.DEMO_SCHEMA.WEATHERTABLE limit 20;

select data:city:findname from demo.demo_schema.weathertable limit 1;

select data:city:findname, data:city:coord:lat, data:city:coord:lon, 
from demo.demo_schema.weathertable limit 1;

select data:city:findname, data:city:coord:lat, 
data:city:coord:lon,data:main:pressure,
data:main:humidity,
data:main:temp,
data:weather[0]:main
from DEMO.DEMO_SCHEMA.WEATHERTABLE limit 1

-- Query data directly from stage and customize table 
-- copy into from stage 
-- creating end table WEATHER 
CREATE OR REPLACE TABLE DEMO.DEMO_SCHEMA.WEATHER (
CITYNAME STRING,
LAT FLOAT,
LON FLOAT,
CLOUDS INTEGER,
HUMIDITY INTEGER,
PRESSURE FLOAT,
TEMP FLOAT,
TIME TIMESTAMP,
WEATHER STRING
);

-- copying data from weather stage 
COPY INTO DEMO.DEMO_SCHEMA.WEATHER
FROM
(
select
t.$1:city:findname,
t.$1:city:coord:lat,
t.$1:city:coord:lon,
t.$1:clouds:all,
t.$1:main:humidity,
t.$1:main:pressure,
t.$1:main:temp,
t.$1:time,
t.$1:weather[0]:main
FROM @DEMO.DEMO_SCHEMA.weather_stage/weather.json t);

select * from DEMO.DEMO_SCHEMA.WEATHER limit 1;
