set -e

echo "Starting setup..."
echo ""

# Download JARs
mkdir -p spark-jars

[ ! -f "spark-jars/iceberg-spark-runtime-3.5_2.12-1.4.3.jar" ] && \
  curl -sL -o spark-jars/iceberg-spark-runtime-3.5_2.12-1.4.3.jar \
  https://repo1.maven.org/maven2/org/apache/iceberg/iceberg-spark-runtime-3.5_2.12/1.4.3/iceberg-spark-runtime-3.5_2.12-1.4.3.jar

echo "download spark-jars/iceberg done"
