from pyspark.sql import SparkSession

spark = SparkSession.builder.getOrCreate()

df = spark.createDataFrame(
    [(1, "Terraform Spark Job"), (2, "Fabric SJD Test")],
    ["id", "name"]
)

df.show()