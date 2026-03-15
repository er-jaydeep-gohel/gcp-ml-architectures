# Data Ingestion & Lakehouse Architecture - Terraform Implementation

This directory contains the complete Terraform implementation for the **GCP Data Lakehouse Architecture** with private networking, CMEK encryption, and Dataplex governance.

## Architecture Overview

This architecture provides a scalable, governed, and secure foundation for ML data operations using GCS, Dataflow, BigQuery, Pub/Sub, and Dataplex.

### High-Level Diagram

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

## When to Use

✅ **Use this architecture when:**
- You have a mix of structured (SQL) and unstructured (Images, Logs) data
- You require both real-time (streaming) and historical (batch) data availability
- Strict data governance, lineage, and security (PII masking) are required
- You need to democratize data access across Data Science and Analyst teams
- You are building a foundation for a Feature Store

❌ **Do NOT use this architecture when:**
- **Small Scale**: You only have a few CSV files (use BigQuery Data Transfer Service)
- **No Streaming**: You only have nightly batch loads (use BigQuery Load jobs)
- **Ultra-low Latency Writes**: You need <10ms transactional writes (use Cloud Spanner)
- **Legacy Hadoop**: You are lifting and shifting HDFS/Spark without refactoring (use Dataproc)

## Implementation Details

### Terraform Resources

- **VPC**: Private network with Cloud NAT for private IP Dataflow workers
- **GCS Buckets**: Raw, Processed, Curated, DLQ, and Dataflow temp buckets
- **BigQuery**: Raw and Curated datasets with partitioned/clustered tables
- **Pub/Sub**: Topics and subscriptions with schema validation and DLQ
- **KMS**: Customer Managed Encryption Keys for all data at rest
- **Dataplex**: Lake, zones, and assets for governance and discovery
- **IAM**: Service accounts with least-privilege permissions

### Security Features

- **Encryption**: All data at rest encrypted with CMEK (KMS)
- **Private Connectivity**: VPC with Private Google Access and Cloud NAT
- **IAM**: Granular service account permissions
- **Dataplex**: Centralized governance and access control
- **Audit Logging**: Enabled for all data access

### Networking Model

- **VPC**: Custom VPC with single subnet
- **Private IP**: Dataflow workers use private IPs only
- **Cloud NAT**: Enables internet access for private workers
- **Private Google Access**: Enabled for accessing Google APIs

## How to Deploy

### Prerequisites

1. **GCP Project**: Create or use existing GCP project
2. **Enable Billing**: Ensure billing is enabled
3. **gcloud CLI**: Install and authenticate
4. **Terraform**: Install Terraform >= 1.5.0

### Deployment Steps

1. **Clone Repository**:
   ```bash
   cd terraform/01-data-ingestion-lakehouse
   ```

2. **Configure Variables**:
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   # Edit terraform.tfvars with your project details
   ```

3. **Initialize Terraform**:
   ```bash
   terraform init
   ```

4. **Format Code**:
   ```bash
   terraform fmt -recursive
   ```

5. **Validate Configuration**:
   ```bash
   terraform validate
   ```

6. **Review Plan**:
   ```bash
   terraform plan
   ```

7. **Apply Configuration**:
   ```bash
   terraform apply
   ```

8. **Save Outputs**:
   ```bash
   terraform output > outputs.txt
   ```

## Testing with Sample App

The `app/` directory contains a Python script to verify the setup.

### Setup

1. **Install Dependencies**:
   ```bash
   cd app
   pip install -r requirements.txt
   ```

2. **Authenticate**:
   ```bash
   gcloud auth application-default login
   ```

### Run Test

```bash
python main.py \
  --project-id YOUR_PROJECT_ID \
  --region us-central1 \
  --bucket-raw $(terraform output -raw bucket_raw_name) \
  --dataset-curated $(terraform output -raw bq_dataset_curated_id) \
  --pubsub-topic $(terraform output -raw pubsub_topic_events_name) \
  --num-transactions 100 \
  --num-events 50
```

### What the Test Does

1. **Generates** 100 sample transaction records
2. **Uploads** transactions CSV to Raw GCS bucket
3. **Loads** CSV data to BigQuery transactions table
4. **Publishes** 50 sample events to Pub/Sub topic
5. **Queries** BigQuery tables to verify data

## Cost Estimation

### Monthly Cost (Typical Dev Environment)

| Service | Usage | Cost |
|---------|-------|------|
| **GCS** | 100 GB Standard | ~$2 |
| **BigQuery** | 1 TB storage, 100 GB queries | ~$25 |
| **Pub/Sub** | 10 GB messages | ~$0.50 |
| **Dataflow** | 10 hours/month (n1-standard-4) | ~$20 |
| **Dataplex** | 1 lake, 2 zones | ~$10 |
| **VPC** | Cloud NAT | ~$30 |
| **KMS** | 5 keys, 10K operations | ~$1 |
| **Total** | | **~$88/month** |

### Production Cost Optimization

- Use **BigQuery Editions** (Standard vs Enterprise)
- Enable **Dataflow Prime** for autoscaling
- Implement **GCS Lifecycle** policies (Archive after 90 days)
- Use **Committed Use Discounts** for steady-state workloads

## Security Considerations

### Data Protection

- **CMEK**: All data encrypted with customer-managed keys
- **VPC-SC**: (Optional) Add VPC Service Controls perimeter
- **DLP**: Integrate Cloud DLP for PII detection and masking
- **Audit Logs**: Enable data access logs for compliance

### Access Control

- **Service Accounts**: Separate SAs for Dataflow, Composer
- **Least Privilege**: Minimal IAM permissions per service
- **Dataplex**: Centralized policy management

### Network Security

- **Private IP**: Dataflow workers have no public IPs
- **Cloud NAT**: Controlled internet egress
- **Firewall Rules**: Internal communication only

## Open Source Alternatives

### Apache Spark
- **Description**: Unified analytics engine
- **Pros**: Industry standard, runs anywhere
- **Cons**: Managing clusters (even on K8s) is complex
- **GCP Alternative**: Dataproc

### Apache Kafka
- **Description**: Distributed event streaming
- **Pros**: High throughput, low latency
- **Cons**: Operational complexity vs Pub/Sub
- **GCP Alternative**: Pub/Sub (serverless)

### Delta Lake / Hudi / Iceberg
- **Description**: Open table formats for lakehouses
- **Pros**: Vendor agnostic storage format
- **Cons**: BigQuery native storage often outperforms
- **GCP Alternative**: BigQuery native tables

### Apache Hive
- **Description**: Data warehouse on Hadoop
- **Pros**: Open source, SQL interface
- **Cons**: Requires Hadoop cluster management
- **GCP Alternative**: BigQuery

## Troubleshooting

### Terraform Errors

**Error**: `Error creating KMS KeyRing: googleapi: Error 403: Permission denied`
- **Solution**: Enable Cloud KMS API and ensure you have `roles/cloudkms.admin`

**Error**: `Error creating Dataplex Lake: API not enabled`
- **Solution**: Enable Dataplex API: `gcloud services enable dataplex.googleapis.com`

### Application Errors

**Error**: `google.auth.exceptions.DefaultCredentialsError`
- **Solution**: Run `gcloud auth application-default login`

**Error**: `403 Forbidden: Access Denied`
- **Solution**: Ensure your user/SA has required IAM roles

## Clean Up

To destroy all resources:

```bash
terraform destroy
```

**Warning**: This will delete all data in GCS buckets and BigQuery datasets. Ensure you have backups if needed.

## Next Steps

1. **Deploy Dataflow Pipeline**: Create batch and streaming Dataflow jobs
2. **Configure Cloud Composer**: Set up orchestration DAGs
3. **Enable VPC-SC**: Add VPC Service Controls perimeter
4. **Integrate DLP**: Add PII detection and masking
5. **Set Up Monitoring**: Create Cloud Monitoring dashboards and alerts

## Additional Resources

- [Google Cloud Architecture Framework](https://cloud.google.com/architecture/framework)
- [Vertex AI Best Practices](https://cloud.google.com/vertex-ai/docs/best-practices)
- [Dataplex Documentation](https://cloud.google.com/dataplex/docs)
- [Dataflow Documentation](https://cloud.google.com/dataflow/docs)
- [BigQuery Best Practices](https://cloud.google.com/bigquery/docs/best-practices)

---

<div align="center">

### 🌟 Star this repository if you find it helpful!

Made with ❤️ by [Jaydeep Gohel](https://jaydeepgohel.com)

</div>
