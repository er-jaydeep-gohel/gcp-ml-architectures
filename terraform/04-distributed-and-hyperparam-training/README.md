# Distributed Training & Hyperparameter Optimization - Terraform Implementation

This directory contains the complete Terraform implementation for the **GCP Distributed Training & Hyperparameter Optimization Architecture** using Vertex AI Training, Vizier, and multi-node GPU clusters.

## Architecture Overview

This architecture provides high-performance distributed training with automated hyperparameter optimization using Bayesian methods, enabling training of large-scale models across multiple GPUs/TPUs.

### High-Level Diagram

```
┌────────────────────────────────────────────────────────────────────────────────────────────────────────┐
│                                    HYPERPARAMETER OPTIMIZATION LAYER                                   │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Vertex AI Vizier (Optimization Service)                                                         │  │
│  │                                                                                                  │  │
│  │  ┌────────────────────────────────────────────────────────────────────────────────────────────┐  │  │
│  │  │  Study Configuration:                                                                      │  │  │
│  │  │  • Parameters: learning_rate [1e-5, 1e-2], batch_size [16, 128], layers [3, 10]           │  │  │
│  │  │  • Metric: val_accuracy (MAXIMIZE)                                                         │  │  │
│  │  │  • Algorithm: Bayesian Optimization                                                        │  │  │
│  │  │  • Early Stopping: Enabled (stop if no improvement in 5 epochs)                            │  │  │
│  │  └────────────────────────────────────────────────────────────────────────────────────────────┘  │  │
│  │                                                                                                  │  │
│  │  Trial 1: lr=0.001, bs=32  →  acc=0.85                                                           │  │
│  │  Trial 2: lr=0.01, bs=64   →  acc=0.82  (Stopped Early)                                          │  │
│  │  Trial 3: lr=0.0005, bs=32 →  acc=0.88  ✓ Best                                                   │  │
│  └──────────────────────────────────┬───────────────────────────────────────────────────────────────┘  │
│                                     │ Suggest Parameters                                              │
└─────────────────────────────────────┼─────────────────────────────────────────────────────────────────┘
                                      │
┌─────────────────────────────────────▼─────────────────────────────────────────────────────────────────┐
│                                    DISTRIBUTED TRAINING CLUSTER                                        │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Vertex AI Training Job (Multi-Node Cluster)                                                     │  │
│  │                                                                                                  │  │
│  │  ┌────────────────┐         ┌────────────────┐         ┌────────────────┐                       │  │
│  │  │  Master Node   │         │  Worker Node 1 │         │  Worker Node N │                       │  │
│  │  │  (Chief)       │         │                │         │                │                       │  │
│  │  │  ┌──────────┐  │         │  ┌──────────┐  │         │  ┌──────────┐  │                       │  │
│  │  │  │ 4x A100  │  │         │  │ 4x A100  │  │         │  │ 4x A100  │  │                       │  │
│  │  │  │ 80GB GPU │  │         │  │ 80GB GPU │  │         │  │ 80GB GPU │  │                       │  │
│  │  │  └──────────┘  │         │  └──────────┘  │         │  └──────────┘  │                       │  │
│  │  │                │         │                │         │                │                       │  │
│  │  │  • Coordinates │         │  • Computes    │         │  • Computes    │                       │  │
│  │  │  • Checkpoints │         │    gradients   │         │    gradients   │                       │  │
│  │  └────────┬───────┘         └────────┬───────┘         └────────┬───────┘                       │  │
│  │           │                          │                          │                               │  │
│  │           └──────────────────────────┼──────────────────────────┘                               │  │
│  │                                      │                                                          │  │
│  │                                      ▼                                                          │  │
│  │                          ┌────────────────────────┐                                             │  │
│  │                          │   Reduction Server     │                                             │  │
│  │                          │   (Gradient AllReduce) │                                             │  │
│  │                          │   • Aggregates grads   │                                             │  │
│  │                          │   • Broadcasts updates │                                             │  │
│  │                          └────────────────────────┘                                             │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
│                                      │                                                                │
└──────────────────────────────────────┼────────────────────────────────────────────────────────────────┘
                                       │
┌──────────────────────────────────────▼────────────────────────────────────────────────────────────────┐
│                                    STORAGE & OBSERVABILITY                                             │
│                                                                                                        │
│  ┌────────────────────┐         ┌────────────────────┐         ┌────────────────────┐                 │
│  │  Cloud Storage     │         │  Vertex AI         │         │  Vertex AI         │                 │
│  │                    │         │  TensorBoard       │         │  Experiments       │                 │
│  │  • Checkpoints     │         │                    │         │                    │                 │
│  │    (every 100 steps)│        │  • Loss curves     │         │  • Trial params    │                 │
│  │  • Model artifacts │         │  • GPU utilization │         │  • Metrics history │                 │
│  │  • Training logs   │         │  • Histograms      │         │  • Best model      │                 │
│  └────────────────────┘         └────────────────────┘         └────────────────────┘                 │
└────────────────────────────────────────────────────────────────────────────────────────────────────────┘
```

## When to Use

✅ **Use this architecture when:**
- Your model doesn't fit in a single GPU (>80GB parameters or activations)
- Training takes >24 hours on a single machine and you need to accelerate
- You need to tune complex hyperparameters (learning rate schedule, architecture choices)
- You are training foundation models (LLMs, Diffusion Models)
- You need to run hundreds of experiments to find the best configuration

❌ **Do NOT use this architecture when:**
- Your model trains in <1 hour on a single GPU (overhead not worth it)
- You have a small dataset (<10K examples)
- You are doing exploratory analysis (use notebooks first)
- Your model is embarrassingly parallel (train 100 independent models; just launch 100 jobs)

## Implementation Details

### Terraform Resources

- **VPC**: Private network with Cloud NAT
- **Artifact Registry**: Docker repository for training images
- **GCS Buckets**: Checkpoints, models, data, and TensorBoard logs
- **Vertex AI TensorBoard**: Real-time visualization
- **KMS**: Customer Managed Encryption Keys
- **IAM**: Service accounts for training and Vizier

### Security Features

- **Encryption**: All data at rest encrypted with CMEK (KMS)
- **Private Connectivity**: VPC with Private Google Access
- **IAM**: Granular service account permissions
- **Container Scanning**: Artifact Registry scans images for vulnerabilities
- **Audit Logging**: Enabled for all training executions

### Networking Model

- **VPC**: Custom VPC with single subnet
- **Private IP**: Training jobs use private IPs only
- **Cloud NAT**: Enables internet access for private workers
- **Private Google Access**: Enabled for accessing Google APIs

## How to Deploy

### Prerequisites

1. **GCP Project**: Create or use existing GCP project
2. **Enable Billing**: Ensure billing is enabled
3. **gcloud CLI**: Install and authenticate
4. **Terraform**: Install Terraform >= 1.5.0
5. **GPU Quota**: Request A100 GPU quota in your region

### Deployment Steps

1. **Clone Repository**:
   ```bash
   cd terraform/04-distributed-and-hyperparam-training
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

The `app/` directory contains a Python script to test Vizier and distributed training.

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

### Run Test (Simulation Mode)

```bash
python main.py \
  --project-id YOUR_PROJECT_ID \
  --region us-central1 \
  --service-account $(terraform output -raw training_service_account_email) \
  --network projects/YOUR_PROJECT_ID/global/networks/$(terraform output -raw vpc_name) \
  --checkpoint-bucket $(terraform output -raw bucket_checkpoints_name) \
  --tensorboard-id $(terraform output -raw tensorboard_id) \
  --num-trials 3 \
  --simulate-only
```

### What the Test Does

1. **Creates** a Vertex AI Vizier study with hyperparameter search space
2. **Requests** 3 trial suggestions from Vizier
3. **Simulates** training metrics (or submits actual distributed jobs)
4. **Reports** metrics back to Vizier
5. **Identifies** the best hyperparameter configuration

## Cost Estimation

### Monthly Cost (Typical Dev Environment)

| Service | Usage | Cost |
|---------|-------|------|
| **Vertex AI Training (A100)** | 20 hours/month (1 GPU) | ~$600 |
| **Vertex AI Training (A100)** | 20 hours/month (4 GPUs distributed) | ~$2,400 |
| **Vertex AI Vizier** | 50 trials | ~$5 |
| **TensorBoard** | 1 instance | ~$10 |
| **GCS** | 500 GB Standard | ~$10 |
| **Artifact Registry** | 20 GB storage | ~$2 |
| **VPC** | Cloud NAT | ~$30 |
| **KMS** | 5 keys, 10K operations | ~$1 |
| **Total (Single GPU)** | | **~$658/month** |
| **Total (4 GPU Distributed)** | | **~$2,458/month** |

### Production Cost Optimization

- Enable **Early Stopping** in Vizier (save 50%+ on bad trials)
- Use **Spot/Preemptible VMs** for workers (70% savings)
- Implement **Checkpointing** every 5 minutes for Spot instances
- **Right-size** machine types (don't over-provision RAM)
- Use **Mixed Precision** training for 2-3x speedup

## Security Considerations

### Data Protection

- **CMEK**: All data encrypted with customer-managed keys
- **VPC-SC**: (Optional) Add VPC Service Controls perimeter
- **Secret Manager**: Store API keys and credentials securely
- **Audit Logs**: Enable data access logs for compliance

### Access Control

- **Service Accounts**: Separate SAs for training and Vizier
- **Least Privilege**: Minimal IAM permissions per service
- **Container Scanning**: Automatic vulnerability scanning

### Network Security

- **Private IP**: Training jobs have no public IPs
- **Cloud NAT**: Controlled internet egress
- **Firewall Rules**: Internal communication only

## Open Source Alternatives

### Ray Tune
- **Description**: Hyperparameter tuning library
- **Pros**: Integrates with any framework, supports advanced algorithms (PBT)
- **Cons**: You manage infrastructure (Ray cluster on GKE)
- **GCP Alternative**: Vertex AI Vizier (managed)

### Optuna
- **Description**: Lightweight hyperparameter optimization
- **Pros**: Simple API, framework-agnostic
- **Cons**: No managed service, you run it yourself
- **GCP Alternative**: Vertex AI Vizier

### Horovod
- **Description**: Distributed training framework (Uber)
- **Pros**: Works on any cluster (on-prem, AWS, GCP)
- **Cons**: Manual cluster setup, no hyperparameter tuning built-in
- **GCP Alternative**: Vertex AI Training

### DeepSpeed / Megatron
- **Description**: State-of-the-art for LLMs (100B+ parameters)
- **Pros**: 3D parallelism, cutting-edge techniques
- **Cons**: Complex setup, requires deep expertise
- **GCP Alternative**: Vertex AI Training (simpler)

## Troubleshooting

### Terraform Errors

**Error**: `Error creating TensorBoard: API not enabled`
- **Solution**: Enable Vertex AI API: `gcloud services enable aiplatform.googleapis.com`

**Error**: `Quota exceeded for resource 'NVIDIA_A100_GPUS'`
- **Solution**: Request GPU quota increase in GCP console

### Application Errors

**Error**: `google.auth.exceptions.DefaultCredentialsError`
- **Solution**: Run `gcloud auth application-default login`

**Error**: `Training job failed: Out of memory`
- **Solution**: Reduce batch size or enable gradient accumulation

**Error**: `Gradient explosion: NaN loss`
- **Solution**: Enable gradient clipping, lower learning rate

## Clean Up

To destroy all resources:

```bash
terraform destroy
```

**Warning**: This will delete all checkpoints and models. Ensure you have backups if needed.

## Next Steps

1. **Build Training Container**: Create Docker image with your training code
2. **Implement Checkpointing**: Save state every 100-500 steps
3. **Enable Reduction Server**: For clusters >16 GPUs
4. **Configure Early Stopping**: Set up Vizier early stopping rules
5. **Monitor GPU Utilization**: Ensure >80% GPU usage

## Additional Resources

- [Vertex AI Training Documentation](https://cloud.google.com/vertex-ai/docs/training/overview)
- [Vertex AI Vizier Documentation](https://cloud.google.com/vertex-ai/docs/vizier/overview)
- [Distributed Training Best Practices](https://cloud.google.com/vertex-ai/docs/training/distributed-training)
- [Reduction Server Guide](https://cloud.google.com/vertex-ai/docs/training/reduction-server)
- [TensorBoard Integration](https://cloud.google.com/vertex-ai/docs/experiments/tensorboard-overview)

---

<div align="center">

### 🌟 Star this repository if you find it helpful!

Made with ❤️ by [Jaydeep Gohel](https://jaydeepgohel.com)

</div>
