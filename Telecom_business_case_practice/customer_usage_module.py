
rom pyspark.sql.functions import when, col, lit


# file creation on the local
    # nano customer_usage_data.csv
# moving the file into hdfs
        # hadoop fs -put customer_usage_data /data/telecom/

def customer_usage(spark):
    usage_df = spark.read.csv("hdfs:///data/telecom/customer_usage_data.csv", header=True, inferSchema=True,
                              nullValue="NULL")

    usage_df.printSchema()
    usage_df.show()

    # Data cleaning: Removing duplicates
    usage_df_dup = usage_df.dropDuplicates(["customer_id","data_used_gb","voice_minutes_used"])
    print("Data with removed duplicates------")
    usage_df_dup.show()

    # Handle Null values: Replace Nulls with default values
    usage_df_null = usage_df_dup.fillna({"data_used_gb":0.0, "voice_minutes_used": 0})
    print("Removed null value to appropriate value----")
    usage_df_null.show()

    #standardize data formats: trim whitespaces and conver to appropriate data
    usage_df_cleaned = usage_df_null.withColumn("total_charges",
                                   when(col("total_charges").isNull(), lit(0.0)).otherwise(col("total_charges")))

    print("Removed total charges null and replacing with 0.0 if any")
    usage_df_cleaned.show()
 # write cleaned data to Hive tables
    usage_df_cleaned.write.mode("overwrite").saveAsTable("telecom_db.cleaned_usage_data")
# check the records counts between source and the target database table
    source_usage_count = usage_df_cleaned.count()
    target_usage_count = spark.sql("SELECT COUNT(*) FROM telecom_db.cleaned_usage_data").collect()[0][0]

    if source_usage_count == target_usage_count:
        print("Customer usage data is complete and consistent.")
    else:
        print("Data inconsistency detected in customer usage records.")


