
rom pyspark.sql.functions import when, col, lit


# file creation on the local
    # nano customer_usage_data.csv
# moving the file into hdfs
        # hadoop fs -put customer_usage_data /data/telecom/
