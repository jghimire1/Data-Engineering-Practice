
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
