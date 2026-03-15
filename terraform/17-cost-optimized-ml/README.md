# Cost-Optimized ML Architecture

This directory contains the Terraform implementation and sample application for the **Cost-Optimized ML Architecture**.

## Architecture Overview

**Cost-efficient ML architecture** using **Spot VMs**, **autoscaling**, **model compression**, and **storage lifecycle policies** to reduce ML infrastructure costs by 60-80% while maintaining performance through FinOps principles.

### High-Level Diagram

```
┌────────────────────────────────────────────────────────────────────────────────────────────────────────┐
│                                    COST-OPTIMIZED TRAINING                                             │
│                                                                                                        │
│  Vertex AI Training (Spot VMs)                                                                        │
│  • Machine Type: n1-highmem-8 (Spot)                                                                  │
│  • On-Demand Cost: $0.50/hour                                                                         │
│  • Spot Cost: $0.15/hour (70% cheaper)                                                                │
│  • Savings: $0.35/hour                                                                                │
│                                                                                                        │
│  Preemption Handling:                                                                                 │
│  • Checkpoint every 10 minutes to GCS                                                                 │
│  • If preempted, resume from last checkpoint                                                          │
│  • Expected preemptions: 1-2 per 10-hour job (adds 10-20 min overhead)                               │
│                                                                                                        │
│  Additional Optimizations:                                                                            │
│  • Mixed Precision Training (FP16): 2x faster, 50% less memory                                        │
│  • Gradient Accumulation: Use smaller batch size → cheaper VMs                                        │
│  • Early Stopping: Stop if validation loss doesn't improve for 3 epochs                              │
└────────────────────────────────────────────────────────────────────────────────────────────────────────┘
                                          │
┌─────────────────────────────────────────▼─────────────────────────────────────────────────────────────┐
│                                    MODEL COMPRESSION                                                   │
│                                                                                                        │
│  Original Model: 1 GB (FP32), 100ms latency, $500/month serving cost                                  │
│                                                                                                        │
│  Compression Techniques:                                                                              │
│  1. Quantization (FP32 → INT8): 4x smaller, 2-4x faster, <1% accuracy drop                           │
│  2. Pruning (remove 50% weights): 2x smaller, 1.5x faster, <2% accuracy drop                         │
│  3. Knowledge Distillation: 10x smaller, 5x faster, 3-5% accuracy drop                               │
│                                                                                                        │
│  Compressed Model: 100 MB, 20ms latency, $50/month serving cost (10x cheaper!)                        │
└────────────────────────────────────────────────────────────────────────────────────────────────────────┘
                                          │
┌─────────────────────────────────────────▼─────────────────────────────────────────────────────────────┐
│                                    COST-OPTIMIZED SERVING                                              │
│                                                                                                        │
│  Vertex AI Endpoint (Autoscaling)                                                                     │
│  • Min Nodes: 0 (scale to zero during off-peak)                                                       │
│  • Max Nodes: 10                                                                                      │
│  • Target CPU: 70%                                                                                    │
│                                                                                                        │
│  Traffic Pattern:                                                                                     │
│  • Peak Hours (9am-5pm): 1000 req/sec → 10 nodes                                                      │
│  • Off-Peak (5pm-9am): 0 req/sec → 0 nodes (scale to zero)                                           │
│                                                                                                        │
│  Cost: $240/month (vs $720/month without autoscaling) → 67% savings                                   │
└────────────────────────────────────────────────────────────────────────────────────────────────────────┘
                                          │
┌─────────────────────────────────────────▼─────────────────────────────────────────────────────────────┐
│                                    STORAGE OPTIMIZATION                                                │
│                                                                                                        │
│  Cloud Storage Lifecycle Policies:                                                                    │
│  • Age 0-30 days: Standard Storage ($0.020/GB/month) ← Active training                               │
│  • Age 30-90 days: Nearline Storage ($0.010/GB/month) ← Recent experiments                           │
│  • Age 90+ days: Coldline Storage ($0.004/GB/month) ← Archive                                        │
│                                                                                                        │
│  BigQuery Cost Optimization:                                                                          │
│  • Partition tables by date (query only recent partitions)                                           │
│  • Cluster tables by frequently queried columns (reduces data scanned by 50-80%)                     │
│  • Use materialized views (pre-compute aggregations)                                                 │
└────────────────────────────────────────────────────────────────────────────────────────────────────────┘
```

## When to Use

✅ **Use this architecture when:**
- You have **high ML costs** (>$10K/month)
- You want to **reduce costs by 60-80%**
- You have **batch training workloads** (can tolerate preemptions)
- You have **variable inference traffic** (can scale to zero)
- You need **cost visibility** (which models cost the most?)

❌ **Do NOT use this architecture when:**
- **Cost is not a concern**
- You need **guaranteed SLAs** (spot VMs can be preempted)
- You have **constant high traffic** (autoscaling to zero won't help)

## Implementation Details

### Terraform Resources

- **Networking**: VPC, Subnet, Private Service Access (PSA)
- **Storage**: GCS buckets with lifecycle policies (Standard → Nearline → Coldline)
- **BigQuery**: Partitioned and clustered tables for cost-efficient queries
- **Vertex AI**: Endpoint with autoscaling to zero
- **Monitoring**: Cost tracking dashboard and high-cost alerts
- **IAM**: Least-privilege service accounts for training and serving

### Cost Optimization Features

- **Spot VMs**: 60-90% cheaper than on-demand for training
- **Checkpointing**: Resume training after preemptions
- **Autoscaling**: Scale to 0 replicas during off-peak hours
- **Storage Lifecycle**: Automatic tiering to cheaper storage classes
- **BigQuery Partitioning**: Query only recent data (365x cheaper)
- **BigQuery Clustering**: Reduce data scanned by 50-80%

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
   cd terraform/17-cost-optimized-ml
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

The `app/` directory contains a Python script to simulate cost-optimized training.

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
     --model-name test_model \
     --use-spot
   ```

### What the Test App Does

1. **Simulates Spot VM Training**: Trains for 10 epochs with simulated preemptions
2. **Records Cost Metrics**: Logs training costs to BigQuery
3. **Simulates Model Compression**: Demonstrates quantization, pruning, distillation
4. **Calculates Savings**: Shows total cost savings vs on-demand

## Workflow

1. **Training**: Use Spot VMs with checkpointing every 10 minutes
2. **Preemption Handling**: Automatically resume from last checkpoint
3. **Model Compression**: Quantize (FP32 → INT8), prune (50% weights), distill (10x smaller)
4. **Serving**: Deploy compressed model with autoscaling to zero
5. **Storage**: Lifecycle policies move old data to cheaper tiers
6. **Monitoring**: Track costs per model, team, and resource type

## Cost Estimation

### Monthly Costs (Example Workload)

| Component | Without Optimization | With Optimization | Savings |
|-----------|---------------------|-------------------|---------|
| Training (10 jobs) | $50 | $15 | 70% |
| Serving | $720 | $240 | 67% |
| Storage (10TB) | $200 | $74 | 63% |
| **Total** | **$970** | **$329** | **66%** |

### Cost Optimization Summary

- **Training**: 70% savings (Spot VMs)
- **Serving**: 67% savings (autoscaling)
- **Storage**: 63% savings (lifecycle policies)
- **Overall**: 60-80% cost reduction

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
- **Cost Controls**: IAM restrictions on expensive resources

## GCP Services Used

| Service | Purpose |
|---------|---------|
| **Vertex AI Training** | Spot VMs for cost-efficient training |
| **Vertex AI Endpoints** | Autoscaling to zero for cost-efficient serving |
| **Cloud Storage** | Lifecycle policies for automatic tiering |
| **BigQuery** | Partitioned and clustered tables for cost-efficient queries |
| **Cloud KMS** | Customer-managed encryption keys |
| **Cloud Monitoring** | Cost tracking and high-cost alerts |

## Troubleshooting

### Common Issues

1. **Spot VM Preemptions**
   - Enable checkpointing every 10 minutes
   - Verify automatic resume works
   - Expect 1-2 preemptions per 10-hour job

2. **Autoscaling Lag**
   - Set min nodes to 1 (not 0) for critical services
   - Configure appropriate CPU target (70%)

3. **Model Compression Degrades Accuracy**
   - Test compressed model before deployment
   - Accept 3-5% accuracy drop for 10x cost savings

## Architecture Comparison

| Category | Description |
|----------|-------------|
| **Architecture Name** | Cost-Optimized ML Architecture |
| **GCP Services Used** | Vertex AI (Spot VMs), Autoscaling, GCS Lifecycle, BigQuery Partitioning |
| **Flow Summary** | Spot Training → Model Compression → Autoscaling Serving → Storage Tiering |
| **ML Lifecycle Stage** | All Stages (Training, Serving, Storage) |
| **Advantages** | 60-80% cost reduction |
| **Disadvantages** | Spot VM preemptions, autoscaling lag, compression accuracy drop |
| **Scalability** | Same as standard architecture |
| **Security Controls** | IAM, CMEK, Private Networking |
| **Cost Strategy** | Spot VMs, autoscaling, compression, storage lifecycle |
| **Best Use Cases** | Cost-sensitive workloads, batch training, variable traffic |

## Open Source Alternatives

### TensorFlow Model Optimization Toolkit
- **Description**: Open-source model compression library
- **Pros**: Free, supports quantization, pruning, clustering
- **Cons**: You implement compression yourself

### ONNX Runtime
- **Description**: Optimized inference engine
- **Pros**: Free, 2-10x faster inference
- **Cons**: You manage deployment

## Best Practices

✅ **Use Spot VMs**: For training (not serving)
✅ **Enable Checkpointing**: Resume training after preemptions
✅ **Compress Models**: Use quantization, pruning, distillation
✅ **Autoscale**: Scale inference to zero during off-peak
✅ **Track Costs**: Use labels to track costs per model/team
✅ **Storage Lifecycle**: Move old data to cheaper tiers
✅ **Partition BigQuery**: Query only recent data
✅ **Cluster BigQuery**: Reduce data scanned

## Next Steps

1. Deploy the infrastructure using Terraform
2. Configure Spot VM training jobs with checkpointing
3. Compress models using quantization and pruning
4. Deploy compressed model with autoscaling to zero
5. Monitor cost dashboard and optimize further
6. Set up cost alerts for budget overruns

---

<div align="center">

### 🌟 Star this repository if you find it helpful!

Made with ❤️ by [Jaydeep Gohel](https://jaydeepgohel.com)

</div>
