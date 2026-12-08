# ClickHouse Sorting Key Optimization Benchmark

## 1. Objective
Evaluate how changing the MergeTree sorting key affects query performance and data skipping in ClickHouse.

## 2. Dataset
- Original benchmark table: `medallion.bronze_customers_benchmark_original`
- Optimized benchmark table: `medallion.bronze_customers_benchmark_optimized`
- Records per table: 1,000,000
- Query filter: `processing_date = '2025-06-01'`
- Rows returned: 2,740

## 3. Sorting Key Comparison

**Original**
```sql
ORDER BY (organization_id, customer_id)
```

**Optimized**
```sql
ORDER BY (processing_date, organization_id, customer_id)
```

## 4. Index Analysis

| Metric | Original | Optimized |
|---|---:|---:|
| Total granules | 123 | 123 |
| Granules read | 123 | 1 |
| Primary key uses processing_date | No | Yes |
| Search algorithm | — | Binary search |

The optimized sorting key allows ClickHouse to use the primary index for date filtering and skip irrelevant granules.

## 5. Query Performance Results

| Run | Original (seconds) | Optimized (seconds) |
|---|---:|---:|
| 1 | 0.164 | 0.016 |
| 2 | 0.057 | 0.083 |
| 3 | 0.117 | 0.020 |
| Average | 0.1127 | 0.0397 |

- Average original execution time: 0.1127 seconds
- Average optimized execution time: 0.0397 seconds
- Approximate average