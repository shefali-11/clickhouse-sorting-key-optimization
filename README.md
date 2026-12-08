# ClickHouse Sorting Key Optimization

This project looks at how the sorting key of a ClickHouse MergeTree table affects query performance.

I used two tables with the same customer data and changed the sorting key to compare how ClickHouse handles date-based queries.

## What I worked on

- Generated benchmark data with 1 million records.
- Created two MergeTree tables with different sorting keys.
- Loaded the same data into both tables.
- Used `EXPLAIN indexes = 1` to understand how many granules ClickHouse reads.
- Ran the same date-filter query against both tables and recorded the execution times.

## Sorting keys

Original table:

```sql
ORDER BY (organization_id, customer_id)
```

Optimized table:

```sql
ORDER BY (processing_date, organization_id, customer_id)
```

The main change was moving `processing_date` to the first position because the benchmark query filters by date.

## Benchmark result

Query used:

```sql
SELECT count()
FROM medallion.bronze_customers_benchmark_original
WHERE processing_date = '2025-06-01';
```

The same query was also run against the optimized table.

| Measurement | Original | Optimized |
|---|---:|---:|
| Records in table | 1,000,000 | 1,000,000 |
| Rows returned | 2,740 | 2,740 |
| Granules read | 123 | 1 |
| Average query time | 0.1127 sec | 0.0397 sec |

Across three runs, the optimized table had an average execution time of approximately 0.0397 seconds, compared with 0.1127 seconds for the original table.

That is about 2.84 times faster in this test. Individual timings varied between runs, so the result should be treated as a benchmark observation rather than a guaranteed production improvement.

## What I learned

The order of columns in a MergeTree sorting key matters.

Putting `processing_date` first helped ClickHouse use the primary index for the date filter and skip granules that did not match.

However, this key is designed around date-based queries. Queries filtering mainly by organization and customer may benefit more from the original sorting key.

The sorting key should therefore be selected based on the queries the application runs most often.

## Project files

- `scripts/` – Python scripts for generating data and running pipeline steps.
- `sql/` – SQL used for the sorting key comparison and benchmark queries.
- `reports/` – Benchmark results and observations.
- `clickhouse-medallion-warehouse/` – ClickHouse and related project configuration.

## Tools used

- ClickHouse
- MergeTree
- SQL
- Docker
- Python
