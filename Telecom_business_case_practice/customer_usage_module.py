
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

