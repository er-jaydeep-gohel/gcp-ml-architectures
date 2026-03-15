# Feature Store & Real-time Serving - Terraform Implementation

This directory contains the complete Terraform implementation for the **GCP Feature Store & Serving Architecture** using Vertex AI Feature Store with online/offline stores, BigQuery, and Pub/Sub.

## Architecture Overview

This architecture provides a centralized Feature Store to manage, serve, and monitor ML features, solving the training-serving skew problem.

### High-Level Diagram

```
┌────────────────────────────────────────────────────────────────────────────────────────────────────────┐
│                                          FEATURE ENGINEERING & INGESTION                               │
│                                                                                                        │
│  ┌──────────────┐      ┌──────────────┐      ┌──────────────────────────────┐      ┌────────────────┐  │
│  │  Raw Data    │      │  Batch       │      │    Vertex AI Feature Store   │      │  Feature       │  │
│  │  Sources     │      │  Processing  │      │                              │      │  Registry      │  │
│  │              │      │              │      │  ┌────────────────────────┐  │      │                │  │
│  │  ┌───────┐   │Batch │  ┌────────┐  │Write │  │     Offline Store      │  │Sync  │  ┌──────────┐  │  │
│  │  │BigQuery├──┼─────►│  │BigQuery├──┼─────►│  │      (BigQuery)        │◄─┼──────┤  │ Metadata │  │  │
│  │  └───────┘   │SQL   │  └────────┘  │      │  └────────────────────────┘  │      │  │ Catalog  │  │  │
│  │              │      │              │      │              │               │      │  └──────────┘  │  │
│  │  ┌───────┐   │Stream│  ┌────────┐  │Write │              │ Sync          │      │       ▲        │  │
│  │  │Pub/Sub├───┼─────►│  │Dataflow├──┼─────►│              ▼               │      │       │        │  │
│  │  └───────┘   │Window│  └────────┘  │      │  ┌────────────────────────┐  │      │       │        │  │
│  └──────────────┘      └──────────────┘      │  │      Online Store      │  │      │       │        │  │
│                                              │  │   (Bigtable/Optimized) │  │      │       │        │  │
│                                              │  └────────────────────────┘  │      │       │        │  │
│                                              └──────────────┬───────────────┘      │       │        │  │
└─────────────────────────────────────────────────────────────┼──────────────────────┼───────┼────────┘
                                                              │                      │       │
┌─────────────────────────────────────────────────────────────┼──────────────────────┼───────┼────────┐
│                                          CONSUMPTION        │                      │       │        │
│                                                             │                      │       │        │
│  ┌──────────────────────────────┐                 ┌─────────▼───────────────────┐  │       │        │
│  │    Model Training (Batch)    │                 │   Model Serving (Online)    │  │       │        │
│  │                              │                 │                             │  │       │        │
│  │  ┌────────────────────────┐  │ Point-in-Time   │  ┌───────────────────────┐  │  │       │        │
│  │  │ Vertex AI Pipelines    │◄─┼─────────────────┤  │ Vertex AI Endpoint    │  │  │       │        │
│  │  │ (Training Job)         │  │ Batch Fetch     │  │ (Prediction Service)  │  │  │       │        │
│  │  └────────────────────────┘  │                 │  └───────────────────────┘  │  │       │        │
│  │                              │                 │              ▲              │  │       │        │
│  └──────────────────────────────┘                 │              │ Online Fetch │  │       │        │
│                                                   │              │ (Low Latency)│  │       │        │
│                                                   └──────────────┼──────────────┘  │       │        │
│                                                                  │                 │       │        │
│                                                           ┌──────┴──────┐          │       │        │
│                                                           │ Client App  │          │       │        │
│                                                           └─────────────┘          │       │        │
└────────────────────────────────────────────────────────────────────────────────────┴───────┴────────┘
```

## When to Use

✅ **Use this architecture when:**
- You have multiple models sharing the same entities (Users, Products)
- You require real-time inference with low latency (<20ms)
- You need windowed aggregates (e.g., clicks in last 5 mins) in real-time
- You need point-in-time correctness for historical training datasets
- You want to share features across different data science teams

❌ **Do NOT use this architecture when:**
- **Single Model**: You have one simple model with static features (use BigQuery)
- **Batch Only**: You only do batch scoring (BigQuery is sufficient and cheaper)
- **Unstructured Data**: Working primarily with images or text
- **Extreme Latency**: You need <2ms latency (consider on-device or custom Redis)

## Implementation Details

### Terraform Resources

- **VPC**: Private network with Cloud NAT
- **Vertex AI Feature Store**: Managed feature store with online and offline serving
- **Entity Types**: User and Product entities with multiple features
- **BigQuery**: Offline feature storage with partitioned tables
- **Pub/Sub**: Topics and subscriptions for streaming events
- **GCS Buckets**: Feature data and Dataflow temp storage
- **KMS**: Customer Managed Encryption Keys
- **IAM**: Service accounts with least-privilege permissions

### Security Features

- **Encryption**: All data at rest encrypted with CMEK (KMS)
- **Private Connectivity**: VPC with Private Google Access
- **IAM**: Granular service account permissions
- **Feature Store Access Control**: Separate roles for admin and users
- **Audit Logging**: Enabled for all feature access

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
   cd terraform/02-feature-store-and-serving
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

4. **Validate Configuration**:
   ```bash
   terraform validate
   ```

5. **Review Plan**:
   ```bash
   terraform plan
   ```

6. **Apply Configuration**:
   ```bash
   terraform apply
   ```

7. **Save Outputs**:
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
  --featurestore-id $(terraform output -raw featurestore_id) \
  --entity-user-id $(terraform output -raw entity_user_id) \
  --entity-product-id $(terraform output -raw entity_product_id) \
  --dataset-id $(terraform output -raw bq_dataset_features_id) \
  --pubsub-topic $(terraform output -raw pubsub_topic_events_name) \
  --num-users 100 \
  --num-products 50
```

### What the Test Does

1. **Generates** 100 user features and 50 product features
2. **Writes** features to BigQuery offline store
3. **Imports** features to Vertex AI Feature Store
4. **Reads** online features for serving
5. **Performs** batch read for training (point-in-time)
6. **Publishes** streaming events to Pub/Sub

## Cost Estimation

### Monthly Cost (Typical Dev Environment)

| Service | Usage | Cost |
|---------|-------|------|
| **Feature Store (Online)** | 1 node | ~$200 |
| **BigQuery** | 100 GB storage, 50 GB queries | ~$12 |
| **Pub/Sub** | 5 GB messages | ~$0.25 |
| **Dataflow** | 5 hours/month (n1-standard-4) | ~$10 |
| **GCS** | 50 GB Standard | ~$1 |
| **VPC** | Cloud NAT | ~$30 |
| **KMS** | 5 keys, 5K operations | ~$1 |
| **Total** | | **~$254/month** |

### Production Cost Optimization

- Enable **Autoscaling** for online store nodes
- Use **BigQuery Editions** for predictable costs
- Implement **Feature TTL** to prune old data
- Use **Committed Use Discounts** for steady-state workloads

## Security Considerations

### Data Protection

- **CMEK**: All data encrypted with customer-managed keys
- **VPC-SC**: (Optional) Add VPC Service Controls perimeter
- **Audit Logs**: Enable data access logs for compliance

### Access Control

- **Service Accounts**: Separate SAs for Feature Store, Dataflow, Serving
- **Least Privilege**: Minimal IAM permissions per service
- **Feature Store Roles**: `featurestoreAdmin` for CI/CD, `featurestoreUser` for serving

### Network Security

- **Private IP**: Dataflow workers have no public IPs
- **Cloud NAT**: Controlled internet egress
- **Firewall Rules**: Internal communication only

## Open Source Alternatives

### Feast (Open Source)
- **Description**: Feature store for ML
- **Pros**: Open source, cloud-agnostic, supports many backends
- **Cons**: You manage infrastructure (Redis, etc.), high operational overhead
- **GCP Alternative**: Vertex AI Feature Store (managed)

### Hopsworks
- **Description**: Data-intensive AI platform with feature store
- **Pros**: Open source, comprehensive ML platform
- **Cons**: Complex setup, requires Kubernetes
- **GCP Alternative**: Vertex AI Feature Store

### Custom (Redis + BigQuery)
- **Description**: Build your own with Redis and BigQuery
- **Pros**: Maximum control
- **Cons**: Must build point-in-time join logic (very hard), sync pipelines
- **GCP Alternative**: Vertex AI Feature Store

## Troubleshooting

### Terraform Errors

**Error**: `Error creating Featurestore: API not enabled`
- **Solution**: Enable Vertex AI API: `gcloud services enable aiplatform.googleapis.com`

**Error**: `Error creating KMS KeyRing: Permission denied`
- **Solution**: Ensure you have `roles/cloudkms.admin`

### Application Errors

**Error**: `google.auth.exceptions.DefaultCredentialsError`
- **Solution**: Run `gcloud auth application-default login`

**Error**: `404 Not Found: Featurestore not found`
- **Solution**: Ensure Feature Store is created and ID is correct

**Error**: `Features not available in online store`
- **Solution**: Wait for import operation to complete (can take 10-30 minutes)

## Clean Up

To destroy all resources:

```bash
terraform destroy
```

**Warning**: This will delete the Feature Store and all feature data. Ensure you have backups if needed.

## Next Steps

1. **Import Historical Features**: Batch import historical feature values
2. **Deploy Dataflow Pipeline**: Create streaming pipeline for real-time features
3. **Configure Monitoring**: Set up alerts for feature freshness and serving latency
4. **Enable VPC-SC**: Add VPC Service Controls perimeter
5. **Implement Feature Engineering**: Create feature transformation pipelines

## Additional Resources

- [Vertex AI Feature Store Documentation](https://cloud.google.com/vertex-ai/docs/featurestore)
- [Feature Store Best Practices](https://cloud.google.com/architecture/mlops-continuous-delivery-and-automation-pipelines-in-machine-learning)
- [Point-in-Time Correctness](https://cloud.google.com/vertex-ai/docs/featurestore/serving-online)
- [Feature Store Pricing](https://cloud.google.com/vertex-ai/pricing#feature-store)

---

<div align="center">

### 🌟 Star this repository if you find it helpful!

Made with ❤️ by [Jaydeep Gohel](https://jaydeepgohel.com)

</div>
