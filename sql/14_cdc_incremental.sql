SELECT 
    medicine_id,
    medicine_name,
    unit_price
    METADATA$ACTION,
    METADATA$ISUPDATE
FROM PHARMATRACE_DB.RAW.MEDICINES_STREAM
WHERE METADATA$ACTION = 'INSERT';

CREATE OR REPLACE TEMP TABLE MEDICINE_CDC_CHANGES AS
SELECT
    medicine_id,
    medicine_name,
    manufacturer_id,
    category,
    unit_price,
    created_at
FROM PHARMATRACE_DB.RAW.MEDICINES_STREAM
WHERE METADATA$ACTION = 'INSERT';

SELECT * FROM MEDICINE_CDC_CHANGES;

MERGE INTO PHARMATRACE_DB.CORE.DIM_MEDICINE target
USING(
    SELECT
        c.medicine_id,
        c.medicine_name,
        c.category,
        c.unit_price,
        c.manufacturer_id,
        m.manufacturer_name,
        m.country AS manufacturer_country,
        c.created_at
    FROM MEDICINE_CDC_CHANGES c
    JOIN PHARMATRACE_DB.STAGING.STG_MANUFACTURERS m
        ON c.manufacturer_id = m.manufacturer_id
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

SELECT 
    medicine_id,
    medicine_name,
    unit_price
FROM PHARMATRACE_DB.CORE.DIM_MEDICINE
WHERE medicine_id = 'MED101';