## Architecture Recommendation

For a fast-growing food delivery startup collecting GPS logs, customer text reviews, payment transactions, and restaurant menu images, I recommend a **Data Lakehouse** architecture for three specific reasons.

**Reason 1 — Multi-modal data requires schema flexibility.** The startup's data is fundamentally heterogeneous: GPS logs are high-frequency time-series, reviews are unstructured text requiring NLP, payments are structured tabular records, and menu images are binary files needing computer vision pipelines. A traditional Data Warehouse cannot store unstructured text and images without heavy preprocessing. A pure Data Lake stores everything in raw form but lacks query governance. A Lakehouse (Delta Lake / Apache Iceberg) provides a single storage layer that handles all formats while supporting ACID transactions for payment data.

**Reason 2 — Both streaming and batch workloads coexist.** GPS location and order events arrive in real time and must be processed immediately for delivery ETA and surge pricing. Weekly analytics — restaurant performance, revenue by city — require batch queries over large historical datasets. A Data Warehouse handles batch well but struggles with streaming ingestion. A Lakehouse natively supports both: Apache Kafka for streaming ingestion and Spark SQL for batch analytics, without maintaining separate systems.

**Reason 3 — AI/ML models need raw data access.** Recommendation systems, review sentiment models, and image-based menu quality checks all require raw or minimally processed data — exactly what a Warehouse ETL process would discard. A Lakehouse enables data scientists to train on raw data while analysts query curated layers from the same platform, eliminating duplication.
