# 10. Model Registry & Governance Platform

## Summary

A centralized **Model Governance architecture** using **Vertex AI Model Registry** and **Dataplex** to manage the complete lifecycle of ML models from experimentation to retirement. This architecture ensures every model is traceable, approved, versioned, and compliant with enterprise policies before deployment to production.

---

## Intent / Problem

**Problem**: Without centralized model management, organizations face chaos:
*   **Shadow Models**: Data scientists deploy models directly to production without review.
*   **No Lineage**: Impossible to trace which data and code produced a deployed model.
*   **Compliance Violations**: Models deployed without bias checks or explainability.
*   **Version Confusion**: Multiple versions of the same model in production with no tracking.
*   **No Rollback**: When a model fails, there's no record of the previous "good" version.

**Intent**: Build a governance platform that:
*   **Centralizes Models**: Single source of truth for all model versions.
*   **Enforces Gates**: Automated checks (bias, explainability, performance) before promotion.
*   **Tracks Lineage**: Complete audit trail from data to deployed model.
*   **Enables Rollback**: Instant rollback to previous versions.

---

## When to Use

✅ **Use this architecture when:**
*   You have **multiple teams** deploying models (need centralized governance).
*   You operate in a **regulated industry** (finance, healthcare) requiring audit trails.
*   You need **approval workflows** (data science manager must approve before production).
*   You need to **track model lineage** for compliance (GDPR, SOC 2).
*   You have **multiple environments** (dev, staging, production) requiring promotion workflows.

❌ **Do NOT use this architecture when:**
*   You are a **single data scientist** with one model (overhead not justified).
*   You are in **early R&D** phase (premature governance slows experimentation).

---

## Google Cloud Architecture Framework Mapping

### Operational Excellence ✅
*   **Centralized Registry**: Single source of truth for all models.
*   **Automated Workflows**: CI/CD pipelines automatically register and promote models.
*   **Metadata Tracking**: Automatic capture of training metrics, hyperparameters, and lineage.

### Security ✅
*   **Access Control**: IAM roles control who can register, approve, and deploy models.
*   **Audit Logs**: Every model registration, promotion, and deployment is logged.
*   **Model Signing**: (Future) Cryptographic signatures to prevent tampering.

### Reliability ✅
*   **Versioning**: Immutable model versions (never overwrite a version).
*   **Rollback**: Instant rollback to previous version by updating endpoint traffic split.
*   **Staging**: Test models in staging environment before production.

### Cost Optimization ✅
*   **Deduplication**: Avoid storing duplicate model artifacts.
*   **Lifecycle Policies**: Automatically archive old model versions to cheaper storage.

### Performance Efficiency ✅
*   **Fast Lookups**: Query models by name, version, or metadata tags.

---

## Vertex AI Best Practices Mapping

✅ **Use Model Registry**: Always register models (never deploy from GCS buckets directly).
✅ **Tag Models**: Use labels (e.g., `env:prod`, `owner:team-a`) for organization.
✅ **Version Semantically**: Use semantic versioning (v1.0.0, v1.1.0, v2.0.0).
✅ **Automate Registration**: Register models from CI/CD pipelines, not manually.

---

## GCP Services Used

| Service | Purpose | Configuration |
| :--- | :--- | :--- |
| **Vertex AI Model Registry** | Model Catalog | Stores model metadata, versions, and artifacts. |
| **Vertex ML Metadata** | Lineage Tracking | Tracks relationships (Dataset → Training → Model). |
| **Dataplex** | Data Governance | Enforces policies on training data used for models. |
| **Cloud Build** | CI/CD | Automates model registration and promotion. |
| **Cloud Storage** | Artifact Storage | Stores model binaries (.pb, .pkl, .onnx). |
| **BigQuery** | Metadata Queries | Stores extended metadata for complex queries. |

---

## Architecture Diagram (ASCII)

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

---

## Detailed Flow Explanation

### Phase 1: Model Development & Registration
1.  **Training**: A Vertex AI Pipeline trains a model and produces artifacts (saved_model.pb).
2.  **Evaluation**: The pipeline evaluates the model on a test set (accuracy: 0.91).
3.  **Quality Gates**: The pipeline runs automated checks:
    *   **Performance**: Accuracy > 0.85? ✅ Pass.
    *   **Bias**: Fairness metrics (demographic parity) within acceptable range? ✅ Pass.
    *   **Explainability**: SHAP values generated? ✅ Pass.
4.  **Registration**: If all gates pass, the pipeline registers the model to the Vertex AI Model Registry:
    *   **Name**: `fraud-detector`.
    *   **Version**: `v2.0.0`.
    *   **Labels**: `{env: candidate, owner: team-fraud}`.
    *   **Metadata**: Training dataset URI, Git commit, hyperparameters.

### Phase 2: Lineage Tracking
1.  **Automatic Capture**: Vertex ML Metadata automatically records:
    *   **Input**: Dataset `fraud_train_2024_02`.
    *   **Execution**: Training Job `job-123`.
    *   **Output**: Model `v2.0.0`.
2.  **Query**: Data Scientists can query: "Which dataset was used to train v2.0.0?" → Answer: `fraud_train_2024_02`.

### Phase 3: Governance & Approval
1.  **Automated Gates**: The model is in `CANDIDATE` state. A Cloud Build pipeline runs additional checks:
    *   **Security Scan**: Scans the model container for vulnerabilities (using Artifact Registry scanning).
    *   **Compliance**: Verifies that the training data has the required governance tags in Dataplex.
2.  **Manual Approval** (Optional): A Data Science Manager reviews the metrics in a dashboard and clicks "Approve for Staging".
3.  **Promotion**: The model label is updated to `{env: staging}`.

### Phase 4: Deployment
1.  **Staging**: The model is deployed to a Staging Endpoint (internal traffic only).
2.  **Validation**: The team runs integration tests and monitors metrics for 24 hours.
3.  **Production Canary**: The model is deployed to the Production Endpoint with 10% traffic split.
4.  **Full Rollout**: If metrics are stable, traffic is increased to 100%.

### Phase 5: Monitoring & Rollback
1.  **Drift Detection**: Vertex AI Model Monitoring detects that prediction distribution has shifted.
2.  **Alert**: An alert is sent to the team.
3.  **Rollback**: The team updates the traffic split to 100% on v1.0.0 (instant rollback).

---

## Security Design

### Access Control
*   **IAM Roles**:
    *   `roles/aiplatform.modelUser`: Can view models and metadata.
    *   `roles/aiplatform.modelAdmin`: Can register and delete models.
    *   `roles/aiplatform.deploymentAdmin`: Can deploy models to endpoints.
*   **Separation of Duties**: Data Scientists can register models, but only DevOps can deploy to production.

### Audit
*   **Cloud Audit Logs**: Every model registration, promotion, and deployment is logged with:
    *   Who performed the action.
    *   What model version was affected.
    *   When it happened.

---

## Data Governance & Lineage

### End-to-End Traceability
*   **Lineage Graph**: Visualize the complete flow:
    *   Raw Data → Cleaned Data → Training Job → Model → Endpoint.
*   **Impact Analysis**: "If I delete this dataset, which models will be affected?"

### Compliance
*   **Data Tags**: Dataplex tags training datasets with sensitivity levels (`pii:true`, `gdpr:yes`).
*   **Model Tags**: Models inherit tags from training data (e.g., if trained on PII data, model is tagged `pii:true`).

---

## Monitoring & Observability

### Registry Metrics
*   **Model Count**: Total number of registered models.
*   **Version Count**: Number of versions per model.
*   **Deployment Status**: How many models are in PRODUCTION vs STAGING.

### Operational Metrics
*   **Registration Rate**: Models registered per day (trend over time).
*   **Approval Time**: Time from registration to production deployment.

---

## Scalability & Cost

### Scalability
*   **Model Count**: Registry can store thousands of models with millions of versions.
*   **Query Performance**: Indexed by name, version, and labels for fast lookups.

### Cost Optimization
*   **Lifecycle Policies**: Automatically move old model artifacts to Archive storage after 90 days.
*   **Deduplication**: If two models have identical artifacts, store only one copy.

---

## Compliance & Reliability

### Regulatory Compliance
*   **Audit Trail**: Complete history of who trained, approved, and deployed each model.
*   **Right to Explanation**: Explainability reports attached to each model version.

### Reliability & DR
*   **Immutable Versions**: Once registered, a version cannot be modified (only deprecated).
*   **Multi-Region**: Replicate model artifacts to multiple regions for DR.

---

## Failure Modes & Mitigations

| Failure Mode | Impact | Probability | Mitigation |
| :--- | :--- | :--- | :--- |
| Bad Model Registered | Poor predictions | Medium | Automated quality gates (accuracy threshold) |
| Approval Bottleneck | Slow deployments | High | Automate approvals for low-risk changes |
| Lineage Break | Can't trace model | Low | Use Vertex Pipelines (automatic lineage capture) |
| Registry Unavailable | Can't deploy | Very Low | Multi-region registry replication |

---

## Testing Strategy

### Code Tests
*   **Registration Test**: Verify that models are correctly registered with all metadata.

### System Tests
*   **End-to-End Test**: Train a model, register it, promote it through staging, and deploy to production.

---

## Best Practices Checklist

*   ✅ **Always Register Models**: Never deploy from GCS buckets directly.
*   ✅ **Use Semantic Versioning**: v1.0.0, v1.1.0, v2.0.0.
*   ✅ **Tag Everything**: Use labels for organization (env, owner, domain).
*   ✅ **Automate Registration**: Use CI/CD pipelines, not manual uploads.
*   ✅ **Implement Quality Gates**: Automated checks before promotion.
*   ✅ **Track Lineage**: Use Vertex Pipelines for automatic lineage capture.

---

## Alternatives & Tradeoffs

### Alternative 1: MLflow Model Registry
*   **Pros**: Open-source, cloud-agnostic, integrates with many frameworks.
*   **Cons**: You manage the infrastructure (database, server). No native GCP integration.
*   **Tradeoff**: Use MLflow for multi-cloud; use Vertex AI for GCP-native.

### Alternative 2: Custom (GCS + BigQuery)
*   **Pros**: Maximum control.
*   **Cons**: You build everything (versioning, lineage, UI). High engineering cost.
*   **Tradeoff**: Only build custom if you have very unique requirements.

---

## Open Source Alternatives

### MLflow
*   **Description**: Open-source ML lifecycle platform.
*   **Pros**: Model registry, experiment tracking, deployment.
*   **Cons**: Requires managing MLflow server and database.

### DVC (Data Version Control)
*   **Description**: Git-like versioning for data and models.
*   **Pros**: Integrates with Git workflows.
*   **Cons**: No UI, no approval workflows.

---

## Architecture Comparison Table

| Category | Description |
| :--- | :--- |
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
| **Multi-region Options** | Replicate registry across regions |
| **Open Source Alternatives** | MLflow, DVC, Kubeflow Model Registry |

---

<div align="center">

### 🌟 Star this repository if you find it helpful!

Made with ❤️ by [Jaydeep Gohel](https://jaydeepgohel.com)

</div>
