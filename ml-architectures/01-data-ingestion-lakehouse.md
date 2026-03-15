# 01. Data Lakehouse Ingestion & Governance

## Summary

A comprehensive **Data Lakehouse architecture** on Google Cloud that unifies the flexibility of a data lake (GCS) with the performance and management of a data warehouse (BigQuery). This architecture uses **Dataflow** for unified batch and streaming ingestion, **Dataplex** for intelligent data fabric governance, and **BigQuery** for serving data to ML models.

---

## Intent / Problem

**Problem**: ML teams often face:
*   **Data Silos**: Data scattered across buckets and databases with no central catalog.
*   **Training-Serving Skew**: Different pipelines for batch training and real-time inference data.
*   **Lack of Governance**: Unknown data quality, missing lineage, and security gaps.
*   **Operational Overhead**: Managing separate infrastructure for streaming and batch.
*   **Slow Access**: Data scientists spend 80% of time finding and cleaning data.

**Intent**: Build a unified ingestion layer that:
*   **Unifies Storage**: Stores raw data in GCS and curated data in BigQuery.
*   **Unifies Processing**: Uses Dataflow for both batch and streaming pipelines.
*   **Enforces Governance**: Automatically discovers metadata and enforces quality rules via Dataplex.
*   **Accelerates ML**: Provides high-throughput access to data via BigQuery Storage API.

---

## When to Use

✅ **Use this architecture when:**
*   You have a mix of structured (SQL) and unstructured (Images, Logs) data.
*   You require both real-time (streaming) and historical (batch) data availability.
*   Strict data governance, lineage, and security (PII masking) are required.
*   You need to democratize data access across Data Science and Analyst teams.
*   You are building a foundation for a Feature Store.

❌ **Do NOT use this architecture when:**
*   **Small Scale**: You only have a few CSV files (use BigQuery Data Transfer Service or simple GCS load).
*   **No Streaming**: You only have nightly batch loads (consider BigQuery Load jobs or simple Cloud Functions).
*   **Ultra-low Latency Writes**: You need <10ms transactional writes (use Cloud Spanner or Bigtable).
*   **Legacy Hadoop**: You are lifting and shifting HDFS/Spark without refactoring (use Dataproc).

---

## Google Cloud Architecture Framework Mapping

### Operational Excellence ✅
*   **Managed Services**: Serverless Dataflow and BigQuery reduce ops overhead.
*   **Orchestration**: Cloud Composer (Airflow) manages dependencies and retries.
*   **Automation**: Terraform provisions buckets, datasets, and Dataplex lakes.

### Security ✅
*   **Perimeter Security**: VPC Service Controls (VPC-SC) prevent data exfiltration.
*   **Encryption**: Customer Managed Encryption Keys (CMEK) for GCS and BigQuery.
*   **Access Control**: Dataplex centrally manages IAM policies across storage and warehouse.
*   **PII Protection**: Dataflow pipelines mask sensitive data before writing to storage.

### Reliability ✅
*   **Durability**: GCS and BigQuery offer 99.999999999% (11 9s) durability.
*   **Availability**: Multi-region deployment ensures survival of zonal failures.
*   **Fault Tolerance**: Dataflow automatically handles worker failures and retries.

### Cost Optimization ✅
*   **Lifecycle Policies**: Automatically move cold raw data to GCS Archive class.
*   **Autoscaling**: Dataflow Prime and BigQuery Slots scale compute down to zero.
*   **Storage Optimization**: BigQuery columnar storage and compression reduce footprint.

### Performance Efficiency ✅
*   **Throughput**: Dataflow Streaming Engine separates compute from state storage.
*   **Read Performance**: BigQuery Storage API streams data directly to TensorFlow/PyTorch (avoiding export to CSV).

---

## Vertex AI Best Practices Mapping

✅ **Data Lineage**: Track data from source to model.
✅ **Data Quality**: Validate data at ingestion time (TFDV or Dataplex rules).
✅ **Unified SDK**: Use Vertex AI SDK to access BigQuery data directly.
✅ **Feature Engineering**: Push down transformations to BigQuery SQL where possible.

---

## GCP Services Used

| Service | Purpose | Configuration |
| :--- | :--- | :--- |
| **Cloud Storage (GCS)** | Raw Data Landing Zone | Standard class for hot, Archive for cold. Hierarchical namespace. |
| **Pub/Sub** | Streaming Ingestion Buffer | Ordered delivery (optional), Dead Letter Queues. |
| **Dataflow** | Unified Processing (ETL) | Dataflow Prime, Private IPs, Streaming Engine enabled. |
| **BigQuery** | Curated Data Warehouse | Partitioned & Clustered tables. Storage API enabled. |
| **Dataplex** | Governance Fabric | Lakes, Zones, Assets. Auto-discovery enabled. |
| **Cloud Composer** | Workflow Orchestration | Cloud Composer 2 (GKE Autopilot). |
| **Secret Manager** | Credential Storage | Stores API keys/DB passwords for ingestion. |

---

## Architecture Diagram (ASCII)

```
┌────────────────────────────────────────────────────────────────────────────────────────────────────────┐
│                                         INGESTION & PROCESSING                                         │
│                                                                                                        │
│  ┌──────────────┐      ┌──────────────┐      ┌──────────────────────────────┐      ┌────────────────┐  │
│  │ External     │      │  Landing     │      │   Dataflow (Unified ETL)     │      │  Curated       │  │
│  │ Sources      │      │  Zone        │      │                              │      │  Storage       │  │
│  │              │      │              │      │  ┌────────────────────────┐  │      │                │  │
│  │  ┌───────┐   │Batch │  ┌───────┐   │Read  │  │ 1. Validation (TFDV)   │  │Write │  ┌──────────┐  │  │
│  │  │ Files ├───┼─────►│  │  GCS  ├───┼─────►│  ├────────────────────────┤  ├─────►│  │ BigQuery │  │  │
│  │  └───────┘   │      │  └───────┘   │      │  │ 2. PII Masking (DLP)   │  │      │  └──────────┘  │  │
│  │              │      │              │      │  ├────────────────────────┤  │      │       ▲        │  │
│  │  ┌───────┐   │Stream│  ┌───────┐   │Read  │  │ 3. Transformation      │  │      │       │        │  │
│  │  │ Events├───┼─────►│  │Pub/Sub├───┼─────►│  └────────────────────────┘  │      │       │        │  │
│  │  └───────┘   │      │  └───────┘   │      │              │               │      │       │        │  │
│  └──────────────┘      └──────────────┘      └──────────────┼───────────────┘      │       │        │  │
│                                                             │ Error                │       │        │  │
│                                                             ▼                      │       │        │  │
│                                                      ┌──────────────┐              │       │        │  │
│                                                      │  Dead Letter │              │       │        │  │
│                                                      │  Queue (GCS) │              │       │        │  │
│                                                      └──────────────┘              │       │        │  │
└────────────────────────────────────────────────────────────────────────────────────┼───────┼────────┘
                                                                                     │       │
┌────────────────────────────────────────────────────────────────────────────────────┼───────┼────────┐
│                                      GOVERNANCE & CONSUMPTION                      │       │        │
│                                                                                    │       │        │
│  ┌──────────────────────────────┐                 ┌─────────────────────────────┐  │       │        │
│  │         Dataplex             │                 │        Vertex AI            │  │       │        │
│  │                              │                 │                             │  │       │        │
│  │  ┌────────────────────────┐  │  Discovery      │  ┌───────────────────────┐  │  │       │        │
│  │  │ 1. Metadata Harvesting │◄─┼─────────────────┤  │ Feature Engineering   │  │  │       │        │
│  │  ├────────────────────────┤  │                 │  │ (Notebooks/Pipelines) │◄─┘      │        │
│  │  │ 2. Data Quality Checks │◄─┼─────────────────┤  └───────────────────────┘         │        │
│  │  ├────────────────────────┤  │                 │              │                     │        │
│  │  │ 3. Access Policies     │──┼─────────────────┼──────────────┘                     │        │
│  │  └────────────────────────┘  │ Apply           │                                    │        │
│  └──────────────────────────────┘                 │  ┌───────────────────────┐         │        │
│                                                   │  │ Vertex Feature Store  │◄────────┘        │
│                                                   │  └───────────────────────┘                  │
└─────────────────────────────────────────────────────────────────────────────────────────────────┘
```

---

## Detailed Flow Explanation

### Phase 1: Ingestion (Landing Zone)
1.  **Batch Ingestion**: Third-party systems upload raw files (CSV, Avro, Parquet) to a "Raw" GCS bucket.
2.  **Streaming Ingestion**: Applications publish real-time events (JSON, Protobuf) to Pub/Sub topics.
3.  **Triggering**:
    *   **Batch**: Cloud Composer triggers a Dataflow job when files arrive or on a schedule.
    *   **Stream**: Dataflow streaming job runs continuously, pulling from Pub/Sub.

### Phase 2: Processing (Dataflow)
1.  **Read & Decode**: Dataflow reads raw bytes and decodes them into internal objects (Rows).
2.  **Validation**:
    *   Checks schema compliance.
    *   Validates value ranges (e.g., `age > 0`).
    *   **Bad Data**: Malformed records are sent to a "Dead Letter" GCS bucket for manual inspection.
3.  **Transformation**:
    *   **PII Masking**: Calls Cloud DLP or uses hashing to mask sensitive fields (email, SSN).
    *   **Enrichment**: Joins with static side-inputs (e.g., lookup tables) from GCS/BigQuery.
    *   **Standardization**: Converts timestamps to UTC, normalizes strings.
4.  **Write**:
    *   Writes clean, structured data to BigQuery tables (partitioned by time).
    *   Optionally writes to GCS "Curated" zone for non-SQL access.

### Phase 3: Governance (Dataplex)
1.  **Discovery**: Dataplex periodically scans GCS buckets and BigQuery datasets.
2.  **Cataloging**: It automatically registers new tables/files in the Data Catalog and infers schema.
3.  **Quality Checks**: Dataplex runs scheduled Data Quality Tasks (e.g., "Check `email` column is not null"). Alerts are sent if quality drops.
4.  **Access Control**: Security admins define policies (e.g., "Analysts can read `Curated` zone") in Dataplex, which propagates IAM roles to underlying resources.

### Phase 4: Consumption (Vertex AI)
1.  **Exploration**: Data Scientists query BigQuery directly from Vertex AI Notebooks.
2.  **Training**: Vertex AI Training jobs use the **BigQuery Storage Read API** to fetch millions of rows in parallel for high-performance training.
3.  **Feature Store**: Cleaned data is synced to Vertex AI Feature Store for low-latency online serving.

---

## Security Design

### Pipeline Security
*   **Service Accounts**: Dataflow workers run as a custom Service Account with minimal privileges (`roles/storage.objectViewer`, `roles/bigquery.dataEditor`).
*   **Private IPs**: Dataflow workers have no public IP addresses; they access Google APIs via Private Google Access.
*   **Secrets**: Database credentials or API keys are fetched from Secret Manager at runtime, never hardcoded.

### Infrastructure Security
*   **VPC Service Controls**: A Service Perimeter surrounds GCS, BigQuery, Dataflow, and Dataplex to prevent data exfiltration.
*   **CMEK**: All data at rest (GCS buckets, BQ tables) is encrypted with keys managed in Cloud KMS.
*   **Audit Logging**: Data Access Logs are enabled for BigQuery and GCS to track who accessed what data.

---

## Data Governance & Lineage

### End-to-End Traceability
*   **Dataplex Lineage**: Automatically tracks movement. You can visualize: `PubSub Topic -> Dataflow Job -> BigQuery Table -> Vertex Model`.
*   **Metadata**: Custom tags (e.g., `sensitivity:high`, `owner:marketing`) are applied to assets in Data Catalog.

### Quality Gates
*   **Ingestion Gate**: Dataflow fails the row if it doesn't match the schema.
*   **Storage Gate**: Dataplex DQ rules alert if `% nulls > 5%`.

---

## Monitoring & Observability

### Pipeline Metrics
*   **System Lag**: (Streaming) How far behind is the pipeline?
*   **Throughput**: Elements/second processed.
*   **Error Rate**: Count of elements sent to Dead Letter Queue.

### Operational Metrics
*   **Slot Usage**: BigQuery slot consumption.
*   **Storage Growth**: GCS bucket size trends.
*   **Freshness**: Time since last update to BigQuery table.

---

## Scalability & Cost

### Scalability
*   **Dataflow**: Enable **Dataflow Prime** and **Vertical Autoscaling** to handle spikes in data volume without manual intervention.
*   **BigQuery**: Serverless architecture scales to petabytes of storage and thousands of concurrent queries.

### Cost Optimization
*   **BigQuery Editions**: Use "Standard" edition for ad-hoc, "Enterprise" for critical ML workloads.
*   **Partitioning/Clustering**: Mandatory for BigQuery tables to reduce query costs.
*   **Flex Slots**: Purchase committed slots for steady-state ingestion to save ~40% over on-demand.
*   **GCS Lifecycle**: Move objects to Coldline after 30 days, Archive after 90 days.

---

## Compliance & Reliability

### Regulatory Compliance
*   **Right to be Forgotten**: BigQuery supports DML (`DELETE`) to remove user data.
*   **Data Residency**: All resources pinned to a specific region (e.g., `us-central1`) or multi-region (`US`).

### Reliability & DR
*   **Multi-Region**: Use Multi-region GCS buckets and BigQuery datasets for geo-redundancy.
*   **Draining**: Update streaming pipelines by "draining" (processing in-flight data) before stopping.
*   **Snapshots**: Daily snapshots of BigQuery tables for accidental deletion recovery.

---

## Testing Strategy

### Code Tests
*   **Unit Tests**: Test individual Dataflow `DoFn` logic (e.g., parsing function) using `apache_beam.testing`.
*   **Schema Tests**: Verify Avro/Protobuf schemas match expectations.

### System Tests
*   **Integration Tests**: Run the pipeline with a small "Golden Dataset" and verify output in BigQuery matches expected result.
*   **Load Tests**: Publish high-volume synthetic messages to Pub/Sub to verify autoscaling settings.

---

## Best Practices Checklist

*   ✅ **Use Dead Letter Queues**: Never let a bad record crash a streaming pipeline.
*   ✅ **Enable VPC-SC**: Protect data from exfiltration.
*   ✅ **Use Partitioning**: Partition BigQuery tables by ingestion time or event time.
*   ✅ **Tag PII**: Use Data Catalog tags to identify sensitive columns.
*   ✅ **Monitor Lag**: Set alerts for Dataflow System Lag > 5 minutes.
*   ✅ **Use Templates**: Deploy Dataflow jobs using Flex Templates for reproducibility.

---

## Alternatives & Tradeoffs

### Alternative 1: Dataproc (Spark)
*   **Pros**: Easier migration for existing Hadoop/Spark teams. Huge open-source ecosystem.
*   **Cons**: Higher operational overhead (cluster management) than Dataflow. Slower autoscaling.
*   **Tradeoff**: Use Dataproc if you have heavy legacy Spark code; use Dataflow for greenfield.

### Alternative 2: BigQuery Subscription (Direct Ingest)
*   **Pros**: No Dataflow pipeline needed. Pub/Sub writes directly to BQ. Extremely simple and cheap.
*   **Cons**: No transformation capability (ETL). Limited validation.
*   **Tradeoff**: Use Direct Ingest for simple "dump to warehouse" cases; use Dataflow for ETL/Cleaning.

---

## Open Source Alternatives

### Apache Spark
*   **Description**: Unified analytics engine.
*   **Pros**: Industry standard, runs anywhere.
*   **Cons**: Managing clusters (even on K8s) is complex.

### Apache Kafka
*   **Description**: Distributed event streaming.
*   **Pros**: High throughput, low latency.
*   **Cons**: Operational complexity (ZooKeeper, brokers) vs Pub/Sub (Serverless).

### Delta Lake / Hudi / Iceberg
*   **Description**: Open table formats for lakehouses.
*   **Pros**: Vendor agnostic storage format.
*   **Cons**: BigQuery native storage often outperforms open formats on GCP for query speed.

---

## Architecture Comparison Table

| Category | Description |
| :--- | :--- |
| **Architecture Name** | Data Lakehouse Ingestion & Governance |
| **GCP Services Used** | GCS, Pub/Sub, Dataflow, BigQuery, Dataplex |
| **Flow Summary** | Source → GCS/PubSub → Dataflow (Clean) → BigQuery (Store) → Vertex AI |
| **ML Lifecycle Stage** | Data Ingestion & Processing |
| **Advantages** | Unified batch/stream, strong governance, serverless scale |
| **Disadvantages** | Dataflow learning curve (Beam SDK), cost at very low scale |
| **Scalability** | Auto-scales to petabytes and millions of events/sec |
| **Security Controls** | VPC-SC, CMEK, IAM, PII Masking |
| **Cost Strategy** | Lifecycle rules, Partitioning, Slots, Autoscaling |
| **Best Use Cases** | Enterprise ML platform, regulated data, mixed batch/stream |
| **Multi-region Options** | Supported via Multi-region buckets and datasets |
| **Open Source Alternatives** | Spark, Kafka, Delta Lake |

---

<div align="center">

### 🌟 Star this repository if you find it helpful!

Made with ❤️ by [Jaydeep Gohel](https://jaydeepgohel.com)

</div>
