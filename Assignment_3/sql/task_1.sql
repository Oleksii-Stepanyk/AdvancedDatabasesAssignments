CREATE TABLE bronze_orders 
TBLPROPERTIES ('delta.columnMapping.mode' = 'name')
AS
SELECT
    *,
    current_timestamp() AS ingestion_timestamp,
    _metadata.file_path AS source_file_name
FROM read_files(
    '/Volumes/workspace/default/sample_data/day_1.csv',
    format => 'csv',
    header => 'true',
    inferSchema => 'true'
)
LIMIT 0;
