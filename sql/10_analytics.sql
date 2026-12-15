USE DATABASE PHARMATRACE_DB;
USE SCHEMA ANALYTICS;
USE WAREHOUSE COMPUTE_WH;

CREATE OR REPLACE TABLE RECALL_IMPACT_REPORT AS
WITH active_recalls AS (
SELECT
    recall_id,
    batch_key,
    recall_severity,
    recall_status
FROM PHARMATRACE_DB.CORE.FACT_RECALLS
WHERE recall_status = 'ACTIVE'
),
current_inventory AS (
SELECT 
    batch_key,
    location_key,
    quantity_available
FROM PHARMATRACE_DB.CORE.FACT_INVENTORY
QUALIFY ROW_NUMBER() OVER(PARTITION BY batch_key, location_key ORDER BY last_updated DESC, inventory_key DESC) = 1
)
SELECT
    r.recall_id,
    b.batch_id,
    m.medicine_name,
    m.manufacturer_name,
    r.recall_severity,
    r.recall_status,
    l.location_name,
    l.location_type,
    l.city,
    i.quantity_available
FROM active_recalls r
JOIN PHARMATRACE_DB.CORE.DIM_BATCH b
    ON r.batch_key = b.batch_key
JOIN PHARMATRACE_DB.CORE.DIM_MEDICINE m
    ON b.medicine_key = m.medicine_key
JOIN current_inventory i
    ON r.batch_key = i.batch_key
JOIN PHARMATRACE_DB.CORE.DIM_LOCATION l
    ON i.location_key = l.location_key
WHERE i.quantity_available > 0;

SELECT * FROM PHARMATRACE_DB.ANALYTICS.RECALL_IMPACT_REPORT
ORDER BY recall_id, quantity_available DESC;

SELECT
    recall_id,
    batch_id,
    medicine_name,
    recall_severity,
    COUNT(DISTINCT location_name) AS affected_locations,
    SUM(quantity_available) AS total_available_units
FROM PHARMATRACE_DB.ANALYTICS.RECALL_IMPACT_REPORT
GROUP BY recall_id, batch_id, medicine_name, recall_severity
ORDER BY total_available_units DESC;