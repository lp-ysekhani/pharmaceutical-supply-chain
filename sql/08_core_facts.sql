CREATE TABLE IF NOT EXISTS FACT_SHIPMENTS(
     shipment_key NUMBER IDENTITY (1, 1),
     shipment_id VARCHAR(20),
     batch_key NUMBER,
     source_location_key NUMBER,
     destination_location_key NUMBER,
     shipment_date_key NUMBER(8, 0),
     quantity_shipped NUMBER(12, 0),
     shipment_status VARCHAR(30)
);

INSERT INTO PHARMATRACE_DB.CORE.FACT_SHIPMENTS(
    shipment_id,
    batch_key,
    source_location_key,
    destination_location_key,
    shipment_date_key,
    quantity_shipped,
    shipment_status
)
SELECT
    s.shipment_id,
    b.batch_key,
    src.location_key,
    dest.location_key,
    d.date_key,
    s.quantity_shipped,
    s.shipment_status
FROM PHARMATRACE_DB.STAGING.STG_SHIPMENTS s
INNER JOIN PHARMATRACE_DB.CORE.DIM_BATCH b
    ON s.batch_id = b.batch_id
INNER JOIN PHARMATRACE_DB.CORE.DIM_LOCATION src
    ON s.source_location_id = src.location_id
INNER JOIN PHARMATRACE_DB.CORE.DIM_LOCATION dest
    ON s.destination_location_id = dest.location_id
INNER JOIN PHARMATRACE_DB.CORE.DIM_DATE d
    ON s.shipment_date = d.full_date;

SELECT * FROM PHARMATRACE_DB.CORE.FACT_SHIPMENTS;

CREATE TABLE IF NOT EXISTS FACT_INVENTORY(
    inventory_key NUMBER IDENTITY(1, 1),
    inventory_id VARCHAR(20),
    batch_key NUMBER,
    location_key NUMBER,
    snapshot_date_key NUMBER(8, 0),
    quantity_available NUMBER(12, 0),
    last_updated TIMESTAMP_NTZ
);

INSERT INTO PHARMATRACE_DB.CORE.FACT_INVENTORY(
    inventory_id,
    batch_key,
    location_key,
    snapshot_date_key,
    quantity_available,
    last_updated
)
SELECT
    i.inventory_id,
    b.batch_key,
    l.location_key,
    d.date_key,
    i.quantity_available,
    i.created_at
FROM PHARMATRACE_DB.STAGING.STG_INVENTORY i
INNER JOIN PHARMATRACE_DB.CORE.DIM_BATCH b
    ON i.batch_id = b.batch_id
INNER JOIN PHARMATRACE_DB.CORE.DIM_LOCATION l
    ON i.location_id = l.location_id
INNER JOIN PHARMATRACE_DB.CORE.DIM_DATE d
    ON CAST(i.created_at AS DATE) = d.full_date;

SELECT * FROM PHARMATRACE_DB.CORE.FACT_INVENTORY;

CREATE TABLE IF NOT EXISTS FACT_RECALLS(
    recall_key NUMBER IDENTITY(1, 1),
    recall_id VARCHAR(20),
    batch_key NUMBER,
    recall_date_key NUMBER(8, 0),
    recall_reason VARCHAR(500),
    recall_severity VARCHAR(20),
    recall_status VARCHAR(30),
    created_at TIMESTAMP_NTZ
)

INSERT INTO PHARMATRACE_DB.CORE.FACT_RECALLS(
    recall_id,
    batch_key,
    recall_date_key,
    recall_reason,
    recall_severity,
    recall_status,
    created_at
)
SELECT
    r.recall_id,
    b.batch_key,
    d.date_key,
    r.recall_reason,
    r.recall_severity,
    r.recall_status,
    r.created_at
FROM PHARMATRACE_DB.STAGING.STG_RECALLS r
INNER JOIN PHARMATRACE_DB.CORE.DIM_BATCH b
    ON r.batch_id = b.batch_id
INNER JOIN PHARMATRACE_DB.CORE.DIM_DATE d
    ON r.recall_date = d.full_date;

SELECT * FROM PHARMATRACE_DB.CORE.FACT_RECALLS;

