# Online Inference & Low-Latency Serving - Terraform Implementation

This directory contains the complete Terraform implementation for the **GCP Online Inference & Low-Latency Serving Architecture** using Vertex AI Prediction with autoscaling, traffic splitting, and monitoring.

## Architecture Overview

This architecture provides production-grade model serving with millisecond latency, auto-scaling, and zero-downtime deployments using canary and blue-green strategies.

### High-Level Diagram

```
┌────────────────────────────────────────────────────────────────────────────────────────────────────────┐
│                                          CLIENT LAYER                                                  │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Client Applications                                                                             │  │
│  │  • Mobile App (iOS/Android)                                                                      │  │
│  │  • Web Frontend (React/Vue)                                                                      │  │
│  │  • Backend Service (Python/Java)                                                                 │  │
│  └──────────────────────────────────────┬───────────────────────────────────────────────────────────┘  │
│                                         │ HTTPS/gRPC Request                                          │
└─────────────────────────────────────────┼─────────────────────────────────────────────────────────────┘
                                          │
┌─────────────────────────────────────────▼─────────────────────────────────────────────────────────────┐
│                                    GLOBAL LOAD BALANCING                                               │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Cloud Load Balancer (Global HTTPS)                                                              │  │
│  │  • SSL Termination                                                                               │  │
│  │  • Geographic Routing (route to nearest region)                                                  │  │
│  │  • DDoS Protection                                                                               │  │
│  └──────────────────────────────────────┬───────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────┼─────────────────────────────────────────────────────────────┘
                                          │
┌─────────────────────────────────────────▼─────────────────────────────────────────────────────────────┐
│                                    VERTEX AI ENDPOINT (REGIONAL)                                       │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Endpoint: "fraud-detection-prod"                                                                │  │
│  │                                                                                                  │  │
│  │  ┌────────────────────────────────┐         ┌────────────────────────────────┐                  │  │
│  │  │  Deployment: Model v1 (90%)    │         │  Deployment: Model v2 (10%)    │                  │  │
│  │  │  ┌──────────────────────────┐  │         │  ┌──────────────────────────┐  │                  │  │
│  │  │  │  Container (TF Serving)  │  │         │  │  Container (TF Serving)  │  │                  │  │
│  │  │  │  • Model: fraud_v1.pb    │  │         │  │  • Model: fraud_v2.pb    │  │                  │  │
│  │  │  │  • Machine: n1-standard-4│  │         │  │  • Machine: n1-standard-4│  │                  │  │
│  │  │  │  • GPU: NVIDIA T4        │  │         │  │  • GPU: NVIDIA T4        │  │                  │  │
│  │  │  └──────────────────────────┘  │         │  └──────────────────────────┘  │                  │  │
│  │  │                                │         │                                │                  │  │
│  │  │  Replicas: 3-10 (Autoscaling)  │         │  Replicas: 1-2 (Autoscaling)   │                  │  │
│  │  └────────────────────────────────┘         └────────────────────────────────┘                  │  │
│  │                                                                                                  │  │
│  │  Traffic Split Logic:                                                                            │  │
│  │  • 90% of requests → Model v1                                                                    │  │
│  │  • 10% of requests → Model v2 (Canary)                                                           │  │
│  └──────────────────────────────────────┬───────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────┼─────────────────────────────────────────────────────────────┘
                                          │
┌─────────────────────────────────────────▼─────────────────────────────────────────────────────────────┐
│                                    MONITORING & LOGGING                                                │
│                                                                                                        │
│  ┌────────────────────┐         ┌────────────────────┐         ┌────────────────────┐                 │
│  │  Cloud Monitoring  │         │  Cloud Logging     │         │  BigQuery          │                 │
│  │                    │         │                    │         │  (Payload Logs)    │                 │
│  │  • Latency (P50/95)│         │  • Error logs      │         │                    │                 │
│  │  • QPS             │         │  • Request traces  │         │  • Input features  │                 │
│  │  • Error rate      │         │  • Audit logs      │         │  • Predictions     │                 │
│  │  • GPU utilization │         │                    │         │  • Timestamps      │                 │
│  └────────────────────┘         └────────────────────┘         └────────────────────┘                 │
│                                                                          │                             │
│                                                                          ▼                             │
│                                                                 ┌────────────────────┐                 │
│                                                                 │  Drift Detection   │                 │
│                                                                 │  (Vertex Monitoring)│                 │
│                                                                 └────────────────────┘                 │
└────────────────────────────────────────────────────────────────────────────────────────────────────────┘
```

## When to Use

✅ **Use this architecture when:**
- You need real-time predictions (fraud detection, recommendations, dynamic pricing)
- Traffic is variable and unpredictable (need auto-scaling)
- You require high availability (99.9%+ uptime SLA)
- You need to A/B test multiple model versions simultaneously
- You want managed infrastructure (no manual VM patching)

❌ **Do NOT use this architecture when:**
- **Batch Scoring**: You can wait hours for results (use Vertex Batch Prediction)
- **Extreme Latency**: You need <5ms latency (use on-device inference or custom Redis)
- **Static Traffic**: You have constant, predictable load (a single VM might be cheaper)

## Implementation Details

### Terraform Resources

- **VPC**: Private network with Cloud NAT
- **Vertex AI Endpoint**: Managed serving endpoint with autoscaling
- **Artifact Registry**: Docker repository for serving containers
- **GCS Buckets**: Models and logs
- **BigQuery**: Payload logging for drift detection
- **KMS**: Customer Managed Encryption Keys
- **IAM**: Service accounts for serving

### Security Features

- **Encryption**: All data at rest encrypted with CMEK (KMS)
- **Private Connectivity**: VPC with Private Google Access
- **IAM**: Granular service account permissions
- **TLS**: End-to-end encryption for requests/responses
- **Audit Logging**: Enabled for all API calls

### Networking Model

- **VPC**: Custom VPC with single subnet
- **Private Endpoint**: Optional private service connect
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
   cd terraform/05-online-inference-low-latency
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

The `app/` directory contains a Python script to deploy and test model serving.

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
  --endpoint-id $(terraform output -raw endpoint_id) \
  --bucket-models $(terraform output -raw bucket_models_name) \
  --machine-type n1-standard-4 \
  --min-replicas 1 \
  --max-replicas 10 \
  --num-test-requests 100
```

### What the Test Does

1. **Uploads** a sample model to GCS
2. **Registers** the model in Vertex AI Model Registry
3. **Deploys** the model to the endpoint
4. **Sends** 100 prediction requests
5. **Measures** latency (P50, P95, P99)
6. **Validates** SLA compliance (P95 < 100ms)

## Cost Estimation

### Monthly Cost (Typical Production)

| Service | Usage | Cost |
|---------|-------|------|
| **Vertex AI Prediction (CPU)** | 3 replicas 24/7 (n1-standard-4) | ~$360 |
| **Vertex AI Prediction (GPU)** | 3 replicas 24/7 (T4) | ~$900 |
| **Load Balancer** | Global HTTPS LB | ~$20 |
| **BigQuery** | 100 GB payload logs | ~$5 |
| **GCS** | 50 GB models | ~$1 |
| **Artifact Registry** | 10 GB storage | ~$1 |
| **VPC** | Cloud NAT | ~$30 |
| **KMS** | 5 keys, 10K operations | ~$1 |
| **Total (CPU)** | | **~$418/month** |
| **Total (GPU)** | | **~$958/month** |

### Production Cost Optimization

- Set **min_replica_count=1** for low-traffic models
- Use **CPU-only** instances unless latency requires GPU
- Enable **autoscaling** to scale down during off-peak hours
- Use **Cloud Run** for scale-to-zero (CPU models only)

## Security Considerations

### Data Protection

- **CMEK**: All data encrypted with customer-managed keys
- **VPC-SC**: (Optional) Add VPC Service Controls perimeter
- **TLS**: All traffic encrypted end-to-end
- **Audit Logs**: Enable data access logs for compliance

### Access Control

- **Service Accounts**: Dedicated SA for serving
- **Least Privilege**: Minimal IAM permissions
- **IAM Authentication**: Bearer token required for API calls

### Network Security

- **Private Endpoint**: Optional private service connect
- **Cloud NAT**: Controlled internet egress
- **Firewall Rules**: Internal communication only

## Open Source Alternatives

### TensorFlow Serving (Self-Hosted)
- **Description**: High-performance serving system
- **Pros**: Free, highly optimized
- **Cons**: You manage infrastructure (VMs, load balancers, autoscaling)
- **GCP Alternative**: Vertex AI Prediction (managed)

### TorchServe (Self-Hosted)
- **Description**: Serving framework for PyTorch
- **Pros**: Native PyTorch support
- **Cons**: Less mature than TF Serving, you manage infrastructure
- **GCP Alternative**: Vertex AI Prediction

### Triton Inference Server (Self-Hosted)
- **Description**: NVIDIA's multi-framework serving
- **Pros**: Supports TensorFlow, PyTorch, ONNX, GPU-optimized
- **Cons**: Complex configuration, you manage infrastructure
- **GCP Alternative**: Vertex AI Prediction

### KServe (on Kubernetes)
- **Description**: Serverless ML inference on K8s
- **Pros**: Open-source, cloud-agnostic
- **Cons**: Requires managing K8s cluster
- **GCP Alternative**: Vertex AI Prediction

## Troubleshooting

### Terraform Errors

**Error**: `Error creating Endpoint: API not enabled`
- **Solution**: Enable Vertex AI API: `gcloud services enable aiplatform.googleapis.com`

**Error**: `Error creating KMS KeyRing: Permission denied`
- **Solution**: Ensure you have `roles/cloudkms.admin`

### Application Errors

**Error**: `google.auth.exceptions.DefaultCredentialsError`
- **Solution**: Run `gcloud auth application-default login`

**Error**: `Prediction failed: 503 Service Unavailable`
- **Solution**: Wait for deployment to complete (can take 5-10 minutes)

**Error**: `High latency (P95 > 100ms)`
- **Solution**: Increase machine type, add GPU, or optimize model

## Clean Up

To destroy all resources:

```bash
terraform destroy
```

**Warning**: This will delete the endpoint and all deployments. Ensure you have backups if needed.

## Next Steps

1. **Deploy Real Model**: Replace sample model with actual trained model
2. **Configure Autoscaling**: Tune min/max replicas based on traffic
3. **Enable Request Logging**: Set up BigQuery payload logging
4. **Test Canary Deployment**: Deploy new model to 10% traffic
5. **Set Up Monitoring**: Create dashboards and alerts

## Additional Resources

- [Vertex AI Prediction Documentation](https://cloud.google.com/vertex-ai/docs/predictions/overview)
- [Traffic Splitting Guide](https://cloud.google.com/vertex-ai/docs/predictions/traffic-split)
- [Autoscaling Configuration](https://cloud.google.com/vertex-ai/docs/predictions/autoscaling)
- [Model Monitoring](https://cloud.google.com/vertex-ai/docs/model-monitoring/overview)
- [Best Practices](https://cloud.google.com/vertex-ai/docs/predictions/best-practices)

---

<div align="center">

### 🌟 Star this repository if you find it helpful!

Made with ❤️ by [Jaydeep Gohel](https://jaydeepgohel.com)

</div>
