
from pyspark.sql import SparkSession

from customer_usage_module import customer_usage
from call_detail_records_module import cdr_function


def main():
    spark = SparkSession.builder.appName("TelecomDataProcessing").enableHiveSupport().getOrCreate()

    #cdr_function(spark)
    customer_usage(spark)

if __name__ == '__main__':
    main()
