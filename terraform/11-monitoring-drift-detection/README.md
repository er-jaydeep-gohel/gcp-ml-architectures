# Model Monitoring & Drift Detection Architecture

This directory contains the Terraform implementation and sample application for the **Model Monitoring & Drift Detection Architecture**.

## Architecture Overview

A comprehensive **Model Monitoring architecture** using **Vertex AI Model Monitoring** to detect training-serving skew, prediction drift, and feature attribution drift in production models.

### High-Level Diagram

```
┌────────────────────────────────────────────────────────────────────────────────────────────────────────┐
│                                          PRODUCTION SERVING                                            │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Vertex AI Endpoint                                                                              │  │
│  │  • Model: fraud-detector-v2                                                                      │  │
│  │  • Request Logging: ENABLED (Sample: 10%)                                                        │  │
│  └──────────────────────────────────────┬───────────────────────────────────────────────────────────┘  │
│                                         │ Predictions + Logging                                       │
└─────────────────────────────────────────┼─────────────────────────────────────────────────────────────┘
                                          │
┌─────────────────────────────────────────▼─────────────────────────────────────────────────────────────┐
│                                    DATA COLLECTION                                                     │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  BigQuery: Prediction Logs                                                                       │  │
│  │                                                                                                  │  │
│  │  Table: ml_monitoring.fraud_predictions                                                          │  │
│  │  ┌────────────────────────────────────────────────────────────────────────────────────────────┐  │  │
│  │  │ timestamp          | user_id | transaction_amt | merchant_cat | prediction | confidence   │  │  │
│  │  ├────────────────────────────────────────────────────────────────────────────────────────────┤  │  │
│  │  │ 2024-02-15 10:00:00| 12345   | 500.00          | retail       | 0.05       | 0.95         │  │  │
│  │  │ 2024-02-15 10:01:00| 67890   | 2000.00         | travel       | 0.92       | 0.92         │  │  │
│  │  │ ...                                                                                          │  │  │
│  │  └────────────────────────────────────────────────────────────────────────────────────────────┘  │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
│                                         │                                                             │
└─────────────────────────────────────────┼─────────────────────────────────────────────────────────────┘
                                          │
┌─────────────────────────────────────────▼─────────────────────────────────────────────────────────────┐
│                                    DRIFT DETECTION (VERTEX AI MODEL MONITORING)                        │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Monitoring Job Configuration                                                                    │  │
│  │  • Baseline: Training data distribution (fraud_train_2024_01)                                    │  │
│  │  • Target: Production predictions (last 24 hours)                                                │  │
│  │  • Frequency: Hourly                                                                             │  │
│  │  • Sampling: 10% of predictions                                                                  │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Drift Analysis                                                                                  │  │
│  │                                                                                                  │  │
│  │  ┌────────────────────────────┐    ┌────────────────────────────┐    ┌──────────────────────┐   │  │
│  │  │ 1. Training-Serving Skew   │    │ 2. Prediction Drift        │    │ 3. Feature           │   │  │
│  │  │                            │    │                            │    │    Attribution Drift │   │  │
│  │  │ Compare:                   │    │ Compare:                   │    │                      │   │  │
│  │  │ • Training data features   │    │ • Prediction distribution  │    │ Identify:            │   │  │
│  │  │ • Production features      │    │   (Week 1 vs Week 2)       │    │ • Which features     │   │  │
│  │  │                            │    │                            │    │   changed most       │   │  │
│  │  │ Metric: Jensen-Shannon     │    │ Metric: Jensen-Shannon     │    │                      │   │  │
│  │  │ Threshold: 0.1             │    │ Threshold: 0.1             │    │ Method: SHAP values  │   │  │
│  │  └────────────┬───────────────┘    └────────────┬───────────────┘    └──────────┬───────────┘   │  │
│  │               │ ALERT                           │ ALERT                         │ ALERT         │  │
│  │               ▼                                 ▼                               ▼               │  │
│  │  ┌────────────────────────────────────────────────────────────────────────────────────────────┐  │  │
│  │  │  Drift Detected!                                                                           │  │  │
│  │  │  • Feature: "transaction_amt" - Distribution shifted (JS divergence: 0.15 > 0.1)          │  │  │
│  │  │  • Prediction: Fraud rate increased from 2% to 8%                                         │  │  │
│  │  └────────────────────────────────────────────────────────────────────────────────────────────┘  │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────────────────────────────────────────────┘
```

## When to Use

✅ **Use this architecture when:**
- You have **production models** serving real traffic
- Your data distribution **changes over time** (seasonality, trends)
- You need **SLAs** on model accuracy
- You operate in **regulated industries** requiring monitoring
- You want to **detect issues proactively** before business impact

❌ **Do NOT use this architecture when:**
- You have **static data** that never changes
- You are in **early R&D** (no production deployment yet)

## Implementation Details

### Terraform Resources

- **Networking**: VPC, Subnet, Private Service Access (PSA)
- **Storage**: GCS buckets for logs and artifacts
- **BigQuery**: Dataset and tables for prediction logging and drift metrics
- **Vertex AI**: Endpoint and Model Monitoring Job
- **Monitoring**: Alert policies, notification channels, and dashboard
- **IAM**: Least-privilege service accounts

### Security Features

- **Private Networking**: All Vertex AI and BigQuery traffic uses private IP via PSA
- **Encryption**: All data at rest encrypted with CMEK
- **IAM**: Granular permissions for monitoring service account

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
   cd terraform/11-monitoring-drift-detection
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
     --table-id TABLE_ID
   ```

3. **Simulate Drift**:
   ```bash
   python main.py ... --simulate-drift
   ```

### What the Test App Does

1. **Simulates Traffic**: Sends synthetic prediction requests to the endpoint
2. **Generates Drift**: Shifts feature distributions to trigger alerts (optional)
3. **Verifies Logs**: Checks BigQuery for prediction logs

## Cost Estimation

### Monthly Costs (1M predictions/month)

| Service | Usage | Estimated Cost |
|---------|-------|----------------|
| Vertex AI Endpoint | 1 node (n1-standard-2) | ~$50/month |
| Model Monitoring | 1M predictions | ~$10/month |
| BigQuery Storage | 10GB logs | $0.20/month |
| Cloud Storage | 100GB artifacts | $2/month |
| Cloud KMS | 1 key | $1/month |
| **Total** | | **~$65/month** |

### Cost Optimization Tips

- **Sampling**: Monitor 10% of predictions instead of 100%
- **Frequency**: Run drift detection daily instead of hourly
- **Retention**: Set lifecycle policies on GCS buckets and BigQuery tables

## Troubleshooting

### Common Issues

1. **Monitoring Job Fails**
   - Check service account permissions (BigQuery, GCS)
   - Verify Private Service Access (PSA) configuration
   - Ensure endpoint has traffic

2. **No Logs in BigQuery**
   - Check sampling rate
   - Verify BigQuery dataset permissions
   - Wait for ingestion delay (can be up to 1 hour)

3. **Alerts Not Firing**
   - Verify threshold values
   - Ensure drift duration exceeds window
   - Check notification channel configuration

## Monitoring & Observability

### Key Metrics to Monitor

- **Prediction Drift Score**: Jensen-Shannon divergence for output
- **Feature Skew Score**: Jensen-Shannon divergence for inputs
- **Prediction Count**: Volume of traffic
- **Error Rate**: Failed predictions

### Dashboards

Access the monitoring dashboard:
```
https://console.cloud.google.com/monitoring/dashboards
```

## Security Considerations

### Access Control
- **IAM Roles**: Minimal permissions for monitoring service account
- **Private Access**: No public IPs for Vertex AI or BigQuery

### Data Protection
- All data encrypted at rest with CMEK
- Logs stored in specific region
- PII redaction (configure in monitoring job if needed)

## Architecture Comparison

| Category | Description |
|----------|-------------|
| **Architecture Name** | Model Monitoring & Drift Detection |
| **GCP Services Used** | Vertex AI Model Monitoring, BigQuery, Cloud Monitoring |
| **Flow Summary** | Serve → Log → Detect Drift → Alert → Retrain |
| **ML Lifecycle Stage** | Production Monitoring |
| **Advantages** | Automated, managed, multiple drift metrics |
| **Disadvantages** | Cost of logging, tuning thresholds |
| **Scalability** | Millions of predictions/day |
| **Security Controls** | IAM, Sampling |
| **Cost Strategy** | Sampling, alerting |
| **Best Use Cases** | Production models, regulated industries |

## Best Practices

✅ **Enable Request Logging**: Required for monitoring
✅ **Set Baseline**: Use representative training data
✅ **Tune Thresholds**: Avoid alert fatigue
✅ **Monitor Multiple Metrics**: JS divergence, prediction drift, feature attribution
✅ **Automate Response**: Trigger retraining pipelines on drift

## Next Steps

1. Deploy the infrastructure using Terraform
2. Deploy a real model to the endpoint
3. Configure baseline dataset from training data
4. Simulate traffic and verify alerts
5. Integrate with retraining pipeline

---

<div align="center">

### 🌟 Star this repository if you find it helpful!

Made with ❤️ by [Jaydeep Gohel](https://jaydeepgohel.com)

</div>
