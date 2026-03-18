<!-- Student: Pranav Singhal | BA2511208 -->
## Storage Systems

The hospital's four goals require distinct storage systems because each has fundamentally different data characteristics.

**Goal 1 — Readmission prediction:** Historical treatment data is extracted via Apache Spark ETL into **PostgreSQL** (for clean, normalized patient records) and a **Data Lakehouse (Delta Lake)** (for full historical feature sets used to train the XGBoost/LightGBM prediction model). Risk scores are written back to PostgreSQL and surfaced in the Clinical Dashboard.

**Goal 2 — Plain-English doctor queries:** Patient history text is embedded into vectors and stored in a **Vector Database (Pinecone)**. A RAG pipeline retrieves semantically similar passages and feeds them to an LLM to answer queries like "Has this patient had a cardiac event?" — something no SQL system can handle.

**Goal 3 — Monthly management reports:** Structured, aggregated operational data is loaded into a **Data Warehouse (Amazon Redshift)** optimized for OLAP queries. BI tools like Tableau connect directly for bed occupancy and department cost reports.

**Goal 4 — Real-time ICU streaming:** Device data streams via **Apache Kafka** into a **Time-Series Database (InfluxDB)** for low-latency threshold monitoring and real-time nurse alerts.

---

## OLTP vs OLAP Boundary

The OLTP boundary ends at **PostgreSQL**. All patient-facing writes — admissions, prescriptions, discharge — happen here under ACID guarantees. Concurrent clinical operations require row-level locking and transactional consistency.

The OLAP boundary begins at the **Data Warehouse**. An ETL pipeline (nightly or hourly) extracts from PostgreSQL, transforms, and loads into Redshift. Analytical queries run exclusively on the warehouse, ensuring reporting workloads never compete with clinical write traffic. The Data Lakehouse serves both — batch ML training from ETL output and real-time streaming from Kafka — sitting at the OLTP/OLAP intersection.

---

## Trade-offs

**Trade-off: Operational Complexity vs. Specialization**

Running five storage systems significantly increases infrastructure cost, maintenance overhead, and the expertise required. Each system needs separate monitoring, backup, and on-call runbooks.

**Mitigation:** Adopt a **Lakehouse-first strategy** where Delta Lake becomes the master record for all historical data, and the warehouse is a curated, derived layer — reducing duplication. Use managed cloud services (AWS or GCP) that provide native integrations between Kafka, Glue, Redshift, and S3, lowering operational burden considerably. Over time, the InfluxDB streaming use case can be consolidated into the Lakehouse using Apache Flink stream processing, simplifying the overall stack without sacrificing real-time capability. Additionally, centralizing secrets and access control through a unified identity platform reduces the security surface area across all five storage systems.
