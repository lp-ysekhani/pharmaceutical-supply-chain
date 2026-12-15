USE DATABASE PHARMATRACE_DB;
USE SCHEMA CORE;
USE WAREHOUSE COMPUTE_WH;

CREATE TABLE IF NOT EXISTS DIM_MEDICINE(
    medicine_key NUMBER IDENTITY(1, 1),
    medicine_id VARCHAR(20),
    medicine_name VARCHAR(100),
    category VARCHAR(50),
    unit_price NUMBER(10, 2),
    manufacturer_id VARCHAR(20),
    manufacturer_name VARCHAR(100),
    manufacturer_country VARCHAR(50),
    created_at TIMESTAMP_NTZ
);

INSERT INTO PHARMATRACE_DB.CORE.DIM_MEDICINE(
    medicine_id,
    medicine_name,
    category,
    unit_price,
    manufacturer_id,
    manufacturer_name,
    manufacturer_country,
    created_at
)
SELECT
    m.medicine_id,
    m.medicine_name,
    m.category,
    m.unit_price,
    m.manufacturer_id,
    mf.manufacturer_name,
    mf.country,
    m.created_at
FROM PHARMATRACE_DB.STAGING.STG_MEDICINES m
LEFT JOIN PHARMATRACE_DB.STAGING.STG_MANUFACTURERS mf
ON m.manufacturer_id = mf.manufacturer_id;

SELECT * FROM PHARMATRACE_DB.CORE.DIM_MEDICINE;

CREATE TABLE IF NOT EXISTS DIM_BATCH(
    batch_key NUMBER IDENTITY(1, 1),
    batch_id VARCHAR(20),
    medicine_key NUMBER,
    medicine_id VARCHAR(20),
    manufacturing_date DATE,
    expiry_date DATE,
    quantity_manufactured NUMBER(12, 0),
    created_at TIMESTAMP_NTZ
);

INSERT INTO PHARMATRACE_DB.CORE.DIM_BATCH(
    batch_id,
    medicine_key,
    medicine_id,
    manufacturing_date,
    expiry_date,
    quantity_manufactured,
    created_at
)
SELECT
    b.batch_id,
    m.medicine_key,
    b.medicine_id,
    b.manufacturing_date,
    b.expiry_date,
    b.quantity_manufactured,
    b.created_at
FROM PHARMATRACE_DB.STAGING.STG_BATCHES b
LEFT JOIN PHARMATRACE_DB.CORE.DIM_MEDICINE m
ON b.medicine_id = m.medicine_id;

SELECT * FROM PHARMATRACE_DB.CORE.DIM_BATCH;

CREATE TABLE IF NOT EXISTS DIM_LOCATION(
    location_key NUMBER IDENTITY(1, 1),
    location_id VARCHAR(20),
    location_name VARCHAR(100),
    location_type VARCHAR(30),
    city VARCHAR(50),
    state VARCHAR(50),
    country VARCHAR(50),
    created_at TIMESTAMP_NTZ
);

INSERT INTO PHARMATRACE_DB.CORE.DIM_LOCATION(
    location_id,
    location_name,
    location_type,
    city,
    state,
    country,
    created_at
)
SELECT 
    location_id,
    location_name,
    location_type,
    city,
    state,
    country,
    created_at
FROM PHARMATRACE_DB.STAGING.STG_LOCATIONS;

SELECT * FROM PHARMATRACE_DB.CORE.DIM_LOCATION;

CREATE TABLE IF NOT EXISTS DIM_DATE(
    date_key NUMBER(8, 0),
    full_date DATE,
    year NUMBER(4, 0),
    month NUMBER(2, 0),
    month_name VARCHAR(20),
    quarter NUMBER(1, 0),
    day_of_month NUMBER(2, 0),
    day_of_week NUMBER(1, 0)
);

INSERT INTO PHARMATRACE_DB.CORE.DIM_DATE(
    date_key,
    full_date,
    year,
    month,
    month_name,
    quarter,
    day_of_month,
    day_of_week
)
WITH data_series AS (
    SELECT DATEADD(
        DAY, ROW_NUMBER() OVER(ORDER BY SEQ4()) - 1,'2026-01-01'::DATE
    ) AS full_date
    FROM TABLE(GENERATOR(ROWCOUNT => 1096))
)
SELECT
    TO_NUMBER(TO_CHAR(full_date, 'YYYYMMDD')),
    full_date,
    YEAR(full_date),
    MONTH(full_date),
    MONTHNAME(full_date),
    QUARTER(full_date),
    DAY(full_date),
    DAYOFWEEKISO(full_date)
FROM data_series;

SELECT * FROM PHARMATRACE_DB.CORE.DIM_DATE;