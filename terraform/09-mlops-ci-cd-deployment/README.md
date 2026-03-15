# MLOps: CI/CD & Automated Deployment - Terraform Implementation

This directory contains the complete Terraform implementation for the **GCP MLOps CI/CD & Automated Deployment Architecture** using Cloud Build, GitHub Actions, Vertex AI, and Workload Identity Federation.

## Architecture Overview

This architecture provides end-to-end automation for the machine learning lifecycle with Continuous Integration (CI), Continuous Training (CT), and Continuous Deployment (CD).

### High-Level Diagram

```
┌─────────────────────────────────────────────────────────────────────────────┐
│              DEVELOPMENT ENVIRONMENT (Local / Cloud Workstation)             │
│  ┌───────────────────────────────────────────────────────────────────────┐  │
│  │  Data Scientist / ML Engineer                                         │  │
│  │  • Writes Code (Python, R)                                            │  │
│  │  • Defines Infrastructure (Terraform)                                 │  │
│  │  • Creates Tests (Unit, Integration)                                  │  │
│  │  • Commits to Git Branch                                              │  │
│  └───────────────────────────────────────────────────────────────────────┘  │
└──────┬──────────────────────────────────────────────────────────────────────┘
       │ git push
       ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│              SOURCE CONTROL (GitHub / Cloud Source Repositories)             │
│  ┌───────────────────────────────────────────────────────────────────────┐  │
│  │  Branches: main, develop, feature/*                                   │  │
│  │  Policies: PR required, Build validation, Code review                 │  │
│  └───────────────────────────────────────────────────────────────────────┘  │
└──────┬──────────────────────────────────────────────────────────────────────┘
       │ Trigger CI Pipeline
       ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│              CONTINUOUS INTEGRATION (CI) PIPELINE                            │
│  ┌───────────────────────────────────────────────────────────────────────┐  │
│  │  1. Linting & Formatting (flake8, black)                              │  │
│  │  2. Unit Tests (pytest)                                               │  │
│  │  3. Security Scan (bandit, container scan)                            │  │
│  │  4. Build Docker Image (Environment)                                  │  │
│  │  5. Publish Artifacts (Code, IaC templates)                           │  │
│  └───────────────────────────────────────────────────────────────────────┘  │
└──────┬──────────────────────────────────────────────────────────────────────┘
       │ Trigger CT Pipeline (on main merge)
       ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│              CONTINUOUS TRAINING (CT) PIPELINE                               │
│  ┌───────────────────────────────────────────────────────────────────────┐  │
│  │  VERTEX AI PIPELINE                                                   │  │
│  │  ┌─────────────────────────────────────────────────────────────────┐  │  │
│  │  │  Step 1: Data Prep (Extract, Clean, Split)                      │  │  │
│  │  │  Step 2: Training (Distributed Training)                        │  │  │
│  │  │  Step 3: Evaluation (Compare metrics vs baseline)               │  │  │
│  │  │  Step 4: Registration (Register model if better)                │  │  │
│  │  └─────────────────────────────────────────────────────────────────┘  │  │
│  └───────────────────────────────────────────────────────────────────────┘  │
└──────┬──────────────────────────────────────────────────────────────────────┘
       │ Trigger CD Pipeline (if new model registered)
       ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│              CONTINUOUS DEPLOYMENT (CD) PIPELINE                             │
│  ┌───────────────────────────────────────────────────────────────────────┐  │
│  │  STAGE 1: STAGING / QA                                                │  │
│  │  1. Provision Infrastructure (IaC)                                    │  │
│  │  2. Deploy Model to Staging Endpoint                                  │  │
│  │  3. Run Integration Tests (API checks)                                │  │
│  │  4. Run Load Tests (Locust/JMeter)                                    │  │
│  │  5. Verify Performance & Latency                                      │  │
│  └───────────────────────────────────────────────────────────────────────┘  │
│       │                                                                     │
│       │ Manual Approval Gate (Release Manager)                              │
│       ▼                                                                     │
│  ┌───────────────────────────────────────────────────────────────────────┐  │
│  │  STAGE 2: PRODUCTION                                                  │  │
│  │  1. Provision Infrastructure (IaC)                                    │  │
│  │  2. Blue-Green Deployment                                             │  │
│  │     a. Deploy to Blue slot (new version)                              │  │
│  │     b. Validate Blue slot                                             │  │
│  │     c. Swap traffic (Green → Blue)                                    │  │
│  │     d. Monitor for errors                                             │  │
│  │  3. Post-deployment Smoke Tests                                       │  │
│  └───────────────────────────────────────────────────────────────────────┘  │
└────────────────────────────────┬────────────────────────────────────────────┘
                                 │
                                 │ Monitoring & Feedback
                                 ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│              MONITORING & OBSERVABILITY                                      │
│  ┌───────────────────────────────────────────────────────────────────────┐  │
│  │  • Model Performance (Accuracy, Drift)                                │  │
│  │  • System Health (Latency, Errors, CPU/RAM)                           │  │
│  │  • Business Metrics (Conversion, Revenue)                             │  │
│  │  • Alerting (PagerDuty, Email, Slack)                                 │  │
│  └───────────────────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────────────────┘
```

## When to Use

✅ **Use this architecture when:**
- You need to deploy models to production frequently
- Multiple data scientists working on the same project
- Reproducibility and auditability are critical (regulated industries)
- You need to standardize ML workflows across teams
- Automated testing and validation are required

❌ **Do NOT use this architecture when:**
- One-off exploratory analysis (use notebooks)
- Single data scientist working on a prototype
- No production requirements
- Cost of automation outweighs benefits (very small projects)

## Implementation Details

### Terraform Resources

- **VPC**: Private network with Cloud NAT and Private Service Access
- **Artifact Registry**: Docker repository for ML containers
- **GCS Buckets**: Artifacts, models, and staging storage
- **Secret Manager**: Secure storage for GitHub tokens
- **Workload Identity Federation**: Keyless authentication for GitHub Actions
- **KMS**: Customer Managed Encryption Keys
- **IAM**: Service accounts for Cloud Build, pipelines, and deployment

### Security Features

- **Workload Identity Federation**: No static credentials for GitHub Actions
- **Service Accounts**: Dedicated SAs with least-privilege IAM
- **Private Networking**: VPC with Private Service Access
- **CMEK**: All data encrypted with customer-managed keys
- **Secret Manager**: Centralized secret management
- **Immutable Tags**: Artifact Registry enforces immutable tags

### Networking Model

- **VPC**: Custom VPC with single subnet
- **Private Service Access**: For Vertex AI and other Google services
- **Cloud NAT**: Enables internet access for private resources
- **Private Google Access**: Enabled for accessing Google APIs

## How to Deploy

### Prerequisites

1. **GCP Project**: Create or use existing GCP project
2. **Enable Billing**: Ensure billing is enabled
3. **gcloud CLI**: Install and authenticate
4. **Terraform**: Install Terraform >= 1.5.0
5. **GitHub Repository**: (Optional) For Workload Identity Federation

### Deployment Steps

1. **Clone Repository**:
   ```bash
   cd terraform/09-mlops-ci-cd-deployment
   ```

2. **Configure Variables**:
   Create `terraform.tfvars`:
   ```hcl
   project_id  = "your-gcp-project-id"
   region      = "us-central1"
   github_repo_owner = "your-github-org"
   github_repo_name  = "your-ml-repo"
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

## Configuring GitHub Actions

### 1. Get Workload Identity Provider

```bash
terraform output workload_identity_provider
```

### 2. Configure GitHub Actions Workflow

Create `.github/workflows/ml-pipeline.yml`:

```yaml
name: ML Pipeline CI/CD

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

permissions:
  contents: read
  id-token: write

jobs:
  ci:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - id: 'auth'
        uses: 'google-github-actions/auth@v1'
        with:
          workload_identity_provider: 'projects/PROJECT_NUMBER/locations/global/workloadIdentityPools/POOL_ID/providers/PROVIDER_ID'
          service_account: 'SERVICE_ACCOUNT@PROJECT_ID.iam.gserviceaccount.com'
      
      - name: 'Set up Cloud SDK'
        uses: 'google-github-actions/setup-gcloud@v1'
      
      - name: 'Run tests'
        run: |
          python -m pytest tests/
      
      - name: 'Build and push Docker image'
        run: |
          gcloud builds submit --tag REGION-docker.pkg.dev/PROJECT_ID/REPO/image:$GITHUB_SHA
```

## Testing with Sample App

The `app/` directory contains a Python script to test the MLOps pipeline.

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
  --pipeline-root gs://$(terraform output -raw bucket_artifacts_name)/pipeline \
  --service-account $(terraform output -raw pipeline_service_account_email)
```

### What the Test Does

1. **Compiles** a Vertex AI Pipeline with training and evaluation steps
2. **Submits** the pipeline to Vertex AI
3. **Monitors** pipeline execution
4. **Demonstrates** model registration workflow

## Workflow

### CI Pipeline (Continuous Integration)
1. Developer pushes code to feature branch
2. PR triggers CI pipeline (linting, tests, security scan)
3. Build Docker image and push to Artifact Registry
4. Merge to main if all checks pass

### CT Pipeline (Continuous Training)
1. Merge to main triggers CT pipeline
2. Submit Vertex AI Pipeline for training
3. Evaluate model metrics vs. baseline
4. Register model if metrics improve

### CD Pipeline (Continuous Deployment)
1. New model registration triggers CD pipeline
2. Deploy to staging environment
3. Run integration and load tests
4. Manual approval gate
5. Blue-green deployment to production

## GCP Services Used

| Service | Purpose |
|---------|---------|
| **Cloud Build** | CI/CD orchestration |
| **Vertex AI** | ML training and deployment |
| **Artifact Registry** | Docker image storage |
| **Cloud Storage** | Artifact and model storage |
| **Secret Manager** | Secret management |
| **Workload Identity Federation** | Keyless GitHub authentication |
| **Cloud KMS** | Encryption key management |
| **VPC** | Private networking |

## Security Considerations

### Authentication
- **Workload Identity Federation**: No static keys for GitHub Actions
- **Service Accounts**: Dedicated SAs for each component
- **IAM**: Least-privilege permissions

### Data Protection
- **CMEK**: Customer-managed encryption keys
- **Private Networking**: All resources in VPC
- **Secret Manager**: Centralized secret storage

### Compliance
- **Audit Logs**: Full history of all operations
- **Immutable Artifacts**: Cannot modify published images
- **Approval Gates**: Manual approval for production

## Open Source Alternatives

### Jenkins
- **Pros**: Highly customizable, large plugin ecosystem
- **Cons**: Maintenance overhead, complex setup
- **GCP Alternative**: Cloud Build

### GitLab CI/CD
- **Pros**: All-in-one platform, strong CI/CD
- **Cons**: Self-hosted requires maintenance
- **GCP Alternative**: Cloud Build + GitHub Actions

### MLflow
- **Pros**: Experiment tracking, model registry
- **Cons**: Requires hosting/management
- **GCP Alternative**: Vertex AI Model Registry

### DVC
- **Pros**: Git-like data versioning
- **Cons**: Additional tool complexity
- **GCP Alternative**: Vertex AI Datasets

## Troubleshooting

### Terraform Errors

**Error**: `Error creating Workload Identity Pool: API not enabled`
- **Solution**: Enable IAM Credentials API: `gcloud services enable iamcredentials.googleapis.com`

**Error**: `Error creating Service Account: Permission denied`
- **Solution**: Ensure you have `roles/iam.serviceAccountAdmin`

### GitHub Actions Errors

**Error**: `Failed to generate Google Cloud access token`
- **Solution**: Verify Workload Identity Provider configuration and attribute mapping

**Error**: `Permission denied on Artifact Registry`
- **Solution**: Grant `roles/artifactregistry.writer` to GitHub Actions SA

## Clean Up

To destroy all resources:

```bash
terraform destroy
```

**Warning**: This will delete all pipelines, models, and artifacts. Ensure you have backups if needed.

## Next Steps

1. **Configure Cloud Build Triggers**: Set up automated triggers for CI/CD
2. **Create Pipeline Templates**: Define reusable pipeline templates
3. **Set Up Monitoring**: Create dashboards and alerts
4. **Implement Testing**: Add unit, integration, and load tests
5. **Document Workflows**: Create runbooks for common operations

## Additional Resources

- [Cloud Build Documentation](https://cloud.google.com/build/docs)
- [Vertex AI Pipelines](https://cloud.google.com/vertex-ai/docs/pipelines/introduction)
- [Workload Identity Federation](https://cloud.google.com/iam/docs/workload-identity-federation)
- [GitHub Actions with GCP](https://github.com/google-github-actions)
- [MLOps Best Practices](https://cloud.google.com/architecture/mlops-continuous-delivery-and-automation-pipelines-in-machine-learning)

---

<div align="center">

### 🌟 Star this repository if you find it helpful!

Made with ❤️ by [Jaydeep Gohel](https://jaydeepgohel.com)

</div>
