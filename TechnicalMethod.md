## Technical Methodology

The dataset was loaded into a `sales_transactions` staging table, cleaned in PostgreSQL, then normalized into **five related tables**: `customers`, `products`, `stores`, `orders`, and `sales`. The `sales` table stores transaction measures and foreign keys to the other four tables.

**Cleaning highlights:** `TRIM` and `INITCAP` standardized text; `Non Binary` and `Non-Binary` were unified as `Non Binary`; missing age/gender rows were excluded; missing product/payment labels were set to `Unknown`; unknown integer delivery durations were coded `-1`; duplicate transaction IDs were removed; and redundant `order_year` was dropped. The cleaned dataset has **17,625 rows and 29 columns**.

**SQL methods:** CTEs, `CASE`, `JOIN`, `GROUP BY`, conditional aggregation/pivots, `UNION`, `STDDEV`, `PERCENTILE_CONT`, `DATE_TRUNC`, and cumulative `SUM() OVER`.

**Reproducibility:** Create `sales_transactions_db`, import the selected CSV into the staging table using the project's SQL DDL, run cleaning and normalization scripts in order, and then execute the analysis queries.

### Example: Daily and Cumulative Revenue
```sql
SELECT
    o.order_date,
    SUM(s.sales_amount) AS daily_sales,
    SUM(SUM(s.sales_amount)) OVER (
        ORDER BY o.order_date
    ) AS cumulative_to_day
FROM sales s
JOIN orders o ON s.order_id = o.order_id
GROUP BY o.order_date
ORDER BY o.order_date;
```
