# 06. Batch Inference & High-Throughput Scoring

## Summary

A scalable **Batch Inference architecture** using **Vertex AI Batch Prediction** for offline, high-throughput scoring of large datasets. This architecture optimizes for cost and throughput rather than latency, enabling scoring of millions of records asynchronously for use cases like marketing campaigns, risk assessment, and nightly reporting.

---

## Intent / Problem

**Problem**: Organizations need to score large volumes of data but face challenges:
*   **Scale**: Need to score millions of records (entire customer base, product catalog).
*   **Cost**: Running online endpoints 24/7 for batch scoring is expensive.
*   **Latency Not Critical**: Results needed in hours/days, not milliseconds.
*   **Resource Waste**: Manual scripts don't scale and waste engineering time.
*   **Scheduling**: Need to run scoring on a schedule (nightly, weekly).

**Intent**: Build an efficient batch scoring system that:
*   **Scales Horizontally**: Processes millions of records in parallel.
*   **Optimizes Cost**: Uses cheaper compute than always-on endpoints.
*   **Automates**: Runs on schedule without manual intervention.
*   **Handles Failures**: Retries failed records automatically.

---

## When to Use

✅ **Use this architecture when:**
*   You need to score **large datasets** (>100K records) where latency is not critical.
*   You have **scheduled scoring** needs (nightly churn prediction, weekly recommendations).
*   You want to **minimize cost** (batch is ~10x cheaper than online endpoints).
*   You need to generate **reports** or **marketing lists** based on ML predictions.
*   Your use case is **asynchronous** (email campaigns, inventory planning).

❌ **Do NOT use this architecture when:**
*   You need **real-time predictions** (<1 second latency) - use Online Prediction.
*   You have a **small dataset** (<1K records) - just run in a notebook.
*   You need **interactive** results - use Online Prediction.

---

## Google Cloud Architecture Framework Mapping

### Operational Excellence ✅
*   **Managed Service**: Vertex AI handles infrastructure provisioning and scaling.
*   **Automation**: Cloud Scheduler triggers jobs automatically.
*   **Retries**: Automatic retries for transient failures.

### Security ✅
*   **Service Accounts**: Jobs run with minimal IAM permissions.
*   **Private IPs**: Workers run in a private VPC network.
*   **VPC-SC**: Enforce Service Perimeter to prevent data exfiltration.

### Reliability ✅
*   **Fault Tolerance**: Failed records are written to error files for inspection.
*   **Automatic Retries**: Vertex AI retries failed items (configurable).
*   **Durability**: Results written to BigQuery or GCS (99.999999999% durability).

### Cost Optimization ✅
*   **Pay-per-Use**: Only pay for compute during job execution (no idle costs).
*   **Spot Instances**: (Check latest docs) Potentially use Spot for further savings.
*   **Efficient Batching**: Process thousands of records per worker.

### Performance Efficiency ✅
*   **Parallel Processing**: Automatically shards data across multiple workers.
*   **Optimized I/O**: BigQuery Storage API for fast data reads.

---

## Vertex AI Best Practices Mapping

✅ **Use BigQuery for Structured Data**: Faster than GCS JSONL for tabular data.
✅ **Monitor Error Files**: Always check the error output for failed predictions.
✅ **Set Timeouts**: Prevent runaway jobs from consuming resources.
✅ **Version Models**: Pin to specific model versions in the Registry.

---

## GCP Services Used

| Service | Purpose | Configuration |
| :--- | :--- | :--- |
| **Vertex AI Batch Prediction** | Managed Batch Scoring | Configurable machine types, parallelism. |
| **BigQuery** | Input Source & Output Destination | Partitioned tables for efficient reads/writes. |
| **Cloud Storage** | Alternative I/O & Error Logs | Regional buckets for low-latency access. |
| **Cloud Scheduler** | Job Triggering | Cron-based scheduling (e.g., daily at 2 AM). |
| **Cloud Functions** | Orchestration | Submits batch jobs, handles completion callbacks. |
| **Cloud Monitoring** | Observability | Job status, duration, error rate. |

---

## Architecture Diagram (ASCII)

```
┌────────────────────────────────────────────────────────────────────────────────────────────────────────┐
│                                          ORCHESTRATION LAYER                                           │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Cloud Scheduler (Cron: 0 2 * * *)                                                               │  │
│  │  "Run daily at 2 AM UTC"                                                                         │  │
│  └──────────────────────────────────────┬───────────────────────────────────────────────────────────┘  │
│                                         │ Trigger                                                     │
│                                         ▼                                                             │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Cloud Function: "submit_batch_job"                                                              │  │
│  │  • Reads job config (model version, input table, output table)                                   │  │
│  │  • Submits BatchPredictionJob to Vertex AI                                                       │  │
│  │  • Returns job ID                                                                                │  │
│  └──────────────────────────────────────┬───────────────────────────────────────────────────────────┘  │
│                                         │ Submit Job                                                  │
└─────────────────────────────────────────┼─────────────────────────────────────────────────────────────┘
                                          │
┌─────────────────────────────────────────▼─────────────────────────────────────────────────────────────┐
│                                    BATCH PREDICTION EXECUTION                                          │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Vertex AI Batch Prediction Job                                                                  │  │
│  │                                                                                                  │  │
│  │  Configuration:                                                                                  │  │
│  │  • Model: projects/my-project/locations/us-central1/models/fraud-detector/versions/5            │  │
│  │  • Input: bq://my-project.ml_data.transactions_to_score                                         │  │
│  │  • Output: bq://my-project.ml_results.fraud_predictions                                         │  │
│  │  • Machine Type: n1-standard-4                                                                   │  │
│  │  • Max Replicas: 10                                                                              │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
│                                                                                                        │
│  ┌────────────────┐         ┌────────────────┐         ┌────────────────┐         ┌────────────────┐  │
│  │  Worker 1      │         │  Worker 2      │         │  Worker N      │         │  Coordinator   │  │
│  │  ┌──────────┐  │         │  ┌──────────┐  │         │  ┌──────────┐  │         │                │  │
│  │  │ Model    │  │         │  │ Model    │  │         │  │ Model    │  │         │  • Shards data │  │
│  │  │ Container│  │         │  │ Container│  │         │  │ Container│  │         │  • Aggregates  │  │
│  │  └──────────┘  │         │  └──────────┘  │         │  └──────────┘  │         │    results     │  │
│  │                │         │                │         │                │         │  • Handles     │  │
│  │  Shard 1       │         │  Shard 2       │         │  Shard N       │         │    errors      │  │
│  │  (Rows 1-10K)  │         │  (Rows 10K-20K)│         │  (Rows 90K-100K)│        │                │  │
│  └────────┬───────┘         └────────┬───────┘         └────────┬───────┘         └────────────────┘  │
│           │                          │                          │                                     │
│           │ Read                     │ Read                     │ Read                                │
│           ▼                          ▼                          ▼                                     │
└───────────┼──────────────────────────┼──────────────────────────┼─────────────────────────────────────┘
            │                          │                          │
┌───────────▼──────────────────────────▼──────────────────────────▼─────────────────────────────────────┐
│                                    DATA SOURCES & DESTINATIONS                                         │
│                                                                                                        │
│  ┌────────────────────────────────┐         ┌────────────────────────────────┐                        │
│  │  INPUT                         │         │  OUTPUT                        │                        │
│  │                                │         │                                │                        │
│  │  ┌──────────────────────────┐  │         │  ┌──────────────────────────┐  │                        │
│  │  │  BigQuery Table          │  │         │  │  BigQuery Table          │  │                        │
│  │  │  ml_data.transactions    │  │         │  │  ml_results.predictions  │  │                        │
│  │  │                          │  │         │  │                          │  │                        │
│  │  │  • user_id               │  │         │  │  • user_id               │  │                        │
│  │  │  • transaction_amount    │  │         │  │  • fraud_probability     │  │                        │
│  │  │  • merchant_category     │  │         │  │  • prediction_timestamp  │  │                        │
│  │  │  • ...                   │  │         │  │  • model_version         │  │                        │
│  │  └──────────────────────────┘  │         │  └──────────────────────────┘  │                        │
│  │                                │         │                                │                        │
│  │  Alternative: GCS (JSONL/CSV)  │         │  Alternative: GCS (JSONL)      │                        │
│  └────────────────────────────────┘         └────────────────────────────────┘                        │
│                                                                                                        │
│  ┌────────────────────────────────────────────────────────────────────────────────────────────────┐   │
│  │  ERROR OUTPUT (GCS)                                                                            │   │
│  │  gs://my-bucket/batch-errors/job-123/errors.jsonl                                              │   │
│  │  • Contains records that failed to score (malformed input, model errors)                       │   │
│  └────────────────────────────────────────────────────────────────────────────────────────────────┘   │
└────────────────────────────────────────────────────────────────────────────────────────────────────────┘
```

---

## Detailed Flow Explanation

### Phase 1: Job Scheduling & Submission
1.  **Trigger**: Cloud Scheduler fires at the configured time (e.g., 2 AM daily).
2.  **Cloud Function**: The function is invoked and:
    *   Reads configuration (which model version, which input table).
    *   Constructs a `BatchPredictionJob` request.
    *   Submits the job to Vertex AI via the API.
3.  **Job ID**: The function receives a job ID and optionally logs it for tracking.

### Phase 2: Data Sharding & Worker Provisioning
1.  **Provisioning**: Vertex AI spins up a cluster of worker nodes (e.g., 10 nodes with `n1-standard-4`).
2.  **Sharding**: The input data (BigQuery table or GCS files) is automatically sharded across workers.
    *   Worker 1 gets rows 1-10,000.
    *   Worker 2 gets rows 10,001-20,000.
    *   And so on.

### Phase 3: Inference Execution
1.  **Model Loading**: Each worker loads the model container (e.g., TensorFlow Serving) and the model artifacts.
2.  **Batch Processing**: Each worker:
    *   Reads its shard of data.
    *   Runs inference on batches of records (e.g., 100 records at a time).
    *   Collects predictions.
3.  **Error Handling**: If a record fails (malformed input, model error):
    *   The error is logged.
    *   The record is written to the error output (GCS).
    *   Processing continues with the next record.

### Phase 4: Results Aggregation & Output
1.  **Write Results**: Each worker writes its predictions to the output destination:
    *   **BigQuery**: Appends rows to the output table.
    *   **GCS**: Writes JSONL files to the output bucket.
2.  **Completion**: Once all workers finish, the job status changes to `JOB_STATE_SUCCEEDED`.
3.  **Notification**: (Optional) A Cloud Function is triggered on job completion to send a Slack/email notification.

---

## Security Design

### Job Security
*   **Service Account**: The batch job runs as a dedicated SA with permissions:
    *   `roles/bigquery.dataViewer` (read input table).
    *   `roles/bigquery.dataEditor` (write output table).
    *   `roles/storage.objectViewer` (read model artifacts).
*   **No Public IPs**: Workers run in a private VPC network.

### Infrastructure Security
*   **VPC-SC**: Enforce a Service Perimeter around BigQuery, GCS, and Vertex AI.
*   **CMEK**: Encrypt output data with customer-managed keys.

---

## Data Governance & Lineage

### Traceability
*   **Job Metadata**: Vertex AI records:
    *   Input URI (which table/bucket).
    *   Output URI (where results were written).
    *   Model version used.
    *   Job start/end time.
*   **BigQuery Lineage**: If using BigQuery, lineage automatically tracks: `Input Table -> Batch Job -> Output Table`.

### Quality Gates
*   **Error Monitoring**: Set alerts if error rate > 5% (indicates bad input data or model issues).

---

## Monitoring & Observability

### Job Metrics
*   **Status**: Monitor job state (`RUNNING`, `SUCCEEDED`, `FAILED`).
*   **Duration**: Track how long jobs take (alert if >2x normal duration).
*   **Throughput**: Records processed per second.
*   **Error Rate**: Percentage of records that failed.

### Operational Metrics
*   **Resource Usage**: Monitor CPU/Memory usage of workers to optimize machine type.
*   **Cost**: Track the cost per job (Vertex AI Training cost).

---

## Scalability & Cost

### Scalability
*   **Horizontal Scaling**: Increase `max_replica_count` to process faster (e.g., from 10 to 50 workers).
*   **Data Volume**: Can handle billions of records (limited only by BigQuery/GCS scale).

### Cost Optimization
*   **Right-Sizing**: Use the smallest machine type that fits the model (e.g., `n1-standard-2` for small models).
*   **Batch Size**: Tune the batch size sent to the model for optimal throughput.
*   **Spot Instances**: (Check latest docs) Use Spot VMs if supported for ~70% savings.

---

## Compliance & Reliability

### Regulatory Compliance
*   **Data Residency**: Process data in the same region where it's stored.
*   **Audit**: Cloud Audit Logs record who submitted the job.

### Reliability & DR
*   **Retries**: Vertex AI automatically retries failed items (up to a configurable limit).
*   **Error Files**: Failed records are written to GCS for manual inspection and reprocessing.

---

## Failure Modes & Mitigations

| Failure Mode | Impact | Probability | Mitigation |
| :--- | :--- | :--- | :--- |
| Bad Input Data | Records fail to score | Medium | Validate data before submission, monitor error rate |
| Model Container Crash | Job fails | Low | Use tested containers (TF Serving, Triton) |
| Timeout | Job killed | Low | Set appropriate timeout (e.g., 24 hours for large jobs) |
| Quota Exceeded | Job fails to start | Medium | Request quota increase, monitor usage |
| Output Table Full | Write fails | Very Low | Use partitioned tables, set retention policies |

---

## Testing Strategy

### Code Tests
*   **Small Batch Test**: Run a job with 100 rows to verify model and permissions.

### System Tests
*   **End-to-End Test**: Run a full job with synthetic data and verify output matches expected results.
*   **Error Handling Test**: Include malformed records in the input and verify they appear in the error file.

---

## Best Practices Checklist

*   ✅ **Use BigQuery for Structured Data**: Faster than GCS JSONL for tabular data.
*   ✅ **Monitor Error Files**: Always check for failed records.
*   ✅ **Set Timeouts**: Prevent runaway jobs (e.g., 24 hours max).
*   ✅ **Use Dedicated Service Account**: Don't use default Compute Engine SA.
*   ✅ **Version Models**: Pin to specific model versions (not "latest").
*   ✅ **Partition Output Tables**: Use date partitioning for efficient queries.

---

## Alternatives & Tradeoffs

### Alternative 1: Dataflow with RunInference
*   **Pros**: More control over pre/post-processing. Can combine with complex ETL logic.
*   **Cons**: Higher complexity (need to write Beam code). Manual scaling configuration.
*   **Tradeoff**: Use Dataflow if you need complex data transformations in the same pipeline; use Vertex Batch Prediction for simple scoring.

### Alternative 2: Spark on Dataproc
*   **Pros**: Good if you already have Spark infrastructure. Can use MLlib or custom models.
*   **Cons**: Higher operational overhead (cluster management). Slower autoscaling than Vertex AI.
*   **Tradeoff**: Use Dataproc if you're migrating from on-prem Spark; use Vertex AI for greenfield.

### Alternative 3: Custom Script (Python + BigQuery)
*   **Pros**: Maximum control.
*   **Cons**: Doesn't scale (single machine). No automatic retries. Hard to monitor.
*   **Tradeoff**: Only for very small datasets (<10K records).

---

## Open Source Alternatives

### Apache Spark MLlib
*   **Description**: Distributed ML library for Spark.
*   **Pros**: Runs anywhere (on-prem, AWS, GCP).
*   **Cons**: Requires managing Spark clusters.

### Ray Serve (Batch Mode)
*   **Description**: Scalable serving framework.
*   **Pros**: Supports any Python model. Flexible.
*   **Cons**: You manage the Ray cluster (on GKE).

---

## Architecture Comparison Table

| Category | Description |
| :--- | :--- |
| **Architecture Name** | Batch Inference & High-Throughput Scoring |
| **GCP Services Used** | Vertex AI Batch Prediction, BigQuery, GCS, Cloud Scheduler |
| **Flow Summary** | Scheduler → Function → Batch Job (Workers) → Output (BQ/GCS) |
| **ML Lifecycle Stage** | Model Serving (Offline) |
| **Advantages** | Cost-effective, scalable, managed, automatic retries |
| **Disadvantages** | Not real-time, cold start overhead |
| **Scalability** | Millions to billions of records |
| **Security Controls** | IAM, VPC-SC, Private IPs, CMEK |
| **Cost Strategy** | Pay-per-use, right-sizing, Spot instances |
| **Best Use Cases** | Marketing campaigns, nightly reports, risk scoring |
| **Multi-region Options** | Run jobs in multiple regions |
| **Open Source Alternatives** | Spark MLlib, Ray Serve, Dask |

---

<div align="center">

### 🌟 Star this repository if you find it helpful!

Made with ❤️ by [Jaydeep Gohel](https://jaydeepgohel.com)

</div>
