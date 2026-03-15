# 03. Scalable Batch Training Pipelines

## Summary

A fully automated **ML Training Architecture** orchestrated by **Vertex AI Pipelines** (Kubeflow). This architecture manages the end-to-end workflow from data extraction to model registration, ensuring that every model version is reproducible, traceable, and deployed securely.

---

## Intent / Problem

**Problem**: Without automated pipelines, ML teams suffer from:
*   **"It works on my machine"**: Models trained in local notebooks fail in production due to environment mismatches.
*   **Lack of Lineage**: Impossible to trace a deployed model back to the specific dataset and code version used to train it.
*   **Manual Toil**: Data scientists waste time manually running scripts, waiting for jobs, and copying files.
*   **Compliance Risks**: No audit trail of who trained the model and what data was used.

**Intent**: Implement a factory-like training process that:
*   **Automates Execution**: Runs the full workflow (Data -> Train -> Eval -> Register) without human intervention.
*   **Ensures Reproducibility**: Uses containerized components and versioned artifacts.
*   **Tracks Metadata**: Automatically records lineage (Code + Data = Model) in Vertex ML Metadata.
*   **Scales**: Offloads compute to managed clusters (GPU/TPU) instead of local laptops.

---

## When to Use

✅ **Use this architecture when:**
*   You need to **retrain models** on a schedule (e.g., weekly) or trigger (e.g., new data).
*   You have **complex workflows** with multiple steps (Data Prep, Training, Evaluation, Deployment).
*   You work in a **regulated industry** requiring strict lineage and auditability.
*   You need to **experiment** with different hyperparameters and track results systematically.
*   You are a team of >1 data scientists collaborating on the same model.

❌ **Do NOT use this architecture when:**
*   **Exploration**: You are in the early "messy" phase of data exploration (use Vertex Workbench).
*   **Simple Script**: You have a tiny model that trains in seconds (a simple Python script is faster).
*   **Ad-hoc**: You only need to train a model once and never again.

---

## Google Cloud Architecture Framework Mapping

### Operational Excellence ✅
*   **Serverless Orchestration**: Vertex AI Pipelines is fully managed (no K8s cluster to maintain).
*   **Reusable Components**: Build a library of standard components (e.g., "Load from BQ", "Notify Slack") shared across teams.
*   **CI/CD Integration**: Pipelines are versioned and deployed via Cloud Build.

### Security ✅
*   **Identity**: Each pipeline run executes as a specific Service Account with granular permissions.
*   **Network**: Training jobs run in a private VPC peering network, isolated from the public internet.
*   **Artifact Security**: Docker images are scanned for vulnerabilities in Artifact Registry.

### Reliability ✅
*   **Automatic Retries**: Configure steps to retry on transient failures (e.g., network blip).
*   **Caching**: If inputs haven't changed, the pipeline skips the step and reuses the previous output (saving time and money).
*   **SLA**: Managed service SLA for pipeline orchestration.

### Cost Optimization ✅
*   **Spot Instances**: Use Preemptible/Spot VMs for training steps to save ~70% cost.
*   **Right-Sizing**: Assign different machine types to different steps (e.g., small CPU for data prep, large GPU for training).
*   **Caching**: Avoid re-running expensive training if only the evaluation logic changed.

### Performance Efficiency ✅
*   **Parallelism**: Independent steps (e.g., training multiple models) run automatically in parallel.
*   **Hardware Acceleration**: Seamlessly attach A100/T4 GPUs or TPUs to training steps.

---

## Vertex AI Best Practices Mapping

✅ **Managed Datasets**: Pass `VertexDataset` objects between steps for lineage.
✅ **Hyperparameter Tuning**: Use a dedicated Vizier component for optimization.
✅ **Model Registry**: Always register the final model to the registry, never just a GCS bucket.
✅ **Evaluation**: Always include a "Condition" step that gates registration based on metrics.

---

## GCP Services Used

| Service | Purpose | Configuration |
| :--- | :--- | :--- |
| **Vertex AI Pipelines** | Orchestration Engine | Kubeflow Pipelines (KFP) v2 SDK. |
| **Cloud Build** | CI/CD | Builds component images, compiles pipeline, submits job. |
| **Artifact Registry** | Container Storage | Stores Docker images for pipeline components. |
| **Cloud Storage** | Artifact Storage | Stores intermediate data, models, and logs. |
| **Vertex AI Training** | Compute | Custom Jobs for heavy training (GPU/TPU). |
| **Vertex AI Model Registry** | Model Management | Versioned repository for trained models. |
| **Vertex ML Metadata** | Lineage Tracking | Automatically tracks artifacts and executions. |

---

## Architecture Diagram (ASCII)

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

---

## Detailed Flow Explanation

### Phase 1: Development & Build (CI)
1.  **Code**: ML Engineer writes pipeline code (Python KFP DSL) and component code (Dockerfiles).
2.  **Push**: Code is pushed to Git.
3.  **Build**: Cloud Build triggers:
    *   Builds Docker images for custom components.
    *   Pushes images to Artifact Registry.
    *   Compiles the Python pipeline into a JSON/YAML specification.
    *   Submits the pipeline job to Vertex AI (or updates a schedule).

### Phase 2: Execution (The Pipeline)
1.  **Data Extraction**: The first step queries BigQuery or lists files in GCS. It produces a `Dataset` artifact.
2.  **Training**:
    *   The pipeline spins up a **Custom Job** on Vertex AI Training.
    *   It mounts the data, runs the training script (TensorFlow/PyTorch/XGBoost).
    *   It saves the `Model` artifact to GCS.
3.  **Evaluation**:
    *   A separate step loads the model and a test dataset.
    *   It calculates metrics (Accuracy, AUC, RMSE).
    *   It produces a `Metrics` artifact.
4.  **Condition**: A control flow step checks: `IF accuracy > threshold AND accuracy > current_prod_model`.
5.  **Registration**: If the condition passes, the model is uploaded to the **Vertex AI Model Registry**.

### Phase 3: Governance & Tracking
1.  **Metadata**: Every step automatically logs inputs, outputs, and execution parameters to **Vertex ML Metadata**.
2.  **Lineage**: You can query the metadata store: "Which dataset was used to train Model v5?" or "Which Git commit produced this model?".

---

## Security Design

### Pipeline Security
*   **Service Account**: The pipeline runs as a `Pipeline-Runner-SA`. It has permission to start jobs but NOT to delete data.
*   **Secret Manager**: Training scripts fetch API keys (e.g., for Weights & Biases) from Secret Manager.
*   **No Public Access**: Training nodes have no public IP. They access GCS/BQ via Private Google Access.

### Infrastructure Security
*   **VPC-SC**: The entire pipeline execution (Training, GCS access) happens inside a Service Perimeter.
*   **CMEK**: All artifacts (Models, Datasets) are encrypted with customer-managed keys.

---

## Data Governance & Lineage

### Traceability
*   **Artifact Lineage**: Vertex Pipelines automatically links:
    *   `Dataset` -> `Training Step` -> `Model` -> `Evaluation Step` -> `Metrics`.
*   **Context**: Groups runs into "Experiments" to compare different architecture attempts.

### Quality Gates
*   **Evaluation Component**: Acts as a quality gate. If metrics are poor, the pipeline succeeds (no crash) but the model is NOT registered.
*   **Bias Check**: Advanced pipelines include a "Fairness" step (using TensorFlow Model Analysis) to check for bias before registration.

---

## Monitoring & Observability

### Pipeline Metrics
*   **Success Rate**: Monitor the ratio of successful vs failed pipeline runs.
*   **Duration**: Track how long training takes (alert if it spikes).
*   **Cost**: Track the cost of each run (Vertex AI Training cost).

### Operational Metrics
*   **Resource Utilization**: Monitor GPU/CPU usage of training steps to optimize machine types.

---

## Scalability & Cost

### Scalability
*   **Parallel Training**: Run 10 experiments in parallel by simply submitting 10 pipeline jobs.
*   **Distributed Training**: The "Train" component can launch a multi-node cluster (Parameter Server or Ring AllReduce) for massive models.

### Cost Optimization
*   **Caching**: Enable `enable_caching=True`. If you re-run a pipeline but only change the "Deploy" step, the "Train" step (which costs $$$) is skipped and the previous output is reused.
*   **Spot VMs**: Configure the "Train" component to use Spot instances. Implement checkpointing to handle preemptions.

---

## Compliance & Reliability

### Regulatory Compliance
*   **Reproducibility**: You can re-run the exact same pipeline version 6 months later and get the same result (assuming data is versioned).
*   **Audit**: Cloud Audit Logs record who submitted the pipeline and who approved the model.

### Reliability & DR
*   **Managed Service**: Vertex Pipelines is regional. For DR, you can deploy the same pipeline to a different region.
*   **Retries**: Set `task.set_retry(num_retries=3)` in the pipeline definition to handle transient GCS/Network errors.

---

## Testing Strategy

### Code Tests
*   **Component Tests**: Unit test the Python code inside your Docker containers.
*   **Pipeline Compilation**: Verify the pipeline compiles to JSON without errors in CI.

### System Tests
*   **Dummy Pipeline**: Run a "fast" version of the pipeline (1 epoch, 1% data) on every PR merge to verify end-to-end connectivity and permissions.

---

## Best Practices Checklist

*   ✅ **Use Base Images**: Don't `pip install` heavy libraries at runtime. Build a custom base image.
*   ✅ **Pass Artifacts, Not Paths**: Let KFP manage the passing of GCS paths between steps (InputPath/OutputPath).
*   ✅ **Enable Caching**: It saves money and time during development.
*   ✅ **Use Vertex Experiments**: Associate pipeline runs with an Experiment for better visualization.
*   ✅ **Decouple Config**: Pass hyperparameters (learning rate, batch size) as pipeline arguments, not hardcoded.

---

## Alternatives & Tradeoffs

### Alternative 1: Cloud Composer (Airflow)
*   **Pros**: Great for general data engineering (ETL).
*   **Cons**: Passing large ML artifacts (models) between steps is clunky (XComs are small). No native visualization of ROC curves/Metrics.
*   **Tradeoff**: Use Airflow for ETL; use Vertex Pipelines for the ML specific workflow.

### Alternative 2: Scripting (Bash/Python)
*   **Pros**: Simple to start.
*   **Cons**: No lineage, no caching, hard to scale, hard to monitor.
*   **Tradeoff**: Only for quick prototypes.

---

## Architecture Comparison Table

| Category | Description |
| :--- | :--- |
| **Architecture Name** | Scalable Batch Training Pipeline |
| **GCP Services Used** | Vertex Pipelines, Cloud Build, Artifact Registry, GCS |
| **Flow Summary** | Code -> Build -> Pipeline (Data->Train->Eval->Register) |
| **ML Lifecycle Stage** | Model Training & Evaluation |
| **Advantages** | Reproducible, scalable, automated lineage, caching |
| **Disadvantages** | Learning curve (KFP SDK), container management overhead |
| **Scalability** | Scales to thousands of concurrent runs |
| **Security Controls** | IAM, VPC-SC, CMEK, Container Scanning |
| **Cost Strategy** | Caching, Spot Instances, Right-sizing |
| **Best Use Cases** | Production retraining, complex workflows, teams |
| **Multi-region Options** | Deploy pipelines to multiple regions |
| **Open Source Alternatives** | Kubeflow Pipelines, Airflow, MLflow, ZenML |

---

<div align="center">

### 🌟 Star this repository if you find it helpful!

Made with ❤️ by [Jaydeep Gohel](https://jaydeepgohel.com)

</div>
