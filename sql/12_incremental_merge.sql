USE DATABASE PHARMATRACE_DB;
USE SCHEMA CORE;
USE WAREHOUSE COMPUTE_WH;

CREATE OR REPLACE TEMP TABLE MEDICINE_UPDATES(
    medicine_id VARCHAR(20),
    medicine_name VARCHAR(100),
    category VARCHAR(50),
    unit_price NUMBER(10, 2),
    manufacturer_id VARCHAR(20),
    created_at TIMESTAMP_NTZ
);

INSERT INTO PHARMATRACE_DB.CORE.MEDICINE_UPDATES
VALUES
(
    'MED101',
    'Paracetamol',
    'Analgesic',
    60,
    'M001',
    '2026-12-15 10:00:00'
),
(
    'MED107',
    'Azithromycin',
    'Antibiotic',
    150,
    'M002',
    '2026-12-15 10:00:00'
);

SELECT * FROM PHARMATRACE_DB.CORE.MEDICINE_UPDATES;

MERGE INTO PHARMATRACE_DB.CORE.DIM_MEDICINE target
USING (
    SELECT
        u.medicine_id,
        u.medicine_name,
        u.category,
        u.unit_price,
        u.manufacturer_id,
        m.manufacturer_name,
        m.country AS manufacturer_country,
        u.created_at
    FROM MEDICINE_UPDATES u
    JOIN PHARMATRACE_DB.STAGING.STG_MANUFACTURERS m
        ON u.manufacturer_id = m.manufacturer_id
) source
ON target.medicine_id = source.medicine_id
WHEN MATCHED AND (
    target.medicine_name IS DISTINCT FROM source.medicine_name
    OR target.category IS DISTINCT FROM source.category
    OR target.unit_price IS DISTINCT FROM source.unit_price
    OR target.manufacturer_id IS DISTINCT FROM source.manufacturer_id
    OR target.manufacturer_name IS DISTINCT FROM source.manufacturer_name
    OR target.manufacturer_country IS DISTINCT FROM source.manufacturer_country
)
THEN UPDATE SET
    target.medicine_name = source.medicine_name,
    target.category = source.category,
    target.unit_price = source.unit_price,
    target.manufacturer_id = source.manufacturer_id,
    target.manufacturer_name = source.manufacturer_name,
    target.manufacturer_country = source.manufacturer_country
WHEN NOT MATCHED THEN 
    INSERT(
        medicine_id,
        medicine_name,
        category,
        unit_price,
        manufacturer_id,
        manufacturer_name,
        manufacturer_country,
        created_at
    )
    VALUES(
        source.medicine_id,
        source.medicine_name,
        source.category,
        source.unit_price,
        source.manufacturer_id,
        source.manufacturer_name,
        source.manufacturer_country,
        source.created_at
    );

SELECT
    medicine_key,
    medicine_id,
    medicine_name,
    unit_price,
    manufacturer_name
FROM PHARMATRACE_DB.CORE.DIM_MEDICINE
WHERE medicine_id IN ('MED101', 'MED107')
ORDER BY medicine_id;