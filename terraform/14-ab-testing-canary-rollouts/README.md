# A/B Testing & Canary Deployments for ML Models

This directory contains the Terraform implementation and sample application for the **A/B Testing & Canary Deployments Architecture**.

## Architecture Overview

Production **model deployment strategy** using **A/B testing** and **canary rollouts** to safely validate new model versions before full deployment through traffic splitting, statistical significance testing, and automated rollback.

### High-Level Diagram

```
┌────────────────────────────────────────────────────────────────────────────────────────────────────────┐
│                                    CANARY DEPLOYMENT WORKFLOW                                          │
│                                                                                                        │
│  Phase 1: Deploy Canary (1% traffic)                                                                  │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Vertex AI Endpoint                                                                              │  │
│  │  ┌────────────────────────────────────────────────────────────────────────────────────────────┐  │  │
│  │  │  Traffic Split:                                                                            │  │  │
│  │  │  • Model A (current): 99% traffic                                                          │  │  │
│  │  │  • Model B (canary):   1% traffic                                                          │  │  │
│  │  └────────────────────────────────────────────────────────────────────────────────────────────┘  │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
│                                         │                                                             │
│                                         ▼                                                             │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Monitoring (Cloud Monitoring)                                                                   │  │
│  │  Metrics (per model version):                                                                   │  │
│  │  • Latency (p99): Model A: 45ms, Model B: 48ms (< 100ms ✓)                                     │  │
│  │  • Error Rate: Model A: 0.1%, Model B: 0.2% (< 1% ✓)                                           │  │
│  │  • CTR (business): Model A: 3.2%, Model B: 3.5% (> 3.0% ✓)                                     │  │
│  │  Status: All metrics PASS → Proceed to Phase 2                                                 │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────────────────────────────────────────────┘
                                          │
┌─────────────────────────────────────────▼─────────────────────────────────────────────────────────────┐
│  Phase 2: Increase Canary (10% traffic)                                                               │
│  Traffic Split: Model A: 90%, Model B: 10%                                                            │
│  Wait 1 hour → Monitor metrics → If PASS, proceed to Phase 3                                          │
└────────────────────────────────────────────────────────────────────────────────────────────────────────┘
                                          │
┌─────────────────────────────────────────▼─────────────────────────────────────────────────────────────┐
│  Phase 3: A/B TEST (50% traffic)                                                                      │
│  Traffic Split: Model A: 50% (Control), Model B: 50% (Treatment)                                      │
│  Wait 1 week → Statistical Analysis                                                                   │
│                                                                                                        │
│  Hypothesis Test: Is Model B significantly better?                                                    │
│  • Model A CTR: 3.2% (n=500,000)                                                                      │
│  • Model B CTR: 3.5% (n=500,000)                                                                      │
│  • p-value: 0.001 (< 0.05) → REJECT H0                                                                │
│  • Conclusion: Model B is SIGNIFICANTLY BETTER (+9.4% improvement)                                    │
└────────────────────────────────────────────────────────────────────────────────────────────────────────┘
                                          │
┌─────────────────────────────────────────▼─────────────────────────────────────────────────────────────┐
│  Phase 4: Full Rollout (100% traffic)                                                                 │
│  Traffic Split: Model A: 0%, Model B: 100%                                                            │
│  Model A kept as backup for 7 days                                                                    │
└────────────────────────────────────────────────────────────────────────────────────────────────────────┘
```

## When to Use

✅ **Use this architecture when:**
- You deploy **user-facing models** (recommendations, search ranking, fraud detection)
- You need to **measure business impact** (revenue, engagement, conversion rate)
- You want to **minimize deployment risk** (gradual rollout)
- You have **sufficient traffic** for statistical significance (>10,000 requests/day)
- You need **automated rollback** if new model fails

❌ **Do NOT use this architecture when:**
- You have **low traffic** (<1,000 requests/day)
- Your model is **not user-facing** (internal analytics, batch scoring)
- **Offline metrics are sufficient**

## Implementation Details

### Terraform Resources

- **Networking**: VPC, Subnet, Private Service Access (PSA), Serverless VPC Connector
- **Storage**: GCS buckets for models and Cloud Functions source
- **BigQuery**: Dataset and tables for predictions, metrics, and A/B test results
- **Vertex AI**: Endpoint with traffic splitting capability
- **Cloud Functions**: Automated rollback function
- **Monitoring**: Alert policies for error rate and latency with rollback triggers
- **IAM**: Least-privilege service accounts for serving and rollback

### Security Features

- **Private Networking**: All Vertex AI and BigQuery traffic uses private IP via PSA
- **Serverless VPC Connector**: Cloud Functions access private resources
- **Encryption**: All data at rest encrypted with CMEK
- **IAM**: Granular permissions for serving and rollback operations
- **Audit Logs**: Track which model version served which user

## How to Deploy

### Prerequisites

1. GCP Project with billing enabled
2. Required APIs enabled:
   - Vertex AI API
   - Cloud Functions API
   - Cloud Storage API
   - BigQuery API
   - Cloud Monitoring API
   - Service Networking API
   - VPC Access API

3. Terraform >= 1.5.0 installed

### Deployment Steps

1. **Initialize Terraform**:
   ```bash
   cd terraform/14-ab-testing-canary-rollouts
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
     --dataset-id DATASET_ID \
     --predictions-table predictions \
     --ab-results-table ab_test_results \
     --num-requests 10000
   ```

### What the Test App Does

1. **Simulates Predictions**: Generates predictions for Model A (control) and Model B (treatment)
2. **Computes Metrics**: Calculates CTR, error rate, and latency for each model
3. **Statistical Test**: Performs two-sample Z-test to determine significance
4. **Records Results**: Stores predictions and A/B test results in BigQuery

## Cost Estimation

### Monthly Costs (1M predictions/month)

| Service | Usage | Estimated Cost |
|---------|-------|----------------|
| Vertex AI Endpoint | 2 nodes (n1-standard-2) | ~$100/month |
| Cloud Functions | 1K invocations | $0.40/month |
| BigQuery Storage | 10GB predictions | $0.20/month |
| Cloud Storage | 50GB models | $1/month |
| Cloud KMS | 1 key | $1/month |
| **Total** | | **~$105/month** |

### Cost Optimization Tips

- **Traffic Splitting**: No infrastructure duplication (both models on same endpoint)
- **Automated Rollback**: Minimize downtime and user impact
- **Gradual Rollout**: Detect issues early with minimal traffic

## Networking Model

### Private Service Access (PSA)

All Vertex AI and BigQuery traffic uses private IP addresses via PSA:
- VPC peering with Google services
- No public IPs for Vertex AI endpoints
- Private connectivity for BigQuery

### Serverless VPC Connector

Cloud Functions access private resources via Serverless VPC Connector:
- Private connectivity to Vertex AI
- No public endpoints for rollback function

### Security

- **IAM**: Service accounts with least-privilege roles
- **CMEK**: Customer-managed encryption keys for all data
- **Audit Logs**: Track all model serving and rollback activities

## Troubleshooting

### Common Issues

1. **Rollback Not Triggered**
   - Verify alert policies are configured correctly
   - Check Cloud Function logs for errors
   - Ensure rollback SA has `aiplatform.admin` role

2. **Insufficient Statistical Significance**
   - Increase A/B test duration (e.g., 2 weeks instead of 1)
   - Ensure sufficient traffic (>10K requests/day)
   - Consider smaller effect sizes

3. **High Canary Latency**
   - Check model complexity and resource allocation
   - Consider increasing machine type
   - Review model optimization

## Architecture Comparison

| Category | Description |
|----------|-------------|
| **Architecture Name** | A/B Testing & Canary Deployments |
| **GCP Services Used** | Vertex AI Endpoints, Cloud Monitoring, BigQuery, Cloud Functions |
| **Flow Summary** | Canary (1%) → Increase (10%) → A/B Test (50%) → Full Rollout (100%) |
| **ML Lifecycle Stage** | Model Deployment & Validation |
| **Advantages** | Safe deployment, business validation, automated rollback |
| **Disadvantages** | Requires sufficient traffic, longer deployment time |
| **Scalability** | Millions of requests/sec |
| **Security Controls** | IAM, Audit Logs, Private Networking |
| **Cost Strategy** | No infrastructure duplication |
| **Best Use Cases** | User-facing models (recommendations, search, fraud detection) |

## Open Source Alternatives

### Seldon Core
- **Description**: Open-source ML deployment platform with A/B testing
- **Pros**: Kubernetes-native, supports canary and A/B tests
- **Cons**: You manage infrastructure

### KServe (formerly KFServing)
- **Description**: Kubernetes-based model serving with traffic splitting
- **Pros**: Open-source, integrates with Kubeflow
- **Cons**: Complex setup, you manage infrastructure

## Best Practices

✅ **Gradual Rollout**: Start with 1% traffic, gradually increase
✅ **Monitor Business Metrics**: Track revenue, engagement (not just accuracy)
✅ **Statistical Validation**: Use hypothesis testing to validate improvements
✅ **Automated Rollback**: Configure alerts to trigger rollback if metrics degrade
✅ **Sufficient Sample Size**: Ensure A/B test has enough data for statistical significance

## Next Steps

1. Deploy the infrastructure using Terraform
2. Upload Model A and Model B to Vertex AI Model Registry
3. Deploy both models to the endpoint with traffic split
4. Monitor metrics in the dashboard
5. Perform statistical analysis after sufficient data collection
6. Make rollout decision based on A/B test results

---

<div align="center">

### 🌟 Star this repository if you find it helpful!

Made with ❤️ by [Jaydeep Gohel](https://jaydeepgohel.com)

</div>
