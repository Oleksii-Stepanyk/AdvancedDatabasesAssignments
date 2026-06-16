from pyspark.sql.functions import current_timestamp, col

raw_path = "/Volumes/workspace/default/sample_data/"
checkpoint_path = "/Volumes/workspace/default/sample_data/checkpoints/bronze_orders/"

raw_stream = (spark.readStream
    .format("cloudFiles")
    .option("cloudFiles.format", "csv")
    .option("pathGlobFilter", "*.csv")
    .option("cloudFiles.inferColumnTypes", "true")
    .option("cloudFiles.schemaLocation", f"{checkpoint_path}_schema")
    .option("header", "true")
    .load(raw_path)
)

enriched_stream = (raw_stream
    .withColumn("ingestion_timestamp", current_timestamp())
    .withColumn("source_file_name", col("_metadata.file_path"))
)

(enriched_stream.writeStream
    .format("delta")
    .option("checkpointLocation", checkpoint_path)
    .option("mergeSchema", "true")
    .trigger(availableNow=True)
    .toTable("superstore_lakehouse.bronze_orders")
)