# AutoML & Experimentation Platform Architecture

This directory contains the Terraform implementation and sample application for the **AutoML & Experimentation Platform Architecture**.

## Architecture Overview

**Low-code ML platform** using **Vertex AI AutoML** and **Vertex AI Experiments** to democratize machine learning and accelerate development from weeks to hours through automated feature engineering, model selection, and experiment tracking.

### High-Level Diagram

```
┌────────────────────────────────────────────────────────────────────────────────────────────────────────┐
│                                    AUTOML WORKFLOW                                                     │
│                                                                                                        │
│  Step 1: Data Preparation                                                                             │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  BigQuery Table: customer_churn                                                                  │  │
│  │  • 100,000 rows                                                                                  │  │
│  │  • Features: age, tenure, monthly_charges, total_charges                                         │  │
│  │  • Target: churn (0=No, 1=Yes)                                                                   │  │
│  │  • AutoML splits: 80% train, 10% validation, 10% test                                            │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
│                                         │                                                             │
│                                         ▼                                                             │
│  Step 2: AutoML Training                                                                              │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Vertex AI AutoML Tables                                                                         │  │
│  │  • Objective: Classification (Binary)                                                            │  │
│  │  • Budget: 1 node-hour (≈ $20)                                                                   │  │
│  │  • Optimization: AUC-ROC                                                                         │  │
│  │                                                                                                  │  │
│  │  Automated Process:                                                                              │  │
│  │  1. Feature Engineering (log, sqrt, polynomial, interactions)                                    │  │
│  │  2. Model Selection (Linear, DNN, GBT, Ensembles)                                                │  │
│  │  3. Hyperparameter Tuning (Bayesian optimization)                                                │  │
│  │  4. Ensemble (combine top 5 models)                                                              │  │
│  │  Best Model: Ensemble (AUC=0.90)                                                                 │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────────────────────────────────────────────┘
                                          │
┌─────────────────────────────────────────▼─────────────────────────────────────────────────────────────┐
│                                    EXPERIMENT TRACKING                                                 │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Vertex AI Experiments: customer_churn_prediction                                                │  │
│  │  ┌────────────────────────────────────────────────────────────────────────────────────────────┐  │  │
│  │  │ Run ID | Model Type | Hyperparameters | AUC  | Precision | Recall | F1                    │  │  │
│  │  ├────────────────────────────────────────────────────────────────────────────────────────────┤  │  │
│  │  │ run-1  | AutoML     | (automated)     | 0.90 | 0.85      | 0.80   | 0.82                  │  │  │
│  │  │ run-2  | XGBoost    | trees=200       | 0.88 | 0.83      | 0.78   | 0.80                  │  │  │
│  │  │ run-3  | LightGBM   | trees=300       | 0.89 | 0.84      | 0.79   | 0.81                  │  │  │
│  │  └────────────────────────────────────────────────────────────────────────────────────────────┘  │  │
│  │  Winner: run-1 (AutoML) with AUC=0.90                                                           │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────────────────────────────────────────────┘
```

## When to Use

✅ **Use this architecture when:**
- You need a **quick baseline** model
- You have **limited ML expertise**
- You want to **accelerate prototyping** (hours instead of weeks)
- You need **experiment tracking** for reproducibility
- You have **tabular, image, text, or video data**

❌ **Do NOT use this architecture when:**
- You need **cutting-edge performance**
- You have **unique model architectures** (graph neural networks, RL)
- You need **full control** over model architecture

## Implementation Details

### Terraform Resources

- **Networking**: VPC, Subnet, Private Service Access (PSA)
- **Storage**: GCS buckets for models and experiment artifacts
- **BigQuery**: Dataset and tables for training data, experiment runs, and metrics
- **Vertex AI**: Endpoint for model deployment
- **Monitoring**: Dashboard for training jobs and model accuracy
- **IAM**: Least-privilege service accounts for AutoML and experiments

### Security Features

- **Private Networking**: All Vertex AI and BigQuery traffic uses private IP via PSA
- **Encryption**: All data at rest encrypted with CMEK
- **IAM**: Granular permissions for AutoML and experiment operations
- **Audit Logs**: Track all training jobs and experiments

## How to Deploy

### Prerequisites

1. GCP Project with billing enabled
2. Required APIs enabled:
   - Vertex AI API
   - Cloud Storage API
   - BigQuery API
   - Cloud Monitoring API
   - Service Networking API

3. Terraform >= 1.5.0 installed

### Deployment Steps

1. **Initialize Terraform**:
   ```bash
   cd terraform/16-automl-experimentation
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

The `app/` directory contains a Python script to test AutoML and experimentation.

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
     --num-rows 10000 \
     --budget-hours 1 \
     --skip-training  # Remove to actually train AutoML model
   ```

### What the Test App Does

1. **Creates Sample Data**: Generates 10,000 customer churn records in BigQuery
2. **Trains AutoML Model**: Launches AutoML training job (1-2 hours)
3. **Records Experiment**: Logs run metadata and metrics to BigQuery
4. **Compares Models**: Tracks multiple experiment runs for comparison

## Workflow

1. **Data Preparation**: Import training data from BigQuery
2. **AutoML Training**: Automated feature engineering, model selection, hyperparameter tuning
3. **Experiment Tracking**: Log all runs with hyperparameters and metrics
4. **Model Comparison**: Compare AutoML vs custom models
5. **Deployment**: Deploy best model to Vertex AI Endpoint

## Cost Estimation

### Monthly Costs (10 AutoML jobs)

| Service | Usage | Estimated Cost |
|---------|-------|----------------|
| Vertex AI AutoML | 10 jobs × 1 node-hour | $200/month |
| Vertex AI Endpoint | 1 node (n1-standard-2) | ~$50/month |
| BigQuery Storage | 10GB training data | $0.20/month |
| Cloud Storage | 50GB models | $1/month |
| Cloud KMS | 1 key | $1/month |
| **Total** | | **~$255/month** |

### Cost Optimization Tips

- **Budget Control**: Set max training budget (1 node-hour = $20)
- **Early Stopping**: AutoML stops if model isn't improving
- **Reuse Models**: Deploy same model to multiple endpoints

## Networking Model

### Private Service Access (PSA)

All Vertex AI and BigQuery traffic uses private IP addresses via PSA:
- VPC peering with Google services
- No public IPs for Vertex AI endpoints
- Private connectivity for BigQuery

### Security

- **IAM**: Service accounts with least-privilege roles
- **CMEK**: Customer-managed encryption keys for all data
- **Audit Logs**: Track all training and deployment activities

## GCP Services Used

| Service | Purpose |
|---------|---------|
| **Vertex AI AutoML** | Automated model training with feature engineering and hyperparameter tuning |
| **Vertex AI Experiments** | Experiment tracking and comparison |
| **Vertex AI Endpoints** | Model deployment and serving |
| **BigQuery** | Training data storage and experiment tracking |
| **Cloud Storage** | Model artifacts and experiment outputs |
| **Cloud KMS** | Customer-managed encryption keys |
| **Cloud Monitoring** | Training job status and model accuracy tracking |

## Troubleshooting

### Common Issues

1. **AutoML Overfits**
   - Use larger validation set
   - Reduce training budget
   - Add more diverse training data

2. **Budget Exceeded**
   - Set appropriate budget based on dataset size
   - Use early stopping

3. **Low Model Accuracy**
   - Clean data before training
   - Add more features
   - Increase training budget

## Architecture Comparison

| Category | Description |
|----------|-------------|
| **Architecture Name** | AutoML & Experimentation Platform |
| **GCP Services Used** | Vertex AI AutoML, Experiments, Endpoints, BigQuery, GCS |
| **Flow Summary** | Data → AutoML Training → Experiment Tracking → Deployment |
| **ML Lifecycle Stage** | Model Development & Experimentation |
| **Advantages** | Fast prototyping, low-code, experiment tracking |
| **Disadvantages** | Black box, may not beat hand-tuned models |
| **Scalability** | Parallel training of hundreds of models |
| **Security Controls** | IAM, CMEK, Private Networking |
| **Cost Strategy** | Budget control, early stopping |
| **Best Use Cases** | Rapid prototyping, baseline models, non-expert users |

## Open Source Alternatives

### H2O.ai AutoML
- **Description**: Open-source AutoML platform
- **Pros**: Free, supports many algorithms (GLM, GBM, DNN, Stacked Ensembles)
- **Cons**: You manage infrastructure

### Auto-sklearn
- **Description**: AutoML for scikit-learn
- **Pros**: Free, integrates with scikit-learn
- **Cons**: Limited to scikit-learn algorithms

### TPOT
- **Description**: Genetic programming-based AutoML
- **Pros**: Free, finds novel pipelines
- **Cons**: Slow, limited to scikit-learn

## Best Practices

✅ **Start with AutoML**: Use as baseline before building custom models
✅ **Track Experiments**: Use Vertex AI Experiments to track all runs
✅ **Set Budget**: Limit AutoML training budget to avoid overspending
✅ **Compare Models**: Compare AutoML vs custom models in Experiments
✅ **Clean Data**: Ensure data quality before training
✅ **Monitor Training**: Track training progress and best metrics

## Next Steps

1. Deploy the infrastructure using Terraform
2. Upload training data to BigQuery
3. Create AutoML training job
4. Track experiments and compare models
5. Deploy best model to Vertex AI Endpoint
6. Monitor model performance in production

---

<div align="center">

### 🌟 Star this repository if you find it helpful!

Made with ❤️ by [Jaydeep Gohel](https://jaydeepgohel.com)

</div>
