## ETL Decisions

The raw file `retail_transactions.csv` contained three categories of data quality issues that required correction before loading into the star schema. Each decision is documented below.

### Decision 1 — Standardizing Inconsistent Date Formats

**Problem:** The `date` column contained three different formats within the same file:
- ISO format: `2023-02-05` (YYYY-MM-DD) — 112 rows
- Forward-slash format: `29/08/2023` (DD/MM/YYYY) — 105 rows
- Hyphen-separated day-first: `12-12-2023` (DD-MM-YYYY) — 83 rows

This inconsistency makes date-based comparisons unreliable. For example, `29/08/2023` would not sort correctly as a string alongside `2023-02-05`, and SQL date functions like `MONTH()` or `YEAR()` would fail or return incorrect results on non-ISO formats.

**Resolution:** All dates were converted to the ISO 8601 standard `YYYY-MM-DD` format before loading. For `DD/MM/YYYY` and `DD-MM-YYYY` entries, the day and month components were transposed and the separator normalized. The cleaned date was then used to derive the `date_id` (YYYYMMDD integer) and populate `dim_date` columns (day, month, quarter, year). This ensures that all temporal grouping in `dw_queries.sql` — monthly revenue, MoM trend — operates on consistent data.

---

### Decision 2 — Resolving NULL Store City Values

**Problem:** The `store_city` column was empty (NULL) in 19 rows across multiple stores — including `Chennai Anna`, `Delhi South`, `Pune FC Road`, and `Mumbai Central`. Rows with `TXN5033` and `TXN5044` are visible examples. Loading NULL cities into `dim_store` would break GROUP BY queries on city and corrupt geographic reporting.

**Resolution:** Since each store name deterministically identifies a city (e.g., "Chennai Anna" always belongs to Chennai, "Delhi South" always belongs to Delhi), the missing city values were imputed by inferring from the store name. This functional dependency (store_name → store_city) was validated by checking all non-null rows for each store — no store appeared in more than one city. The `dim_store` table was then populated with the unique (store_name, store_city) combination, and all 19 NULL rows were corrected accordingly. If a store name had been truly ambiguous, it would have been flagged for stakeholder clarification rather than imputed.

---

### Decision 3 — Normalizing Inconsistent Category Casing

**Problem:** The `category` column had five distinct values where logically only three should exist:
- `Electronics`, `electronics` → same category, different casing
- `Grocery`, `Groceries` → same category, inconsistent pluralization
- `Clothing` → correctly named

Running `GROUP BY category` on the raw data would produce five buckets instead of three, resulting in split totals. For example, the revenue for speakers and tablets would be split between `Electronics` (60 rows) and `electronics` (41 rows), both representing the same category.

**Resolution:** All category values were standardized to Title Case using the following mapping before `dim_product` was populated:
- `electronics` → `Electronics`
- `Groceries` → `Grocery`
- `Clothing` → `Clothing` (no change needed)

The standardized values are stored in `dim_product.category`, ensuring that all analytical queries group by the correct, canonical category names.
