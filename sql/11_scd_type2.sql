CREATE TABLE IF NOT EXISTS PHARMATRACE_DB.CORE.DIM_LOCATION_SCD2(
    location_key NUMBER IDENTITY(1, 1),
    location_id VARCHAR(20),
    location_name VARCHAR(100),
    location_type VARCHAR(30),
    city VARCHAR(50),
    state VARCHAR(50),
    country VARCHAR(50),
    effective_date DATE,
    end_date DATE,
    is_current BOOLEAN
);

INSERT INTO PHARMATRACE_DB.CORE.DIM_LOCATION_SCD2(
    location_id,
    location_name,
    location_type,
    city,
    state,
    country,
    effective_date,
    end_date,
    is_current
)
SELECT
    location_id,
    location_name,
    location_type,
    city,
    state,
    country,
    created_at :: DATE,
    '9999-12-31' :: DATE,
    TRUE
FROM PHARMATRACE_DB.CORE.DIM_LOCATION;

SELECT * FROM PHARMATRACE_DB.CORE.DIM_LOCATION_SCD2
ORDER BY location_id;

SELECT 
    location_id,
    COUNT(*) AS current_versions
FROM PHARMATRACE_DB.CORE.DIM_LOCATION_SCD2
WHERE is_current = TRUE
GROUP BY location_id
HAVING COUNT(*) > 1;

CREATE OR REPLACE TEMP TABLE LOCATION_CHANGES AS 
SELECT
    location_id,
    location_name,
    location_type,
    'Pune' AS city,
    state,
    country
FROM PHARMATRACE_DB.CORE.DIM_LOCATION_SCD2
WHERE location_id = 'L001' AND is_current = TRUE;

SELECT * FROM LOCATION_CHANGES;

MERGE INTO PHARMATRACE_DB.CORE.DIM_LOCATION_SCD2 target
USING LOCATION_CHANGES source
ON target.location_id = source.location_id AND target.is_current = TRUE
WHEN MATCHED 
AND (
    target.location_name IS DISTINCT FROM source.location_name
    OR target.location_type IS DISTINCT FROM source.location_type
    OR target.city IS DISTINCT FROM source.city
    OR target.state IS DISTINCT FROM source.state
    OR target.country IS DISTINCT FROM source.country
)
THEN UPDATE SET 
    target.end_date = '2026-12-15' :: DATE,
    target.is_current = FALSE;

INSERT INTO PHARMATRACE_DB.CORE.DIM_LOCATION_SCD2 (
    location_id,
    location_name,
    location_type,
    city,
    state,
    country,
    effective_date,
    end_date,
    is_current
)
SELECT
    source.location_id,
    source.location_name,
    source.location_type,
    source.city,
    source.state,
    source.country,
    '2026-12-15'::DATE,
    '9999-12-31'::DATE,
    TRUE
FROM LOCATION_CHANGES source
WHERE NOT EXISTS(
    SELECT 1
    FROM PHARMATRACE_DB.CORE.DIM_LOCATION_SCD2 target
    WHERE target.location_id = source.location_id
    AND target.is_current = TRUE
);

SELECT
    location_key,
    location_id,
    city,
    effective_date,
    end_date,
    is_current
FROM PHARMATRACE_DB.CORE.DIM_LOCATION_SCD2
WHERE location_id = 'L001'
ORDER BY effective_date;

SELECT * FROM PHARMATRACE_DB.CORE.DIM_LOCATION_SCD2;

