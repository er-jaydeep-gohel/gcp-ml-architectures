# Model Registry & Governance Platform

This directory contains the Terraform implementation and sample application for the **Model Registry & Governance Platform Architecture**.

## Architecture Overview

A centralized **Model Governance architecture** using **Vertex AI Model Registry** and **Dataplex** to manage the complete lifecycle of ML models from experimentation to retirement. This architecture ensures every model is traceable, approved, versioned, and compliant with enterprise policies before deployment to production.

### High-Level Diagram

```
┌────────────────────────────────────────────────────────────────────────────────────────────────────────┐
│                                          MODEL DEVELOPMENT                                             │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Vertex AI Training Pipeline                                                                     │  │
│  │                                                                                                  │  │
│  │  ┌────────────┐    ┌────────────┐    ┌────────────┐    ┌────────────┐    ┌────────────┐        │  │
│  │  │ Data Prep  │───►│ Training   │───►│ Evaluation │───►│ Validation │───►│ Register   │        │  │
│  │  └────────────┘    └────────────┘    └────────────┘    └────────────┘    └─────┬──────┘        │  │
│  │                                                                                  │               │  │
│  │  Checks:                                                                        │               │  │
│  │  • Accuracy > 0.85                                                              │               │  │
│  │  • Bias metrics pass                                                            │               │  │
│  │  • Explainability report generated                                              │               │  │
│  └──────────────────────────────────────────────────────────────────────────────────┼───────────────┘  │
│                                                                                     │ Register          │
└─────────────────────────────────────────────────────────────────────────────────────┼───────────────────┘
                                                                                      │
┌─────────────────────────────────────────────────────────────────────────────────────▼───────────────────┐
│                                    VERTEX AI MODEL REGISTRY                                            │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Model: "fraud-detector"                                                                         │  │
│  │                                                                                                  │  │
│  │  ┌────────────────────────────────────────────────────────────────────────────────────────────┐  │  │
│  │  │ Version History                                                                            │  │  │
│  │  │                                                                                            │  │  │
│  │  │  v1.0.0  [PRODUCTION]   Deployed: 2024-01-15  Accuracy: 0.87  Traffic: 100%              │  │  │
│  │  │  v1.1.0  [STAGING]      Deployed: 2024-02-01  Accuracy: 0.89  Traffic: 0%                │  │  │
│  │  │  v2.0.0  [CANDIDATE]    Registered: 2024-02-10  Accuracy: 0.91  (Awaiting Approval)      │  │  │
│  │  │  v0.9.0  [ARCHIVED]     Retired: 2024-01-10  Accuracy: 0.85                               │  │  │
│  │  └────────────────────────────────────────────────────────────────────────────────────────────┘  │  │
│  │                                                                                                  │  │
│  │  Metadata:                                                                                       │  │
│  │  • Framework: TensorFlow 2.15                                                                   │  │
│  │  • Training Dataset: bq://project.dataset.fraud_train_2024_02                                   │  │
│  │  • Git Commit: abc123def                                                                        │  │
│  │  • Owner: team-fraud@company.com                                                                │  │
│  │  • Labels: {env: prod, domain: fraud, pii: false}                                               │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Lineage (Vertex ML Metadata)                                                                   │  │
│  │                                                                                                  │  │
│  │  Dataset (fraud_train_2024_02) ──► Training Job (job-123) ──► Model (v2.0.0)                    │  │
│  │                                                                                                  │  │
│  │  • Training Code: gs://bucket/code/train_v2.py                                                  │  │
│  │  • Hyperparameters: {lr: 0.001, epochs: 50}                                                     │  │
│  │  • Metrics: {accuracy: 0.91, auc: 0.94}                                                         │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────────────────────────────────────────────┘
                                          │
┌─────────────────────────────────────────▼───────────────────────────────────────────────────────────────┐
│                                    GOVERNANCE & APPROVAL                                               │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Automated Quality Gates                                                                        │  │
│  │                                                                                                  │  │
│  │  ┌────────────────┐    ┌────────────────┐    ┌────────────────┐    ┌────────────────┐          │  │
│  │  │ 1. Performance │───►│ 2. Bias Check  │───►│ 3. Explain-    │───►│ 4. Security    │          │  │
│  │  │ (Accuracy>0.85)│    │ (Fairness)     │    │    ability     │    │ (Vuln Scan)    │          │  │
│  │  └────────┬───────┘    └────────┬───────┘    └────────┬───────┘    └────────┬───────┘          │  │
│  │           │ PASS               │ PASS               │ PASS               │ PASS               │  │
│  │           ▼                    ▼                    ▼                    ▼                    │  │
│  │  ┌────────────────────────────────────────────────────────────────────────────────────────────┐  │  │
│  │  │  Manual Approval (Optional)                                                                │  │  │
│  │  │  • Data Science Manager reviews metrics                                                    │  │  │
│  │  │  • Approves promotion to STAGING → PRODUCTION                                              │  │  │
│  │  └────────────────────────────────────────────────────────────────────────────────────────────┘  │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────────────────────────────────────────────┘
                                          │
┌─────────────────────────────────────────▼───────────────────────────────────────────────────────────────┐
│                                    DEPLOYMENT                                                          │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Vertex AI Endpoints                                                                             │  │
│  │                                                                                                  │  │
│  │  ┌────────────────────────────┐         ┌────────────────────────────┐                          │  │
│  │  │  Staging Endpoint          │         │  Production Endpoint       │                          │  │
│  │  │  • Model: v1.1.0 (100%)    │         │  • Model: v1.0.0 (90%)     │                          │  │
│  │  │  • Traffic: Internal only  │         │  • Model: v1.1.0 (10%)     │                          │  │
│  │  └────────────────────────────┘         │  • Traffic: Public         │                          │  │
│  │                                         └────────────────────────────┘                          │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────────────────────────────────────────────┘
```

## When to Use

✅ **Use this architecture when:**
- You have **multiple teams** deploying models (need centralized governance)
- You operate in a **regulated industry** (finance, healthcare) requiring audit trails
- You need **approval workflows** (data science manager must approve before production)
- You need to **track model lineage** for compliance (GDPR, SOC 2)
- You have **multiple environments** (dev, staging, production) requiring promotion workflows

❌ **Do NOT use this architecture when:**
- You are a **single data scientist** with one model (overhead not justified)
- You are in **early R&D** phase (premature governance slows experimentation)

## Implementation Details

### Terraform Resources

- **Cloud Storage**: Buckets for models, metadata, and build artifacts
- **BigQuery**: Datasets and tables for model registry, versions, deployments, and lineage
- **Dataplex**: Lake and zone for data governance
- **Pub/Sub**: Topics for model events and approval workflows
- **KMS**: Customer-managed encryption keys
- **IAM**: Least-privilege service accounts for registry and deployment
- **Monitoring**: Dashboards, alerts, and logging

### Security Features

- **Access Control**: IAM roles control who can register, approve, and deploy models
- **Audit Logs**: Every model registration, promotion, and deployment is logged
- **Encryption**: All data at rest encrypted with customer-managed KMS keys
- **Separation of Duties**: Data Scientists can register models, but only DevOps can deploy to production

### Networking Model

- **Private Access**: All service-to-service communication uses private networking
- **Encryption in Transit**: All data encrypted in transit using TLS
- **VPC Service Controls**: Optional perimeter for enhanced security

## How to Deploy

### Prerequisites

1. GCP Project with billing enabled
2. Required APIs enabled:
   - Vertex AI API
   - Cloud Storage API
   - BigQuery API
   - Pub/Sub API
   - Dataplex API
   - Cloud KMS API

3. Terraform >= 1.5.0 installed

### Deployment Steps

1. **Initialize Terraform**:
   ```bash
   cd terraform/10-model-registry-governance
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

2. **Run the Test App**:
   ```bash
   python main.py \
     --project-id YOUR_PROJECT_ID \
     --region us-central1 \
     --dataset-id DATASET_ID \
     --models-bucket MODELS_BUCKET \
     --events-topic EVENTS_TOPIC
   ```

### What the Test App Does

1. **Registers Model**: Creates test model in Vertex AI Model Registry
2. **Records Metadata**: Inserts model metadata into BigQuery
3. **Publishes Events**: Sends model events to Pub/Sub
4. **Validates Registry**: Queries BigQuery to verify model registration
5. **Promotes Model**: Updates model status from CANDIDATE to STAGING

## Cost Estimation

### Monthly Costs (100 models, 1000 versions)

| Service | Usage | Estimated Cost |
|---------|-------|----------------|
| Cloud Storage | 500GB models + metadata | $10/month |
| BigQuery Storage | 10GB | $0.20/month |
| BigQuery Queries | 50GB processed | $0.25/month |
| Pub/Sub | 100K messages/day | $4/month |
| Dataplex | 1 lake, 1 zone | $10/month |
| Cloud KMS | 1 key | $1/month |
| **Total** | | **~$25/month** |

### Cost Optimization Tips

- **Lifecycle Policies**: Automatically move old model artifacts to Archive storage after 90 days
- **Deduplication**: If two models have identical artifacts, store only one copy
- **Query Optimization**: Use partitioned and clustered tables in BigQuery
- **Event Batching**: Batch Pub/Sub messages to reduce costs

## Open Source Alternatives

### MLflow
- **Description**: Open-source ML lifecycle platform
- **Pros**: Model registry, experiment tracking, deployment
- **Cons**: Requires managing MLflow server and database

### DVC (Data Version Control)
- **Description**: Git-like versioning for data and models
- **Pros**: Integrates with Git workflows
- **Cons**: No UI, no approval workflows

### Kubeflow Model Registry
- **Description**: Kubernetes-native model registry
- **Pros**: Cloud-agnostic, integrates with Kubeflow Pipelines
- **Cons**: Requires Kubernetes expertise and infrastructure

## Troubleshooting

### Common Issues

1. **Model registration fails**
   - Check Vertex AI service account permissions
   - Verify model artifacts exist in GCS
   - Review Cloud Audit Logs for errors

2. **Metadata not appearing in BigQuery**
   - Verify BigQuery dataset and tables exist
   - Check service account permissions
   - Review BigQuery streaming insert quotas

3. **Events not published to Pub/Sub**
   - Verify Pub/Sub topic exists
   - Check service account permissions
   - Review Pub/Sub quotas

4. **Lineage tracking not working**
   - Ensure Vertex ML Metadata is enabled
   - Use Vertex AI Pipelines for automatic lineage capture
   - Verify metadata context exists

## Monitoring & Observability

### Key Metrics to Monitor

- **Model Count**: Total number of registered models
- **Version Count**: Number of versions per model
- **Registration Rate**: Models registered per day
- **Deployment Status**: How many models are in PRODUCTION vs STAGING
- **Approval Time**: Time from registration to production deployment

### Dashboards

Access the monitoring dashboard:
```
https://console.cloud.google.com/monitoring/dashboards
```

### Logs

View model registry logs:
```bash
gcloud logging read "resource.type=aiplatform.googleapis.com/Model" --limit 50
```

## Security Considerations

### Access Control
- **IAM Roles**: Minimal permissions for registry and deployment service accounts
- **Separation of Duties**: Data Scientists can register models, but only DevOps can deploy to production
- **Audit Logs**: Every model registration, promotion, and deployment is logged

### Data Protection
- All data encrypted at rest with CMEK
- All data encrypted in transit using TLS
- Model artifacts stored in private GCS buckets

### Compliance
- **Audit Trail**: Complete history of who trained, approved, and deployed each model
- **Right to Explanation**: Explainability reports attached to each model version
- **Data Lineage**: Track which datasets were used to train each model

## Architecture Comparison

| Category | Description |
|----------|-------------|
| **Architecture Name** | Model Registry & Governance Platform |
| **GCP Services Used** | Vertex AI Model Registry, ML Metadata, Dataplex, Cloud Build |
| **Flow Summary** | Train → Register → Quality Gates → Approve → Deploy |
| **ML Lifecycle Stage** | Model Management & Governance |
| **Advantages** | Centralized, automated lineage, compliance, rollback |
| **Disadvantages** | Overhead for small teams, learning curve |
| **Scalability** | Thousands of models, millions of versions |
| **Security Controls** | IAM, Audit Logs, Model Signing (future) |
| **Cost Strategy** | Lifecycle policies, deduplication |
| **Best Use Cases** | Regulated industries, multi-team organizations, compliance |

## Best Practices

✅ **Always Register Models**: Never deploy from GCS buckets directly
✅ **Use Semantic Versioning**: v1.0.0, v1.1.0, v2.0.0
✅ **Tag Everything**: Use labels for organization (env, owner, domain)
✅ **Automate Registration**: Use CI/CD pipelines, not manual uploads
✅ **Implement Quality Gates**: Automated checks before promotion
✅ **Track Lineage**: Use Vertex Pipelines for automatic lineage capture
✅ **Monitor Registry Health**: Track registration rate and approval time

## Next Steps

1. Deploy the infrastructure using Terraform
2. Integrate with your CI/CD pipeline
3. Set up approval workflows
4. Configure quality gates
5. Train a model and register it
6. Promote model through environments
7. Monitor registry metrics

## Support

For issues or questions:
- Check Cloud Logging for detailed error messages
- Review Vertex AI Model Registry documentation
- Consult Dataplex documentation for data governance
- Open an issue in the repository

---

<div align="center">

### 🌟 Star this repository if you find it helpful!

Made with ❤️ by [Jaydeep Gohel](https://jaydeepgohel.com)

</div>
