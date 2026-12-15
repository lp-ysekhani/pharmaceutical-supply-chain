USE DATABASE PHARMATRACE_DB;
USE SCHEMA CORE;
USE WAREHOUSE COMPUTE_WH;

CREATE OR REPLACE PROCEDURE PROCESS_MEDICINE_CDC()
RETURNS VARCHAR
LANGUAGE SQL
AS
$$
BEGIN
MERGE INTO PHARMATRACE_DB.CORE.DIM_MEDICINE target
USING(
    SELECT
        s.medicine_id,
        s.medicine_name,
        s.category,
        s.unit_price,
        s.manufacturer_id,
        m.manufacturer_name,
        m.country AS manufacturer_country,
        s.created_at
    FROM PHARMATRACE_DB.RAW.MEDICINES_STREAM s
    JOIN PHARMATRACE_DB.STAGING.STG_MANUFACTURERS m
        ON s.manufacturer_id = m.manufacturer_id
    WHERE s.METADATA$ACTION = 'INSERT'
    QUALIFY ROW_NUMBER() OVER(PARTITION BY s.medicine_id ORDER BY s.created_at DESC, s.METADATA$ROW_ID DESC) = 1
) source
ON target.medicine_id = source.medicine_id
WHEN MATCHED AND(
    target.medicine_name = source.medicine_name
    OR target.category = source.category
    OR target.unit_price = source.unit_price
    OR target.manufacturer_id = source.manufacturer_id
    OR target.manufacturer_name = source.manufacturer_name
    OR target.manufacturer_country = source.manufacturer_country
)
THEN UPDATE SET
    target.medicine_name = source.medicine_name,
    target.category = source.category,
    target.unit_price = source.unit_price,
    target.manufacturer_id = source.manufacturer_id,
    target.manufacturer_name = source.manufacturer_name,
    target.manufacturer_country = source.manufacturer_country
WHEN NOT MATCHED THEN 
INSERT (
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
RETURN 'Medicine CDC Processing Completed';
END;
$$;

CREATE OR REPLACE TASK MEDICINE_CDC_TASK
    WAREHOUSE = COMPUTE_WH
    SCHEDULE = '5 MINUTES'
    WHEN SYSTEM$STREAM_HAS_DATA(
        'PHARMATRACE_DB.RAW.MEDICINES_STREAM'
    )
AS 
    CALL PHARMATRACE_DB.CORE.PROCESS_MEDICINE_CDC();

ALTER TASK PHARMATRACE_DB.CORE.MEDICINE_CDC_TASK
RESUME;

UPDATE PHARMATRACE_DB.RAW.MEDICINES
SET unit_price = 75
WHERE medicine_id = 'MED101';

SELECT 
    medicine_id,
    unit_price,
    METADATA$ACTION,
    METADATA$ISUPDATE
FROM PHARMATRACE_DB.RAW.MEDICINES_STREAM;

SELECT
    medicine_id,
    unit_price
FROM PHARMATRACE_DB.CORE.DIM_MEDICINE
WHERE medicine_id = 'MED101';

ALTER TASK PHARMATRACE_DB.CORE.MEDICINE_CDC_TASK
SUSPEND;