-- ClickHouse Sorting Key Optimization
-- Purpose: Compare original and optimized MergeTree sorting keys.

CREATE DATABASE IF NOT EXISTS medallion;

-- 1. Original table: organization/customer-focused sorting key
CREATE TABLE IF NOT EXISTS medallion.bronze_customers_benchmark_original
(
    customer_id UInt32,
    customer_name String,
    city String,
    organization_id String,
    processing_date Date
)
ENGINE = MergeTree
ORDER BY (organization_id, customer_id);

-- 2. Optimized table: date-focused sorting key
CREATE TABLE IF NOT EXISTS medallion.bronze_customers_benchmark_optimized
(
    customer_id UInt32,
    customer_name String,
    city String,
    organization_id String,
    processing_date Date
)
ENGINE = MergeTree
ORDER BY (processing_date, organization_id, customer_id);

-- 3. Benchmark query: original table
SELECT count()
FROM medallion.bronze_customers_benchmark_original
WHERE processing_date = '2025-06-01';

-- 4. Benchmark query: optimized table
SELECT count()
FROM medallion.bronze_customers_benchmark_optimized
WHERE processing_date = '2025-06-01';

-- 