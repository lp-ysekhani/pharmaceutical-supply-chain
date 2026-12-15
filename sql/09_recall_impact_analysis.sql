SELECT
    r.recall_id,
    b.batch_id,
    r.recall_severity,
    r.recall_status
FROM PHARMATRACE_DB.CORE.FACT_RECALLS r
JOIN PHARMATRACE_DB.CORE.DIM_BATCH b
    ON r.batch_key = b.batch_key
WHERE r.recall_status = 'ACTIVE';

WITH active_recalls AS (
    SELECT
        r.recall_id,
        r.batch_key,
        r.recall_severity
    FROM PHARMATRACE_DB.CORE.FACT_RECALLS r
    WHERE r.recall_status = 'ACTIVE'
)
SELECT 
    ar.recall_id,
    b.batch_key,
    m.medicine_name,
    l.location_name,
    l.location_type,
    l.city,
    i.quantity_available,
    ar.recall_severity
FROM active_recalls ar 
JOIN PHARMATRACE_DB.CORE.DIM_BATCH b
    ON ar.batch_key = b.batch_key
JOIN PHARMATRACE_DB.CORE.DIM_MEDICINE m
    ON b.medicine_key = m.medicine_key
JOIN PHARMATRACE_DB.CORE.FACT_INVENTORY i
    ON ar.batch_key = i.batch_key
JOIN PHARMATRACE_DB.CORE.DIM_LOCATION l
    ON i.location_key = l.location_key
WHERE i.quantity_available > 0
ORDER BY ar.recall_id, i.quantity_available DESC;

SELECT
    r.recall_id,
    b.batch_id,
    r.recall_severity,
    COUNT(DISTINCT i.location_key) AS affected_locations,
    SUM(i.quantity_available) AS total_available_units
FROM PHARMATRACE_DB.CORE.FACT_RECALLS r
JOIN PHARMATRACE_DB.CORE.DIM_BATCH b
    ON r.batch_key = b.batch_key
JOIN PHARMATRACE_DB.CORE.FACT_INVENTORY i
    ON r.batch_key = i.batch_key
WHERE r.recall_status = 'ACTIVE' AND i.quantity_available > 0
GROUP BY r.recall_id, b.batch_id, r.recall_severity
ORDER BY total_available_units DESC;

SELECT
    r.recall_id,
    b.batch_id,
    m.medicine_name,
    l.location_name,
    l.location_type,
    s.shipment_id,
    s.quantity_shipped,
    s.shipment_status
FROM PHARMATRACE_DB.CORE.FACT_RECALLS r
JOIN PHARMATRACE_DB.CORE.DIM_BATCH b
    ON r.batch_key = b.batch_key
JOIN PHARMATRACE_DB.CORE.DIM_MEDICINE m
    ON b.medicine_key = m.medicine_key
JOIN PHARMATRACE_DB.CORE.FACT_SHIPMENTS s
    ON r.batch_key = s.batch_key
JOIN PHARMATRACE_DB.CORE.DIM_LOCATION l
    ON s.destination_location_key = l.location_key
WHERE r.recall_status = 'ACTIVE' AND s.shipment_status = 'Delivered'
ORDER BY r.recall_id, s.shipment_id;

SELECT
    r.recall_id,
    b.batch_id,
    l.location_name,
    l.location_type,
    COUNT(DISTINCT s.shipment_id) AS total_shipments,
    SUM(s.quantity_shipped) AS total_delivered_units
FROM PHARMATRACE_DB.CORE.FACT_RECALLS r
JOIN PHARMATRACE_DB.CORE.DIM_BATCH b
    ON r.batch_key = b.batch_key
JOIN PHARMATRACE_DB.CORE.FACT_SHIPMENTS s
    ON r.batch_key = s.batch_key
JOIN PHARMATRACE_DB.CORE.DIM_LOCATION l
    ON s.destination_location_key = l.location_key
WHERE r.recall_status = 'ACTIVE' AND s.shipment_status = 'Delivered'
GROUP BY r.recall_id, b.batch_id, l.location_name, l.location_type
ORDER BY total_delivered_units DESC;

