# Power BI on top of the marts

Connect Power BI to `donaumarkt.duckdb` (DuckDB ODBC driver) or export the marts to CSV/Parquet:
```sql
COPY marts.mart_monthly_kpis TO 'mart_monthly_kpis.parquet';
```
Only the **marts** layer is used in Power BI – all business logic stays in dbt, so every report uses the same definitions.

| Page | Source | Visuals |
|---|---|---|
| Management | `mart_monthly_kpis` | revenue, AOV, gross margin %, new customers, refund rate, MER, blended CAC – trend per month |
| Marketing | `fct_marketing_daily` | spend, ROAS and CAC per channel; CTR / CPC |
| Customers | `dim_customers`, `mart_cohort_retention` | segments, LTV, cohort heatmap (cohort month × months since first order) |
| Products | `dim_products` | revenue and margin by category / SKU |

```DAX
ROAS = DIVIDE ( SUM ( fct_marketing_daily[revenue_eur] ), SUM ( fct_marketing_daily[spend_eur] ) )
CAC  = DIVIDE ( SUM ( fct_marketing_daily[spend_eur] ), SUM ( fct_marketing_daily[new_customers] ) )
```
