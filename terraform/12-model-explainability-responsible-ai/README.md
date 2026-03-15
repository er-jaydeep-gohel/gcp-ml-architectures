# Model Explainability & Responsible AI Architecture

This directory contains the Terraform implementation and sample application for the **Model Explainability & Responsible AI Architecture**.

## Architecture Overview

A comprehensive **Responsible AI architecture** using **Vertex Explainable AI**, **What-If Tool**, and **Fairness Indicators** to ensure ML models are interpretable, fair, and compliant with ethical guidelines.

### High-Level Diagram

```
┌────────────────────────────────────────────────────────────────────────────────────────────────────────┐
│                                          MODEL TRAINING & EVALUATION                                   │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Vertex AI Training Pipeline                                                                     │  │
│  │                                                                                                  │  │
│  │  ┌────────────┐    ┌────────────┐    ┌────────────┐    ┌────────────┐    ┌────────────┐        │  │
│  │  │ 1. Train   │───►│ 2. Evaluate│───►│ 3. Fairness│───►│ 4. Explain │───►│ 5. Register│        │  │
│  │  │ Model      │    │ (Accuracy) │    │ Check      │    │ (SHAP)     │    │ (Registry) │        │  │
│  │  └────────────┘    └────────────┘    └─────┬──────┘    └────────────┘    └────────────┘        │  │
│  │                                             │                                                   │  │
│  │                                             │ Fairness Metrics                                  │  │
│  │                                             ▼                                                   │  │
│  │                                    ┌────────────────────────────────────────┐                   │  │
│  │                                    │ Fairness Indicators (TFMA)             │                   │  │
│  │                                    │                                        │                   │  │
│  │                                    │ Per-Group Metrics:                     │                   │  │
│  │                                    │ • Gender: {Male: 0.85, Female: 0.82}   │                   │  │
│  │                                    │ • Race: {White: 0.86, Black: 0.79}     │                   │  │
│  │                                    │ • Age: {<30: 0.88, 30-50: 0.84, >50: 0.80} │               │  │
│  │                                    │                                        │                   │  │
│  │                                    │ Fairness Metrics:                      │                   │  │
│  │                                    │ • Demographic Parity: 0.06 (FAIL)      │                   │  │
│  │                                    │ • Equal Opportunity: 0.04 (PASS)       │                   │  │
│  │                                    └────────────────┬───────────────────────┘                   │  │
│  │                                                     │ Store                                     │  │
│  │                                                     ▼                                           │  │
│  │                                            ┌────────────────┐                                   │  │
│  │                                            │ BigQuery       │                                   │  │
│  │                                            │ (Metrics)      │                                   │  │
│  │                                            └────────────────┘                                   │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────────────────────────────────────────────┘
```

## When to Use

✅ **Use this architecture when:**
- You operate in **regulated industries** (finance, healthcare, insurance, hiring)
- You need **user-facing explanations** (loan denials, medical diagnoses)
- You deploy **high-stakes models** affecting human lives
- You need to **detect and mitigate bias** across demographic groups
- Stakeholders require **model transparency**

❌ **Do NOT use this architecture when:**
- Your model has **no impact on humans** (e.g., weather prediction)
- You are in **early R&D** phase
- **Performance is the only metric**

## Implementation Details

### Terraform Resources

- **Networking**: VPC, Subnet, Private Service Access (PSA)
- **Storage**: GCS buckets for models, explanations, and fairness data
- **BigQuery**: Dataset and tables for fairness metrics and explanations
- **Vertex AI**: Endpoint with explainability enabled
- **Monitoring**: Alert policies for fairness degradation and dashboard
- **IAM**: Least-privilege service accounts for explainability and fairness

### Security Features

- **Private Networking**: All Vertex AI traffic uses private IP via PSA
- **Encryption**: All data at rest encrypted with CMEK
- **IAM**: Granular permissions for explainability and fairness service accounts
- **Audit Logs**: Track who requested explanations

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
   cd terraform/12-model-explainability-responsible-ai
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
     --endpoint-name ENDPOINT_NAME \
     --dataset-id DATASET_ID \
     --fairness-table fairness_metrics \
     --fairness-threshold 0.05
   ```

### What the Test App Does

1. **Simulates Predictions**: Generates synthetic predictions with intentional bias
2. **Computes Fairness**: Calculates demographic parity and per-group metrics
3. **Records Metrics**: Stores fairness metrics in BigQuery
4. **Validates Threshold**: Checks if model passes fairness threshold

## Cost Estimation

### Monthly Costs (1M predictions/month)

| Service | Usage | Estimated Cost |
|---------|-------|----------------|
| Vertex AI Endpoint | 1 node (n1-standard-2) | ~$50/month |
| Explanations | 100K explanations | ~$20/month |
| BigQuery Storage | 10GB metrics | $0.20/month |
| Cloud Storage | 100GB artifacts | $2/month |
| Cloud KMS | 1 key | $1/month |
| **Total** | | **~$75/month** |

### Cost Optimization Tips

- **Sampling**: Compute explanations for 10% of predictions
- **Caching**: Cache explanations for common instances
- **Batch Processing**: Compute fairness metrics weekly instead of real-time

## Networking Model

### Private Service Access (PSA)

All Vertex AI and BigQuery traffic uses private IP addresses via PSA:
- VPC peering with Google services
- No public IPs for Vertex AI endpoints
- Private connectivity for BigQuery

### Security

- **IAM**: Service accounts with least-privilege roles
- **CMEK**: Customer-managed encryption keys for all data
- **Audit Logs**: Track all explanation requests

## Troubleshooting

### Common Issues

1. **Explanations Not Returned**
   - Verify explainability is configured during model upload
   - Check explanation method matches model type
   - Review service account permissions

2. **Fairness Metrics Missing**
   - Ensure protected attributes are in training data
   - Verify BigQuery permissions
   - Check data schema matches table definition

3. **High Approximation Error**
   - Increase SHAP sample count
   - Consider switching to Integrated Gradients
   - Verify model is compatible with explanation method

## Architecture Comparison

| Category | Description |
|----------|-------------|
| **Architecture Name** | Model Explainability & Responsible AI |
| **GCP Services Used** | Vertex Explainable AI, BigQuery, Cloud Monitoring |
| **Flow Summary** | Train → Fairness Check → Explain → Serve → Monitor |
| **ML Lifecycle Stage** | Model Evaluation & Serving (Governance) |
| **Advantages** | Regulatory compliance, trust, debugging, bias detection |
| **Disadvantages** | Latency overhead (~50ms), complexity |
| **Scalability** | Batch explanations for millions of predictions |
| **Security Controls** | IAM, Audit Logs, CMEK |
| **Cost Strategy** | Sampling, caching, batch processing |
| **Best Use Cases** | Regulated industries, high-stakes decisions |

## Best Practices

✅ **Enable Explainability**: Configure during model upload
✅ **Measure Fairness**: Check metrics across all protected groups
✅ **Set Fairness Thresholds**: Block deployment if fairness fails
✅ **Provide User Explanations**: Show top 3 features in UI
✅ **Document Limitations**: Be transparent about model weaknesses
✅ **Human Review**: Always have human review for high-stakes decisions
✅ **Monitor Fairness**: Continuously monitor fairness in production

## Next Steps

1. Deploy the infrastructure using Terraform
2. Upload a model with explainability configuration
3. Configure fairness thresholds
4. Integrate explanations into user-facing applications
5. Set up continuous fairness monitoring

---

<div align="center">

### 🌟 Star this repository if you find it helpful!

Made with ❤️ by [Jaydeep Gohel](https://jaydeepgohel.com)

</div>
