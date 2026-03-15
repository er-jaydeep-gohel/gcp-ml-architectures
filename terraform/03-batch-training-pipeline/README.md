# Scalable Batch Training Pipelines - Terraform Implementation

This directory contains the complete Terraform implementation for the **GCP Batch Training Pipeline Architecture** using Vertex AI Pipelines, Cloud Build, and Artifact Registry.

## Architecture Overview

This architecture provides a fully automated ML training process orchestrated by Vertex AI Pipelines (Kubeflow), ensuring reproducibility, traceability, and scalability.

### High-Level Diagram

```
┌────────────────────────────────────────────────────────────────────────────────────────────────────────┐
│                                          CI/CD & ORCHESTRATION                                         │
│                                                                                                        │
│  ┌──────────────┐      ┌──────────────┐      ┌──────────────────────────────┐      ┌────────────────┐  │
│  │  Git Repo    │      │ Cloud Build  │      │   Artifact Registry          │      │ Vertex AI      │  │
│  │ (Pipeline    │Push  │ (CI System)  │Push  │   (Docker Images)            │Pull  │ Pipelines      │  │
│  │  Code)       ├─────►│              ├─────►│                              ├─────►│ (Orchestrator) │  │
│  └──────────────┘      └──────┬───────┘      └──────────────────────────────┘      └───────┬────────┘  │
│                               │                                                            │           │
│                               │ Submit Job                                                 │           │
│                               ▼                                                            │           │
└────────────────────────────────────────────────────────────────────────────────────────────┼───────────┘
                                                                                             │
┌────────────────────────────────────────────────────────────────────────────────────────────┼───────────┐
│                                          PIPELINE EXECUTION FLOW                           │           │
│                                                                                            ▼           │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Vertex AI Pipeline Run                                                                          │  │
│  │                                                                                                  │  │
│  │  ┌──────────────┐    ┌──────────────┐    ┌──────────────┐    ┌──────────────┐    ┌────────────┐  │  │
│  │  │ 1. Data      │    │ 2. Train     │    │ 3. Evaluate  │    │ 4. Condition │    │ 5. Register│  │  │
│  │  │ Extraction   │───►│ (Custom Job) │───►│ (Metrics)    │───►│ (Check     │───►│ Model      │  │  │
│  │  │ (BigQuery)   │    │ (GPU/TPU)    │    │              │    │  Threshold)│    │ (Registry) │  │  │
│  │  └──────┬───────┘    └──────┬───────┘    └──────┬───────┘    └──────────────┘    └─────┬──────┘  │  │
│  │         │                   │                   │                                      │         │  │
│  └─────────┼───────────────────┼───────────────────┼──────────────────────────────────────┼─────────┘  │
│            │ Read              │ Write Model       │ Write Metrics                        │ Write      │
│            ▼                   ▼                   ▼                                      ▼            │
│  ┌────────────────┐  ┌────────────────┐  ┌────────────────┐                     ┌────────────────┐     │
│  │ BigQuery       │  │ Cloud Storage  │  │ Vertex ML      │                     │ Vertex Model   │     │
│  │ (Source Data)  │  │ (Artifacts)    │  │ Metadata       │                     │ Registry       │     │
│  └────────────────┘  └────────────────┘  └────────────────┘                     └────────────────┘     │
└────────────────────────────────────────────────────────────────────────────────────────────────────────┘
```

## When to Use

✅ **Use this architecture when:**
- You need to retrain models on a schedule (e.g., weekly) or trigger (e.g., new data)
- You have complex workflows with multiple steps (Data Prep, Training, Evaluation, Deployment)
- You work in a regulated industry requiring strict lineage and auditability
- You need to experiment with different hyperparameters and track results systematically
- You are a team of >1 data scientists collaborating on the same model

❌ **Do NOT use this architecture when:**
- **Exploration**: You are in the early "messy" phase of data exploration (use Vertex Workbench)
- **Simple Script**: You have a tiny model that trains in seconds (a simple Python script is faster)
- **Ad-hoc**: You only need to train a model once and never again

## Implementation Details

### Terraform Resources

- **VPC**: Private network with Cloud NAT
- **Artifact Registry**: Docker repository for pipeline components
- **GCS Buckets**: Pipeline artifacts, models, and training data
- **BigQuery**: Training and test datasets
- **KMS**: Customer Managed Encryption Keys
- **IAM**: Service accounts for pipeline, training, and Cloud Build

### Security Features

- **Encryption**: All data at rest encrypted with CMEK (KMS)
- **Private Connectivity**: VPC with Private Google Access
- **IAM**: Granular service account permissions
- **Container Scanning**: Artifact Registry scans images for vulnerabilities
- **Audit Logging**: Enabled for all pipeline executions

### Networking Model

- **VPC**: Custom VPC with single subnet
- **Private IP**: Training jobs use private IPs only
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
   cd terraform/03-batch-training-pipeline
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

The `app/` directory contains a Python script to create and submit a simple training pipeline.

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
  --dataset-id $(terraform output -raw bq_dataset_training_id) \
  --pipeline-root gs://$(terraform output -raw bucket_pipeline_name)/pipeline_root \
  --service-account $(terraform output -raw pipeline_service_account_email) \
  --num-train-samples 1000 \
  --num-test-samples 200
```

### What the Test Does

1. **Generates** 1000 training samples and 200 test samples
2. **Uploads** data to BigQuery tables
3. **Compiles** a Vertex AI Pipeline with KFP v2
4. **Submits** the pipeline for execution
5. **Monitors** pipeline progress (view in console)

## Cost Estimation

### Monthly Cost (Typical Dev Environment)

| Service | Usage | Cost |
|---------|-------|------|
| **Vertex AI Pipelines** | 10 runs/month | ~$5 |
| **Vertex AI Training** | 10 hours/month (n1-standard-4) | ~$20 |
| **Vertex AI Training (GPU)** | 5 hours/month (T4) | ~$15 |
| **BigQuery** | 50 GB storage, 25 GB queries | ~$6 |
| **GCS** | 100 GB Standard | ~$2 |
| **Artifact Registry** | 10 GB storage | ~$1 |
| **VPC** | Cloud NAT | ~$30 |
| **KMS** | 5 keys, 5K operations | ~$1 |
| **Total** | | **~$80/month** |

### Production Cost Optimization

- Enable **Pipeline Caching** to skip unchanged steps
- Use **Spot/Preemptible VMs** for training (70% savings)
- **Right-size** machine types per step
- Use **Committed Use Discounts** for steady-state workloads

## Security Considerations

### Data Protection

- **CMEK**: All data encrypted with customer-managed keys
- **VPC-SC**: (Optional) Add VPC Service Controls perimeter
- **Secret Manager**: Store API keys and credentials securely
- **Audit Logs**: Enable data access logs for compliance

### Access Control

- **Service Accounts**: Separate SAs for pipeline, training, Cloud Build
- **Least Privilege**: Minimal IAM permissions per service
- **Container Scanning**: Automatic vulnerability scanning in Artifact Registry

### Network Security

- **Private IP**: Training jobs have no public IPs
- **Cloud NAT**: Controlled internet egress
- **Firewall Rules**: Internal communication only

## Open Source Alternatives

### Kubeflow Pipelines (Self-Hosted)
- **Description**: Open source ML workflow orchestration
- **Pros**: Full control, cloud-agnostic
- **Cons**: Requires Kubernetes cluster management
- **GCP Alternative**: Vertex AI Pipelines (managed KFP)

### Apache Airflow / Cloud Composer
- **Description**: General workflow orchestration
- **Pros**: Great for ETL, mature ecosystem
- **Cons**: Passing large ML artifacts is clunky, no native ML visualization
- **GCP Alternative**: Use Airflow for ETL, Vertex Pipelines for ML

### MLflow
- **Description**: ML lifecycle management
- **Pros**: Experiment tracking, model registry
- **Cons**: No native orchestration, requires separate workflow engine
- **GCP Alternative**: Vertex AI Experiments + Pipelines

### ZenML
- **Description**: MLOps framework
- **Pros**: Cloud-agnostic, integrates with many tools
- **Cons**: Additional abstraction layer
- **GCP Alternative**: Vertex AI Pipelines

## Troubleshooting

### Terraform Errors

**Error**: `Error creating Artifact Registry: API not enabled`
- **Solution**: Enable Artifact Registry API: `gcloud services enable artifactregistry.googleapis.com`

**Error**: `Error creating KMS KeyRing: Permission denied`
- **Solution**: Ensure you have `roles/cloudkms.admin`

### Application Errors

**Error**: `google.auth.exceptions.DefaultCredentialsError`
- **Solution**: Run `gcloud auth application-default login`

**Error**: `Pipeline compilation failed`
- **Solution**: Ensure KFP version is 2.x: `pip install kfp==2.4.0`

**Error**: `Pipeline submission failed: Permission denied`
- **Solution**: Ensure service account has `roles/aiplatform.user`

## Clean Up

To destroy all resources:

```bash
terraform destroy
```

**Warning**: This will delete all pipeline artifacts and models. Ensure you have backups if needed.

## Next Steps

1. **Build Custom Components**: Create Docker images for your training code
2. **Set Up CI/CD**: Configure Cloud Build triggers for automated deployments
3. **Enable Caching**: Set `enable_caching=True` in pipeline definition
4. **Add Hyperparameter Tuning**: Use Vertex AI Vizier for optimization
5. **Implement Model Registry**: Register successful models automatically

## Additional Resources

- [Vertex AI Pipelines Documentation](https://cloud.google.com/vertex-ai/docs/pipelines)
- [Kubeflow Pipelines v2](https://www.kubeflow.org/docs/components/pipelines/)
- [ML Metadata](https://cloud.google.com/vertex-ai/docs/ml-metadata)
- [Pipeline Best Practices](https://cloud.google.com/architecture/mlops-continuous-delivery-and-automation-pipelines-in-machine-learning)

---

<div align="center">

### 🌟 Star this repository if you find it helpful!

Made with ❤️ by [Jaydeep Gohel](https://jaydeepgohel.com)

</div>
