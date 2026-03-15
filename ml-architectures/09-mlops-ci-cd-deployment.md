# 09. MLOps: CI/CD & Automated Deployment Architecture

## Summary

A comprehensive **MLOps architecture** using **Cloud Build**, **GitHub Actions**, and **Vertex AI** to automate the end-to-end machine learning lifecycle. This architecture implements Continuous Integration (CI), Continuous Training (CT), and Continuous Deployment (CD) to ensure reproducible, reliable, and auditable ML deployments with high velocity and quality.

---

## Intent / Problem

**Problem**: Organizations struggle with:
- Manual, error-prone deployment processes
- "It works on my machine" issues
- Lack of reproducibility in model training
- Difficulty tracking model lineage and history
- Slow time-to-market for model updates
- Inconsistent environments between dev, test, and prod
- Lack of governance and approval gates
- No automated testing for models and code

**Intent**: Provide an automated MLOps platform that:
- Automates the entire ML lifecycle (code → model → deployment)
- Ensures reproducibility with versioned code, data, and environments
- Enforces quality gates with automated testing
- Accelerates time-to-market with CI/CD pipelines
- Provides complete lineage and auditability
- Manages environments consistently (Infrastructure as Code)
- Enables safe deployments with approval workflows

---

## When to Use

✅ **Use this architecture when:**
- You need to deploy models to production frequently
- Multiple data scientists working on the same project
- Reproducibility and auditability are critical (regulated industries)
- You need to standardize ML workflows across teams
- Automated testing and validation are required
- You want to implement "Shift Left" for ML quality
- Infrastructure needs to be managed as code
- You need approval gates for production deployments

❌ **Do NOT use this architecture when:**
- One-off exploratory analysis (use notebooks)
- Single data scientist working on a prototype
- No production requirements
- Learning/experimentation phase only
- Cost of automation outweighs benefits (very small projects)
- No existing DevOps culture or infrastructure

---

## Google Cloud Architecture Framework Mapping

### Operational Excellence ✅
- **Automated pipelines**: CI/CD/CT pipelines for code and models
- **Infrastructure as Code**: Terraform for environment provisioning
- **Version control**: Git for code, Vertex AI for models and data
- **Automated testing**: Unit, integration, and load tests
- **Release management**: Staged deployments (Dev → QA → Prod)

### Security ✅
- **Service accounts**: Secure connections between Cloud Build and GCP
- **Workload Identity**: Identity-based access for build agents
- **Secret management**: Secret Manager for secrets (no hardcoded credentials)
- **Branch policies**: Code review and build validation required
- **Container scanning**: Scan images for vulnerabilities in Artifact Registry

### Reliability ✅
- **Immutable artifacts**: Docker images and model versions are immutable
- **Rollback capability**: Quickly revert to previous stable version
- **Environment consistency**: Same container used in all environments
- **Automated recovery**: Redeploy infrastructure if drift occurs
- **SLA**: Depends on Cloud Build/GitHub and Vertex AI availability

### Cost Optimization ✅
- **Ephemeral agents**: Build agents run only when needed
- **Resource cleanup**: Delete temporary test environments automatically
- **Right-sized compute**: Use appropriate compute for training/inference
- **Shared resources**: Share compute clusters across pipelines

### Performance Efficiency ✅
- **Parallel execution**: Run tests and builds in parallel
- **Caching**: Cache dependencies to speed up builds
- **Distributed training**: Launch multi-node training from pipelines
- **Optimized containers**: Minimal base images for faster deployment

---

## Vertex AI Best Practices Mapping

✅ **CI/CD/CT**: Automate code, training, and deployment  
✅ **Reproducibility**: Version everything (code, data, model, env)  
✅ **Testing**: Automated unit, integration, and model tests  
✅ **IaC**: Manage infrastructure as code  
✅ **Governance**: Approval gates and audit trails  

---

## GCP Services Used

| Service | Purpose | Configuration |
|---------|---------|---------------|
| **Cloud Build / GitHub Actions** | Source control and orchestration | Triggers, Pipelines, Workflows |
| **Vertex AI** | ML platform | Model Registry, Training, Endpoints |
| **Artifact Registry** | Docker image storage | Vulnerability scanning, immutability |
| **Secret Manager** | Secret management | Secrets, API keys |
| **Cloud Monitoring** | Monitoring and observability | Metrics, Logs, Traces |
| **Cloud Storage** | Artifact storage | Build artifacts, logs, data |
| **Cloud Deploy** | Deployment orchestration | Progressive delivery |

---

## Architecture Diagram (ASCII)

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

---

## Detailed Flow Explanation

### Phase 1: Continuous Integration (CI)
1. **Code Commit**: Developer pushes code to feature branch.
2. **PR Creation**: Pull Request created targeting `main` branch.
3. **Build Validation**: CI pipeline triggers automatically.
   - **Linting**: Checks code style and quality.
   - **Unit Tests**: Runs tests for data processing and model logic.
   - **Security Scan**: Scans dependencies for vulnerabilities.
4. **Merge**: If all checks pass and code is reviewed, PR is merged.

### Phase 2: Continuous Training (CT)
1. **Trigger**: Merge to `main` triggers CT pipeline.
2. **Environment Setup**: Build/Get Docker image for training.
3. **Pipeline Execution**: Submit Vertex AI Pipeline job.
   - **Data Prep**: Fetch latest data from Feature Store/BigQuery.
   - **Train**: Train model on Compute Cluster.
   - **Evaluate**: Calculate metrics (AUC, RMSE) on test set.
4. **Model Registration**:
   - Compare new model metrics with current production model.
   - If better, register new model version in Model Registry.
   - Tag model with metadata (commit hash, dataset version, metrics).

### Phase 3: Continuous Deployment (CD) - Staging
1. **Trigger**: New model registration triggers CD pipeline.
2. **Infrastructure**: Provision/Update Staging infrastructure using Terraform.
3. **Deployment**: Deploy model to Staging Vertex AI Endpoint.
4. **Testing**:
   - **Integration Tests**: Verify API contract and response format.
   - **Load Tests**: Simulate traffic to verify latency and throughput.
   - **Fairness/Bias Checks**: Run responsible AI checks.

### Phase 4: Continuous Deployment (CD) - Production
1. **Approval**: Manual approval required to proceed to Production.
2. **Infrastructure**: Provision/Update Production infrastructure.
3. **Blue-Green Deployment**:
   - Deploy new model to "Blue" deployment (0% traffic).
   - Test "Blue" deployment with mirror traffic or synthetic requests.
   - Gradually shift traffic (10% → 50% → 100%) to "Blue".
   - If error rate spikes, auto-rollback to "Green".
4. **Cleanup**: Delete old deployment after stabilization period.

---

## Security Design

### Pipeline Security
- **Service Accounts**: Use Workload Identity Federation for GitHub Actions.
- **Build Agents**: Use private pools in VPC for private access.
- **Secret Management**: Fetch secrets from Secret Manager at runtime.
- **Artifact Signing**: Sign container images and models (Binary Authorization).

### Infrastructure Security
- **IAM**: Minimal permissions for build agents (Principle of Least Privilege).
- **Network Isolation**: Build agents and ML resources in VPC.
- **Policy Enforcement**: Organization Policy prevents non-compliant resource creation.

---

## Data Governance & Lineage

### End-to-End Traceability
- **Code**: Git commit hash linked to pipeline run.
- **Data**: Dataset version ID linked to training run.
- **Model**: Model version linked to training run and code.
- **Deployment**: Deployment linked to model version and pipeline ID.
- **Audit**: Who approved the deployment and when.

### Artifact Management
- **Model Registry**: Central repository for all model versions.
- **Artifact Registry**: Versioned, immutable container images.
- **Pipeline Runs**: History of all training and deployment runs in Vertex AI.

---

## Model Governance

### Quality Gates
- **Metric Thresholds**: Model must exceed baseline accuracy.
- **Latency Thresholds**: Inference must be faster than X ms.
- **Bias Checks**: Model must pass fairness tests for protected groups.
- **Security Scan**: Model container must have no critical vulnerabilities.

### Approval Workflows
- **Peer Review**: Code changes require approval.
- **Release Approval**: Production deployment requires Lead/Manager approval.
- **Change Management**: Integration with ServiceNow/Jira for change tracking.

---

## Monitoring & Observability

### Pipeline Metrics
- **Build Success Rate**: Percentage of successful builds.
- **Deployment Frequency**: How often models are deployed.
- **Lead Time**: Time from code commit to production deployment.
- **Mean Time to Recovery (MTTR)**: Time to fix a failed pipeline/deployment.

### Operational Metrics
- **Endpoint Health**: Availability, Latency, Error Rate.
- **Drift Detection**: Data drift and concept drift alerts.
- **Resource Usage**: Compute cost and utilization.

---

## Scalability & Cost

### Pipeline Scalability
- **Parallel Jobs**: Run independent steps (e.g., training different models) in parallel.
- **Build Pools**: Scale build agents based on queue depth.
- **Distributed Training**: Scale training across multi-node clusters.

### Deployment Scalability
- **Auto-scaling**: Production endpoints auto-scale based on traffic.
- **Multi-region**: Deploy to multiple regions for high availability.

### Cost Optimization
- **Ephemeral Environments**: Spin up Staging env only for testing, then destroy.
- **Spot Instances**: Use Spot VMs for training pipelines (checkpointing required).
- **Agent Sizing**: Use appropriate VM size for build agents.
- **Artifact Retention**: Set retention policies for build artifacts and logs.
- **Image Cleanup**: Automatically delete old/unused container images.

---

## Compliance & Reliability

### Regulatory Compliance
- **Audit Trails**: Full history of who did what, when, and why via Cloud Audit Logs.
- **Separation of Duties**: Developers cannot deploy directly to production.
- **Validation Reports**: Automatically generate validation reports for each release.

### Pipeline Reliability
- **Retry Logic**: Automatic retries for transient failures in pipeline steps.
- **Timeout Settings**: Prevent hung jobs from consuming resources.
- **Private Pools**: Redundant build pools to avoid outages.

### Deployment Reliability
- **Blue-Green**: Zero-downtime deployments and instant rollback.
- **Canary**: Test with small traffic % before full rollout.
- **Multi-Region**: Deploy to multiple regions for DR.

---

## Failure Modes & Mitigations

| Failure Mode | Impact | Probability | Mitigation |
|--------------|--------|-------------|------------|
| Bad Code Commit | Build fails | High | Unit tests, Linting, PR validation |
| Model Regression | Poor performance | Medium | Evaluation step, Metric thresholds |
| Deployment Failure | Service down | Low | Blue-Green deployment, Auto-rollback |
| Secret Expiry | Pipeline fails | Low | Secret Manager rotation, Alerting |
| Dependency Vulnerability | Security risk | Medium | Container scanning, Dependabot |

---

## Testing Strategy

### Code Tests
- **Unit Tests**: Test individual functions (data cleaning, feature eng).
- **Linting**: Enforce coding standards (PEP8).

### Model Tests
- **Training Tests**: Verify loss decreases, model converges.
- **Evaluation**: Verify metrics on holdout set.
- **Bias/Fairness**: Check performance across subgroups.

### System Tests
- **Integration Tests**: Verify API endpoints, authentication.
- **Load Tests**: Verify latency and throughput under load.
- **Smoke Tests**: Quick check after deployment to verify health.

---

## Best Practices Checklist

- ✅ Use Infrastructure as Code (Terraform)
- ✅ Implement Blue-Green deployments for Production
- ✅ Enforce Pull Request policies (Reviews, CI checks)
- ✅ Use Service Accounts with Workload Identity for all authentication
- ✅ Store secrets in Secret Manager, never in code/pipelines
- ✅ Version all artifacts (Code, Data, Model, Environment)
- ✅ Implement automated testing at all stages
- ✅ Use linting and security scanning in CI
- ✅ Require manual approval for Production deployment
- ✅ Monitor pipeline health and metrics

---

## Alternatives & Tradeoffs

### Alternative 1: GitHub Actions vs Cloud Build
**Pros (GitHub)**: Closer to code, large community, simple YAML.
**Pros (Cloud Build)**: Native GCP integration, better for complex builds, VPC support.
**Tradeoff**: Choose based on existing ecosystem and enterprise requirements.

### Alternative 2: Vertex AI Pipelines vs Airflow/Kubeflow
**Pros (Vertex AI)**: Native integration, serverless, simple for ML.
**Pros (Airflow)**: General purpose, complex dependencies, multi-cloud.
**Tradeoff**: Vertex AI for pure ML workflows; Airflow for complex data engineering + ML.

### Alternative 3: Terraform vs gcloud/Python
**Pros (Terraform)**: Declarative, state management, large ecosystem.
**Pros (gcloud)**: Simpler for small projects, no state file.
**Tradeoff**: Terraform for production; gcloud for prototypes.

---

## Open Source Alternatives

### Jenkins
**Description**: Open source automation server.
**Pros**: Highly plugin-rich, flexible, free.
**Cons**: Maintenance heavy, complex UI, "plugin hell".
**Best For**: Teams with existing Jenkins expertise and infrastructure.

### GitLab CI/CD
**Description**: Integrated DevOps platform.
**Pros**: Single application, strong CI/CD, container registry included.
**Cons**: Self-managed requires maintenance (or use SaaS).
**Best For**: All-in-one DevOps platform preference.

### MLflow
**Description**: Open source platform for the machine learning lifecycle.
**Pros**: Experiment tracking, model registry, deployment.
**Cons**: Requires hosting/management.
**Best For**: Experiment tracking and model management across platforms.

### DVC (Data Version Control)
**Description**: Version control for data and models.
**Pros**: Git-like experience for data, storage agnostic.
**Cons**: Learning curve, additional tool in stack.
**Best For**: Data versioning without a managed feature store.

### Argo CD
**Description**: GitOps continuous delivery for Kubernetes.
**Pros**: Declarative, Git as source of truth.
**Cons**: Requires Kubernetes, complex setup.
**Best For**: Kubernetes-native deployments.

---

## Architecture Comparison Table

| Category | Description |
|----------|-------------|
| **Architecture Name** | MLOps: CI/CD & Automated Deployment |
| **GCP Services Used** | Cloud Build/GitHub, Vertex AI, Artifact Registry, Secret Manager, Cloud Monitoring |
| **Flow Summary** | Code → CI (Build/Test) → CT (Train/Register) → CD (Deploy Staging/Prod) |
| **ML Lifecycle Stage** | Full Lifecycle Orchestration (Ops) |
| **Advantages** | Speed, reliability, reproducibility, governance, auditability |
| **Disadvantages** | Initial setup complexity, requires DevOps skills, cultural shift |
| **Scalability** | Scales with agents and compute clusters; supports multiple teams |
| **Security Controls** | Service accounts, IAM, Workload Identity, Secret scanning, Approval gates |
| **Cost Strategy** | Ephemeral environments, spot instances, shared resources |
| **Best Use Cases** | Production ML, teams of data scientists, regulated industries |
| **Multi-region Options** | Deploy to multiple regions via CD pipelines |
| **Open Source Alternatives** | Jenkins, GitLab CI, MLflow, DVC, Argo CD |

---

<div align="center">

### 🌟 Star this repository if you find it helpful!

Made with ❤️ by [Jaydeep Gohel](https://jaydeepgohel.com)

</div>
