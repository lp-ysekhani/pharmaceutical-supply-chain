CREATE TABLE IF NOT EXISTS MANUFACTURERS(
    manufacturer_id VARCHAR(20),
    manufacturer_name VARCHAR(100),
    country VARCHAR(50),
    contact_email VARCHAR(100),
    created_at timestamp_ntz
);

CREATE TABLE IF NOT EXISTS MEDICINES(
    medicine_id VARCHAR(20),
    medicine_name VARCHAR(100),
    manufacturer_id VARCHAR(20),
    category VARCHAR(50),
    unit_price NUMBER(10, 2),
    created_at TIMESTAMP_NTZ
);

CREATE TABLE IF NOT EXISTS BATCHES(
    batch_id VARCHAR(20),
    medicine_id VARCHAR(20),
    manufacturing_date DATE,
    expiry_date DATE,
    quantity_manufactured NUMBER(10, 2),
    created_at TIMESTAMP_NTZ
);

CREATE TABLE IF NOT EXISTS LOCATIONS(
    location_id VARCHAR(20),
    location_name VARCHAR(100),
    location_type VARCHAR(30),
    city VARCHAR(50),
    state VARCHAR(50),
    country VARCHAR(50),
    created_at TIMESTAMP_NTZ
);

CREATE TABLE IF NOT EXISTS SHIPMENTS (
    shipment_id VARCHAR(20),
    batch_id VARCHAR(20),
    source_location_id VARCHAR(20),
    destination_location_id VARCHAR(20),
    quantity_shipped NUMBER(10, 2),
    shipment_date DATE,
    shipment_status VARCHAR(30),
    created_at TIMESTAMP_NTZ
);

CREATE TABLE IF NOT EXISTS INVENTORY (
    inventory_id VARCHAR(20),
    batch_id VARCHAR(20),
    location_id VARCHAR(20),
    quantity_available NUMBER(10, 2),
    created_at TIMESTAMP_NTZ
);

CREATE TABLE IF NOT EXISTS RECALLS (
    recall_id VARCHAR(20),
    batch_id VARCHAR(20),
    recall_date DATE,
    recall_reason VARCHAR(500),
    recall_severity VARCHAR(20),
    recall_status VARCHAR(30),
    created_at TIMESTAMP_NTZ
);

