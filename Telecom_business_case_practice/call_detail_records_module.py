
from pyspark.sql.functions import col, when, trim, lower


def cdr_function(spark):
    # file creation on the local
    # nano cdr_data.csv
    # moving the file into hdfs
    # directory creation: hadoop fs -mkdir -p /data/telecom/
    # hadoop fs -put cdr_data.csv /data/telecom

    # reading data from the hdfs
    cdr_df = spark.read.csv("hdfs:///data/telecom/cdr_data.csv", header=True, inferSchema=True, nullValue= "NULL")

    cdr_df.printSchema()
    cdr_df.show()

    # data cleaning: Remove duplicates
    cdr_df_dup = cdr_df.dropDuplicates(["customer_id","call_start_time", "call_end_time"])
    print("Duplicate removed----")
    cdr_df_dup.show()


    # Handle Null values: Replace Nulls with Default Values
    cdr_df_fillna = (
        cdr_df_dup
        .withColumn("call_end_time", col("call_end_time").cast("string"))
        .fillna({
            "call_end_time": "unknown",
            "call_duration": 0,
            "call_status": "incomplete"
        })
        # Replaces any exact string match of "dropped" with "incomplete"
        .replace("dropped", "incomplete", subset=["call_status"])
    )
    
print("Removing Null values to appropriate values---")
    cdr_df_fillna.show()

# standarize data formats: Trim whitespaces and convert to lowercase
    cdr_df_final = cdr_df_fillna.withColumn("calltype", trim(lower(col("call_type"))))
    print("Converting call_type column to lower_case---")
    cdr_df_final.show()

 # Write Cleaned Data to Hive tables
    cdr_df_final.write.mode("overwrite").saveAsTable("telecom_db.cleaned_cdr_data")

 # check record counts between source and target.
    source_cdr_count = cdr_df_final.count()
    target_cdr_count = spark.sql("SELECT COUNT(*) FROM telecom_db.cleaned_cdr_data").collect()[0][0]

    if source_cdr_count == target_cdr_count:
        print("CDR data is complete and consistent.")
    else:
        print("Data inconsistency detected in CDR records.")
