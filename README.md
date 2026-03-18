# Assignment 01 — Business Analytics: Data Systems & Databases

**Student Name:** Pranav Singhal
**Student ID:** BA2511208
**Course:** Business Analytics
**Repository:** `assignment-01-BA2511208`

---

## Repository Structure

```
assignment-01-BA2511208/
│
├── README.md                          ← This file (do not modify)
│
├── datasets/                          ← Provided datasets (do not modify)
│   ├── orders_flat.csv
│   ├── retail_transactions.csv
│   ├── customers.csv
│   ├── orders.json
│   └── products.parquet
│
├── part1-rdbms/
│   ├── schema_design.sql              ← 3NF CREATE TABLE + INSERT statements
│   ├── queries.sql                    ← 5 SQL queries (Q1–Q5)
│   └── normalization.md               ← Anomaly analysis + normalization justification
│
├── part2-nosql/
│   ├── mongo_queries.js               ← 5 MongoDB operations (OP1–OP5)
│   ├── sample_documents.json          ← 3 sample product documents
│   └── rdbms_vs_nosql.md              ← Database recommendation essay
│
├── part3-datawarehouse/
│   ├── star_schema.sql                ← Star schema DDL + cleaned INSERT statements
│   ├── dw_queries.sql                 ← 3 analytical queries (Q1–Q3)
│   └── etl_notes.md                   ← 3 ETL transformation decisions
│
├── part4-vector-db/
│   ├── embeddings_demo.ipynb          ← Sentence embeddings + similarity heatmap (outputs saved)
│   └── vector_db_reflection.md        ← Vector DB use case essay
│
├── part5-datalake/
│   ├── duckdb_queries.sql             ← 4 cross-format DuckDB queries (Q1–Q4)
│   └── architecture_choice.md         ← Data Lakehouse recommendation essay
│
└── part6-capstone/
    ├── architecture_diagram.png       ← Hospital AI system architecture diagram
    └── design_justification.md        ← Storage, OLTP/OLAP boundary, trade-offs
```

---

## Part Summary

| Part | Topic | Marks |
|------|-------|-------|
| Part 1 | RDBMS — 3NF schema from `orders_flat.csv`, 5 SQL queries, anomaly analysis | 25 |
| Part 2 | NoSQL — MongoDB product catalog with 3 doc types, 5 operations | 15 |
| Part 3 | Data Warehouse — Star schema from `retail_transactions.csv`, 3 OLAP queries | 20 |
| Part 4 | Vector DB — Sentence embeddings, cosine similarity heatmap, top-2 query | 15 |
| Part 5 | Data Lake — DuckDB cross-format queries across CSV/JSON/Parquet | 10 |
| Part 6 | Capstone — Hospital AI architecture diagram + 400-word justification | 15 |
| **Total** | | **100** |

---

## How to Run

### Part 1 (RDBMS)
Execute `schema_design.sql` first to create tables and insert data, then run `queries.sql` against any MySQL/PostgreSQL instance.

### Part 2 (NoSQL)
Run `mongo_queries.js` in a MongoDB shell: `mongosh ecommerce_db < mongo_queries.js`

### Part 3 (Data Warehouse)
Execute `star_schema.sql` first, then `dw_queries.sql` in any SQL engine supporting window functions (MySQL 8+, PostgreSQL, etc.)

### Part 4 (Vector DB)
Open `embeddings_demo.ipynb` in Google Colab. Run all cells after `!pip install sentence-transformers seaborn`. Outputs are pre-saved.

### Part 5 (Data Lake)
Run `duckdb_queries.sql` from the repo root using DuckDB CLI: `duckdb < part5-datalake/duckdb_queries.sql`
