# PharmaTrace CDC Workflow

## Overview

PharmaTrace uses Snowflake Streams and Tasks
to process medicine data changes incrementally.

## Workflow

1. New or updated medicine data arrives in RAW.MEDICINES.
2. MEDICINES_STREAM captures the changes.
3. MEDICINE_CDC_TASK checks for changes.
4. PROCESS_MEDICINE_CDC processes the records.
5. MERGE updates CORE.DIM_MEDICINE.

## Benefits

- Incremental data processing
- Reduced unnecessary data processing
- Automated pipeline execution
- Support for INSERT and UPDATE operations