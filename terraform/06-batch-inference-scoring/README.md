# Batch Inference & High-Throughput Scoring

This directory contains the Terraform implementation and sample application for the **Batch Inference & High-Throughput Scoring Architecture**.

## Architecture Overview

A scalable **Batch Inference architecture** using **Vertex AI Batch Prediction** for offline, high-throughput scoring of large datasets. This architecture optimizes for cost and throughput rather than latency, enabling scoring of millions of records asynchronously for use cases like marketing campaigns, risk assessment, and nightly reporting.

### High-Level Diagram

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

## When to Use

✅ **Use this architecture when:**
- You need to score **large datasets** (>100K records) where latency is not critical.
- You have **scheduled scoring** needs (nightly churn prediction, weekly recommendations).
- You want to **minimize cost** (batch is ~10x cheaper than online endpoints).
- You need to generate **reports** or **marketing lists** based on ML predictions.
- Your use case is **asynchronous** (email campaigns, inventory planning).

❌ **Do NOT use this architecture when:**
- You need **real-time predictions** (<1 second latency) - use Online Prediction.
- You have a **small dataset** (<1K records) - just run in a notebook.
- You need **interactive** results - use Online Prediction.

## Implementation Details

### Terraform Resources

- **VPC**: Private network with subnets, Cloud NAT, and firewall rules
- **BigQuery**: Input and output datasets with partitioned tables
- **Cloud Storage**: Buckets for input data, output results, errors, and models
- **KMS**: Customer-managed encryption keys for data encryption
- **Vertex AI**: Batch Prediction jobs with private IP support
- **Cloud Functions**: Orchestration function to submit batch jobs
- **Cloud Scheduler**: Automated job triggering on cron schedule
- **Pub/Sub**: Event notifications for job status
- **IAM**: Least-privilege service accounts for all components
- **Monitoring**: Dashboards, alerts, and logging

### Security Features

- **Encryption**: All data at rest encrypted with customer-managed KMS keys
- **Private Connectivity**: VPC with private IP, Cloud NAT for outbound access
- **IAM**: Dedicated service accounts with minimal permissions
- **Network Security**: Firewall rules, no public IPs on workers
- **Audit Logging**: Cloud Audit Logs for all API calls

### Networking Model

- **Private VPC**: All resources deployed in private subnet
- **Cloud NAT**: Outbound internet access for workers
- **VPC Service Controls**: (Optional) Service perimeter for data exfiltration prevention
- **Private Google Access**: Access to GCP APIs without public IPs

## How to Deploy

### Prerequisites

1. GCP Project with billing enabled
2. Required APIs enabled:
   - Vertex AI API
   - BigQuery API
   - Cloud Storage API
   - Cloud Functions API
   - Cloud Scheduler API
   - Pub/Sub API
   - Cloud KMS API
   - Compute Engine API

3. Terraform >= 1.5.0 installed

### Deployment Steps

1. **Initialize Terraform**:
   ```bash
   cd terraform/06-batch-inference-scoring
   terraform init
   ```

2. **Configure Variables**:
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   # Edit terraform.tfvars with your values
   ```

3. **Review Plan**:
   ```bash
   terraform plan
   ```

4. **Apply**:
   ```bash
   terraform apply
   ```

5. **Note Outputs**:
   ```bash
   terraform output
   ```

## Testing with Sample App

The `app/` directory contains a Python script to verify the setup.

### Setup

1. **Install Dependencies**:
   ```bash
   cd app
   pip install -r requirements.txt
   ```

2. **Set Environment Variables**:
   ```bash
   export GOOGLE_APPLICATION_CREDENTIALS=/path/to/service-account-key.json
   ```

3. **Run the Test App**:
   ```bash
   python main.py \
     --project-id YOUR_PROJECT_ID \
     --region us-central1 \
     --input-dataset INPUT_DATASET_ID \
     --input-table INPUT_TABLE_ID \
     --output-dataset OUTPUT_DATASET_ID \
     --output-table OUTPUT_TABLE_ID \
     --function-url CLOUD_FUNCTION_URL \
     --model-resource-name projects/PROJECT/locations/REGION/models/MODEL_ID \
     --num-records 1000
   ```

### What the Test App Does

1. **Generates Synthetic Data**: Creates 1000 transaction records
2. **Loads to BigQuery**: Inserts data into input table
3. **Triggers Batch Job**: Calls Cloud Function to submit job
4. **Monitors Progress**: Polls job status until completion
5. **Validates Results**: Queries output table and displays statistics

## Cost Estimation

### Monthly Cost Breakdown (Assumptions: 1M records/day, n1-standard-4, 10 workers)

| Service | Usage | Estimated Cost |
|---------|-------|----------------|
| Vertex AI Batch Prediction | 1M predictions/day | $150-200/month |
| BigQuery Storage | 100GB | $2/month |
| BigQuery Queries | 1TB processed | $5/month |
| Cloud Storage | 500GB | $10/month |
| Cloud Functions | 30 invocations/month | <$1/month |
| Cloud Scheduler | 1 job | <$1/month |
| Cloud KMS | 1 key | $1/month |
| VPC/Networking | Standard | $5-10/month |
| **Total** | | **~$175-230/month** |

### Cost Optimization Tips

- Use **Spot VMs** for workers (70% savings)
- Right-size machine types based on model requirements
- Optimize batch size for throughput
- Use BigQuery partitioning and clustering
- Set lifecycle policies on GCS buckets

## Open Source Alternatives

### Apache Spark MLlib
- **Description**: Distributed ML library for Spark
- **Pros**: Runs anywhere (on-prem, AWS, GCP)
- **Cons**: Requires managing Spark clusters

### Ray Serve (Batch Mode)
- **Description**: Scalable serving framework
- **Pros**: Supports any Python model, flexible
- **Cons**: You manage the Ray cluster (on GKE)

### Dataflow with RunInference
- **Description**: Apache Beam pipeline with ML inference
- **Pros**: More control over pre/post-processing
- **Cons**: Higher complexity, manual scaling

## Troubleshooting

### Common Issues

1. **Job fails to start**
   - Check service account permissions
   - Verify model resource name is correct
   - Ensure input table exists and has data

2. **High error rate**
   - Check error bucket for failed records
   - Validate input data schema matches model expectations
   - Review Cloud Logging for detailed errors

3. **Slow performance**
   - Increase `max_replica_count`
   - Use larger machine types
   - Optimize BigQuery table partitioning

4. **Permission denied errors**
   - Verify IAM roles are correctly assigned
   - Check KMS key permissions for service accounts
   - Ensure VPC Service Controls (if enabled) allow access

## Monitoring & Observability

### Key Metrics to Monitor

- **Job Status**: Track RUNNING, SUCCEEDED, FAILED states
- **Duration**: Alert if jobs take >2x normal time
- **Error Rate**: Alert if >5% of records fail
- **Throughput**: Records processed per second
- **Cost**: Track spending per job

### Dashboards

Access the monitoring dashboard:
```
https://console.cloud.google.com/monitoring/dashboards
```

### Logs

View batch job logs:
```bash
gcloud logging read "resource.type=aiplatform.googleapis.com/BatchPredictionJob" --limit 50
```

## Security Considerations

### Data Protection
- All data encrypted at rest with CMEK
- Data in transit encrypted with TLS
- No data leaves GCP network (private IPs)

### Access Control
- Service accounts follow least-privilege principle
- IAM conditions for time-based access (optional)
- VPC Service Controls for data perimeter

### Compliance
- Cloud Audit Logs enabled for all API calls
- Data residency: Process data in same region as storage
- GDPR/HIPAA: Use appropriate data handling policies

## Architecture Comparison

| Category | Description |
|----------|-------------|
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

## Best Practices

✅ **Use BigQuery for Structured Data**: Faster than GCS JSONL for tabular data
✅ **Monitor Error Files**: Always check for failed records
✅ **Set Timeouts**: Prevent runaway jobs (e.g., 24 hours max)
✅ **Use Dedicated Service Account**: Don't use default Compute Engine SA
✅ **Version Models**: Pin to specific model versions (not "latest")
✅ **Partition Output Tables**: Use date partitioning for efficient queries

## Next Steps

1. Deploy a trained model to Vertex AI Model Registry
2. Update Cloud Scheduler body with actual model resource name
3. Test with small batch (100 records) first
4. Set up alerting for production workloads
5. Configure VPC Service Controls for enhanced security

## Support

For issues or questions:
- Check Cloud Logging for detailed error messages
- Review Vertex AI documentation: https://cloud.google.com/vertex-ai/docs/predictions/batch-predictions
- Open an issue in the repository

---

<div align="center">

### 🌟 Star this repository if you find it helpful!

Made with ❤️ by [Jaydeep Gohel](https://jaydeepgohel.com)

</div>
