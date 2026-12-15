USE DATABASE PHARMATRACE_DB;
USE SCHEMA STAGING;
USE WAREHOUSE COMPUTE_WH;

CREATE TABLE IF NOT EXISTS STG_MANUFACTURERS (
    manufacturer_id VARCHAR(20),
    manufacturer_name VARCHAR(100),
    country VARCHAR(50),
    contact_email VARCHAR(100),
    created_at TIMESTAMP_NTZ
);

INSERT INTO PHARMATRACE_DB.STAGING.STG_MANUFACTURERS
SELECT
    TRIM(manufacturer_id),
    INITCAP(TRIM(manufacturer_name)),
    UPPER(TRIM(country)),
    LOWER(TRIM(contact_email)),
    created_at
FROM PHARMATRACE_DB.RAW.MANUFACTURERS;

SELECT * FROM PHARMATRACE_DB.STAGING.STG_MANUFACTURERS;

CREATE TABLE IF NOT EXISTS STG_MEDICINES (
    medicine_id VARCHAR(20),
    medicine_name VARCHAR(100),
    manufacturer_id VARCHAR(20),
    category VARCHAR(50),
    unit_price NUMBER(10, 2),
    created_at TIMESTAMP_NTZ
);

INSERT INTO PHARMATRACE_DB.STAGING.STG_MEDICINES(
    medicine_id,
    medicine_name,
    manufacturer_id,
    category,
    unit_price,
    created_at
)
SELECT
    UPPER(TRIM(medicine_id)),
    INITCAP(TRIM(medicine_name)),
    UPPER(TRIM(manufacturer_id)),
    INITCAP(TRIM(category)),
    CASE 
        WHEN unit_price > 0 THEN unit_price
        ELSE NULL
    END,
    created_at
FROM PHARMATRACE_DB.RAW.MEDICINES;

SELECT * FROM PHARMATRACE_DB.STAGING.STG_MEDICINES;

CREATE OR REPLACE TABLE STG_BATCHES AS 
SELECT  
    UPPER(TRIM(batch_id)) AS batch_id,
    UPPER(TRIM(medicine_id)) AS medicine_id,
    manufacturing_date,
    expiry_date,
    quantity_manufactured,
    created_at
FROM PHARMATRACE_DB.RAW.BATCHES
WHERE quantity_manufactured > 0 AND manufacturing_date IS NOT NULL AND expiry_date IS NOT NULL AND expiry_date > manufacturing_date;

SELECT * FROM PHARMATRACE_DB.STAGING.STG_BATCHES;

CREATE OR REPLACE TABLE STG_LOCATIONS AS 
SELECT  
    UPPER(TRIM(location_id)) AS location_id,
    TRIM(location_name) AS location_name,
    INITCAP(TRIM(location_type)) AS location_type,
    INITCAP(TRIM(city)) AS city,
    INITCAP(TRIM(state)) AS state,
    UPPER(TRIM(country)) AS country,
    created_at
FROM PHARMATRACE_DB.RAW.LOCATIONS
WHERE UPPER(TRIM(location_type)) IN ('WAREHOUSE', 'HOSPITAL', 'PHARMACY');

SELECT * FROM PHARMATRACE_DB.STAGING.STG_LOCATIONS;

CREATE OR REPLACE TABLE STG_SHIPMENTS AS
SELECT  
    UPPER(TRIM(shipment_id)) AS shipment_id,
    UPPER(TRIM(batch_id)) AS batch_id,
    UPPER(TRIM(source_location_id)) AS source_location_id,
    UPPER(TRIM(destination_location_id)) AS destination_location_id,
    quantity_shipped,
    shipment_date,
    INITCAP(TRIM(shipment_status)) AS shipment_status,
    created_at
FROM PHARMATRACE_DB.RAW.SHIPMENTS
WHERE quantity_shipped > 0
AND UPPER(TRIM(source_location_id)) <> UPPER(TRIM(destination_location_id))
AND UPPER(TRIM(shipment_status)) IN ('SHIPPED', 'DELIVERED', 'CANCELLED');

SELECT * FROM PHARMATRACE_DB.STAGING.STG_SHIPMENTS;

CREATE OR REPLACE TABLE STG_INVENTORY AS
SELECT
    UPPER(TRIM(inventory_id)) AS inventory_id,
    UPPER(TRIM(batch_id)) AS batch_id,
    UPPER(TRIM(location_id)) AS location_id,
    quantity_available,
    created_at
FROM PHARMATRACE_DB.RAW.INVENTORY
WHERE quantity_available >= 0;

SELECT * FROM PHARMATRACE_DB.STAGING.STG_INVENTORY;

CREATE OR REPLACE TABLE STG_RECALLS AS 
SELECT
    UPPER(TRIM(recall_id)) AS recall_id,
    UPPER(TRIM(batch_id)) AS batch_id,
    recall_date,
    TRIM(recall_reason) AS recall_reason,
    UPPER(TRIM(recall_severity)) AS recall_severity,
    UPPER(TRIM(recall_status)) AS recall_status,
    created_at
FROM PHARMATRACE_DB.RAW.RECALLS
WHERE UPPER(TRIM(recall_severity)) IN ('CRITICAL', 'HIGH', 'MEDIUM', 'LOW')
AND UPPER(TRIM(recall_status)) IN ('ACTIVE', 'COMPLETED', 'CANCELLED');

SELECT * FROM PHARMATRACE_DB.STAGING.STG_RECALLS;