# 17. Cost-Optimized ML Architecture

## Summary

**Cost-efficient ML architecture** using **Spot VMs**, **preemptible training**, **model compression**, and **autoscaling** to reduce ML infrastructure costs by 60-80% while maintaining performance. This architecture applies FinOps principles to every stage of the ML lifecycle: training, serving, storage, and data processing.

---

## Intent / Problem

**Problem**: ML infrastructure is expensive:
*   **Training Costs**: Training large models costs $10K-$1M per run (GPUs are expensive).
*   **Serving Costs**: Real-time inference requires always-on infrastructure ($5K-$50K/month).
*   **Storage Costs**: Storing TBs of training data, models, and logs costs $1K-$10K/month.
*   **Wasted Resources**: Over-provisioned infrastructure runs at 20% utilization.
*   **No Cost Visibility**: Teams don't know which models/experiments cost the most.

**Intent**: Reduce ML costs by:
*   **Spot VMs**: Use preemptible VMs for training (60-90% cheaper than on-demand).
*   **Model Compression**: Reduce model size by 10x (quantization, pruning, distillation).
*   **Autoscaling**: Scale inference infrastructure to zero during off-peak hours.
*   **Storage Optimization**: Use cheaper storage tiers (Nearline, Coldline) for old data.
*   **Cost Visibility**: Track costs per model, experiment, and team.

---

## When to Use

✅ **Use this architecture when:**
*   You have **high ML costs** (>$10K/month).
*   You want to **reduce costs by 60-80%** without sacrificing performance.
*   You have **batch training workloads** (can tolerate preemptions).
*   You have **variable inference traffic** (can scale to zero during off-peak).
*   You need **cost visibility** (which models cost the most?).

❌ **Do NOT use this architecture when:**
*   **Cost is not a concern** (unlimited budget).
*   You need **guaranteed SLAs** (spot VMs can be preempted).
*   You have **constant high traffic** (autoscaling to zero won't help).

---

## Google Cloud Architecture Framework Mapping

### Operational Excellence ✅
*   **Automation**: Automated spot VM management, autoscaling.
*   **Monitoring**: Cost tracking per model, experiment, team.

### Security ✅
*   **IAM**: Control who can create expensive resources.

### Reliability ✅
*   **Checkpointing**: Save training checkpoints to resume after preemptions.

### Cost Optimization ✅
*   **Spot VMs**: 60-90% cheaper than on-demand.
*   **Model Compression**: 10x smaller models = 10x cheaper serving.
*   **Autoscaling**: Scale to zero during off-peak.
*   **Storage Tiering**: Use Nearline/Coldline for old data.

### Performance Efficiency ✅
*   **Quantization**: Faster inference (INT8 vs FP32).

---

## Vertex AI Best Practices Mapping

✅ **Use Spot VMs**: For training (not serving).
✅ **Enable Checkpointing**: Resume training after preemptions.
✅ **Compress Models**: Use quantization, pruning, distillation.
✅ **Autoscale**: Scale inference to zero during off-peak.
✅ **Track Costs**: Use labels to track costs per model/team.

---

## GCP Services Used

| Service | Purpose | Configuration |
| :--- | :--- | :--- |
| **Vertex AI Training (Spot VMs)** | Cost-Efficient Training | Use spot VMs (60-90% cheaper). |
| **Vertex AI Prediction (Autoscaling)** | Cost-Efficient Serving | Scale to 0 nodes during off-peak. |
| **Cloud Storage (Lifecycle Policies)** | Cost-Efficient Storage | Move old data to Nearline/Coldline. |
| **BigQuery (Partitioning)** | Cost-Efficient Queries | Partition tables by date to reduce scan costs. |
| **Cloud Monitoring** | Cost Tracking | Track costs per model, experiment, team. |

---

## Architecture Diagram (ASCII)

```
┌────────────────────────────────────────────────────────────────────────────────────────────────────────┐
│                                    COST-OPTIMIZED TRAINING                                             │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Vertex AI Training (Spot VMs)                                                                   │  │
│  │  ┌────────────────────────────────────────────────────────────────────────────────────────────┐  │  │
│  │  │  Machine Type: n1-highmem-8 (Spot)                                                         │  │  │
│  │  │  • On-Demand Cost: $0.50/hour                                                              │  │  │
│  │  │  • Spot Cost:      $0.15/hour (70% cheaper)                                                │  │  │
│  │  │  • Savings:        $0.35/hour                                                              │  │  │
│  │  │                                                                                            │  │  │
│  │  │  Training Job:                                                                             │  │  │
│  │  │  • Duration: 10 hours                                                                      │  │  │
│  │  │  • On-Demand Cost: $5.00                                                                   │  │  │
│  │  │  • Spot Cost:      $1.50                                                                   │  │  │
│  │  │  • Savings:        $3.50 (70%)                                                             │  │  │
│  │  │                                                                                            │  │  │
│  │  │  Preemption Handling:                                                                      │  │  │
│  │  │  • Checkpoint every 10 minutes to GCS                                                      │  │  │
│  │  │  • If preempted, resume from last checkpoint                                               │  │  │
│  │  │  • Expected preemptions: 1-2 per 10-hour job (adds 10-20 min overhead)                    │  │  │
│  │  └────────────────────────────────────────────────────────────────────────────────────────────┘  │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
│                                                                                                        │
│  Additional Training Optimizations:                                                                   │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  1. Mixed Precision Training (FP16 instead of FP32):                                            │  │
│  │     • 2x faster training                                                                         │  │
│  │     • 50% less memory                                                                            │  │
│  │     • Same accuracy                                                                              │  │
│  │  2. Gradient Accumulation:                                                                       │  │
│  │     • Use smaller batch size (less memory) → cheaper VMs                                         │  │
│  │  3. Early Stopping:                                                                              │  │
│  │     • Stop training if validation loss doesn't improve for 3 epochs                             │  │
│  │     • Saves 20-30% of training time                                                              │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────────────────────────────────────────────┘
                                          │
┌─────────────────────────────────────────▼─────────────────────────────────────────────────────────────┐
│                                    MODEL COMPRESSION                                                   │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Original Model:                                                                                 │  │
│  │  • Size: 1 GB (FP32 weights)                                                                     │  │
│  │  • Latency: 100ms (p99)                                                                          │  │
│  │  • Serving Cost: $500/month (4 nodes × $125/month)                                               │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
│                                         │                                                             │
│                                         │ Apply Compression                                           │
│                                         ▼                                                             │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Compression Techniques:                                                                         │  │
│  │  ┌────────────────────────────────────────────────────────────────────────────────────────────┐  │  │
│  │  │  1. Quantization (FP32 → INT8):                                                            │  │  │
│  │  │     • Reduce model size by 4x (1 GB → 250 MB)                                              │  │  │
│  │  │     • 2-4x faster inference                                                                │  │  │
│  │  │     • Accuracy drop: <1%                                                                   │  │  │
│  │  │                                                                                            │  │  │
│  │  │  2. Pruning (remove 50% of weights):                                                       │  │  │
│  │  │     • Reduce model size by 2x (250 MB → 125 MB)                                            │  │  │
│  │  │     • 1.5x faster inference                                                                │  │  │
│  │  │     • Accuracy drop: <2%                                                                   │  │  │
│  │  │                                                                                            │  │  │
│  │  │  3. Knowledge Distillation (train small model to mimic large model):                      │  │  │
│  │  │     • Reduce model size by 10x (1 GB → 100 MB)                                             │  │  │
│  │  │     • 5x faster inference                                                                  │  │  │
│  │  │     • Accuracy drop: 3-5%                                                                  │  │  │
│  │  └────────────────────────────────────────────────────────────────────────────────────────────┘  │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
│                                         │                                                             │
│                                         ▼                                                             │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Compressed Model:                                                                               │  │
│  │  • Size: 100 MB (10x smaller)                                                                    │  │
│  │  • Latency: 20ms (5x faster)                                                                     │  │
│  │  • Serving Cost: $50/month (1 node × $50/month) ← 10x cheaper!                                  │  │
│  │  • Accuracy: 95% → 92% (3% drop, acceptable for most use cases)                                 │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────────────────────────────────────────────┘
                                          │
┌─────────────────────────────────────────▼─────────────────────────────────────────────────────────────┐
│                                    COST-OPTIMIZED SERVING                                              │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Vertex AI Endpoint (Autoscaling)                                                                │  │
│  │  ┌────────────────────────────────────────────────────────────────────────────────────────────┐  │  │
│  │  │  Autoscaling Configuration:                                                                │  │  │
│  │  │  • Min Nodes: 0 (scale to zero during off-peak)                                            │  │  │
│  │  │  • Max Nodes: 10                                                                           │  │  │
│  │  │  • Target CPU: 70%                                                                         │  │  │
│  │  │                                                                                            │  │  │
│  │  │  Traffic Pattern:                                                                          │  │  │
│  │  │  • Peak Hours (9am-5pm):   1000 req/sec → 10 nodes                                        │  │  │
│  │  │  • Off-Peak (5pm-9am):     0 req/sec   → 0 nodes (scale to zero)                          │  │  │
│  │  │                                                                                            │  │  │
│  │  │  Cost Calculation:                                                                         │  │  │
│  │  │  • Peak Hours:   8 hours × 10 nodes × $0.10/hour = $8.00/day                              │  │  │
│  │  │  • Off-Peak:    16 hours × 0 nodes  × $0.10/hour = $0.00/day                              │  │  │
│  │  │  • Total:       $8.00/day × 30 days = $240/month                                           │  │  │
│  │  │                                                                                            │  │  │
│  │  │  Without Autoscaling (always 10 nodes):                                                    │  │  │
│  │  │  • Cost: 24 hours × 10 nodes × $0.10/hour × 30 days = $720/month                          │  │  │
│  │  │  • Savings with Autoscaling: $480/month (67%)                                              │  │  │
│  │  └────────────────────────────────────────────────────────────────────────────────────────────┘  │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────────────────────────────────────────────┘
                                          │
┌─────────────────────────────────────────▼─────────────────────────────────────────────────────────────┐
│                                    STORAGE OPTIMIZATION                                                │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Cloud Storage Lifecycle Policies                                                                │  │
│  │  ┌────────────────────────────────────────────────────────────────────────────────────────────┐  │  │
│  │  │  Data Type: Training Datasets                                                              │  │  │
│  │  │  • Age 0-30 days:   Standard Storage ($0.020/GB/month) ← Active training                  │  │  │
│  │  │  • Age 30-90 days:  Nearline Storage ($0.010/GB/month) ← Recent experiments               │  │  │
│  │  │  • Age 90+ days:    Coldline Storage ($0.004/GB/month) ← Archive                          │  │  │
│  │  │                                                                                            │  │  │
│  │  │  Example: 10 TB of training data                                                           │  │  │
│  │  │  • Without Lifecycle: 10 TB × $0.020/GB = $200/month                                       │  │  │
│  │  │  • With Lifecycle:                                                                         │  │  │
│  │  │    - 1 TB (active):  $20/month                                                             │  │  │
│  │  │    - 3 TB (recent):  $30/month                                                             │  │  │
│  │  │    - 6 TB (archive): $24/month                                                             │  │  │
│  │  │    - Total:          $74/month                                                             │  │  │
│  │  │  • Savings: $126/month (63%)                                                               │  │  │
│  │  └────────────────────────────────────────────────────────────────────────────────────────────┘  │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  BigQuery Cost Optimization                                                                      │  │
│  │  ┌────────────────────────────────────────────────────────────────────────────────────────────┐  │  │
│  │  │  1. Partition Tables by Date:                                                              │  │  │
│  │  │     • Query only recent partitions (not full table)                                        │  │  │
│  │  │     • Example: Query 1 day of data instead of 1 year → 365x cheaper                        │  │  │
│  │  │  2. Cluster Tables by Frequently Queried Columns:                                          │  │  │
│  │  │     • Reduces data scanned by 50-80%                                                       │  │  │
│  │  │  3. Use Materialized Views:                                                                │  │  │
│  │  │     • Pre-compute aggregations (no need to scan raw data every time)                       │  │  │
│  │  └────────────────────────────────────────────────────────────────────────────────────────────┘  │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────────────────────────────────────────────┘
```

---

## Detailed Flow Explanation

### Phase 1: Cost-Optimized Training
1.  **Spot VMs**: Use spot VMs for training (60-90% cheaper than on-demand).
2.  **Checkpointing**: Save training checkpoints every 10 minutes to GCS.
3.  **Preemption Handling**: If spot VM is preempted, automatically resume from last checkpoint.
4.  **Mixed Precision**: Use FP16 instead of FP32 (2x faster, 50% less memory).
5.  **Early Stopping**: Stop training if validation loss doesn't improve for 3 epochs.

### Phase 2: Model Compression
1.  **Quantization**: Convert FP32 weights to INT8 (4x smaller, 2-4x faster).
2.  **Pruning**: Remove 50% of weights (2x smaller, 1.5x faster).
3.  **Knowledge Distillation**: Train a small model to mimic a large model (10x smaller, 5x faster).

### Phase 3: Cost-Optimized Serving
1.  **Autoscaling**: Configure Vertex AI Endpoint to scale to 0 nodes during off-peak hours.
2.  **Traffic Pattern**: Peak hours (9am-5pm) → 10 nodes. Off-peak (5pm-9am) → 0 nodes.
3.  **Savings**: 67% cost reduction compared to always-on infrastructure.

### Phase 4: Storage Optimization
1.  **Lifecycle Policies**: Automatically move old data to cheaper storage tiers:
    *   0-30 days: Standard ($0.020/GB/month).
    *   30-90 days: Nearline ($0.010/GB/month).
    *   90+ days: Coldline ($0.004/GB/month).
2.  **BigQuery Optimization**:
    *   Partition tables by date.
    *   Cluster tables by frequently queried columns.
    *   Use materialized views.

---

## Security Design

### Access Control
*   **IAM**: Restrict who can create expensive resources (e.g., large GPU VMs).

---

## Data Governance & Lineage

### Cost Tracking
*   **Labels**: Tag resources with labels (model_name, team, experiment_id) to track costs.

---

## Monitoring & Observability

### Cost Metrics
*   **Cost per Model**: Track costs per model (training + serving).
*   **Cost per Team**: Track costs per team.
*   **Cost Trends**: Identify cost spikes and optimize.

---

## Scalability & Cost

### Cost Optimization Summary
*   **Training**: 70% savings (spot VMs).
*   **Serving**: 67% savings (autoscaling).
*   **Storage**: 63% savings (lifecycle policies).
*   **Overall**: 60-80% cost reduction.

---

## Compliance & Reliability

### Reliability
*   **Checkpointing**: Ensures training can resume after preemptions.

---

## Failure Modes & Mitigations

| Failure Mode | Impact | Probability | Mitigation |
| :--- | :--- | :--- | :--- |
| Spot VM Preemption | Training interrupted | High | Checkpointing, automatic resume |
| Autoscaling Lag | Slow response to traffic spikes | Low | Set min nodes to 1 (not 0) for critical services |
| Model Compression Degrades Accuracy | Lower model quality | Medium | Test compressed model, accept 3-5% accuracy drop |

---

## Testing Strategy

### Cost Tests
*   **Spot VM Test**: Verify checkpointing works (manually preempt VM).
*   **Autoscaling Test**: Verify scaling to zero works (send zero traffic).

### Compression Tests
*   **Accuracy Test**: Verify compressed model accuracy is acceptable.

---

## Best Practices Checklist

*   ✅ **Use Spot VMs**: For training (not serving).
*   ✅ **Enable Checkpointing**: Resume training after preemptions.
*   ✅ **Compress Models**: Use quantization, pruning, distillation.
*   ✅ **Autoscale**: Scale inference to zero during off-peak.
*   ✅ **Track Costs**: Use labels to track costs per model/team.
*   ✅ **Storage Lifecycle**: Move old data to cheaper tiers.

---

## Alternatives & Tradeoffs

### Alternative 1: Reserved Instances
*   **Pros**: 30-50% cheaper than on-demand (guaranteed capacity).
*   **Cons**: 1-3 year commitment. Less flexible than spot VMs.
*   **Tradeoff**: Use spot VMs for flexibility; use reserved instances for predictable workloads.

### Alternative 2: Serverless Inference (Cloud Run)
*   **Pros**: Scales to zero automatically, pay per request.
*   **Cons**: Cold start latency (1-5 seconds).
*   **Tradeoff**: Use Vertex AI for low latency; use Cloud Run for cost optimization.

---

## Open Source Alternatives

### TensorFlow Model Optimization Toolkit
*   **Description**: Open-source model compression library.
*   **Pros**: Free, supports quantization, pruning, clustering.
*   **Cons**: You implement compression yourself.

### ONNX Runtime
*   **Description**: Optimized inference engine.
*   **Pros**: Free, 2-10x faster inference.
*   **Cons**: You manage deployment.

---

## Architecture Comparison Table

| Category | Description |
| :--- | :--- |
| **Architecture Name** | Cost-Optimized ML Architecture |
| **GCP Services Used** | Vertex AI (Spot VMs), Autoscaling, GCS Lifecycle, BigQuery Partitioning |
| **Flow Summary** | Spot Training → Model Compression → Autoscaling Serving → Storage Tiering |
| **ML Lifecycle Stage** | All Stages (Training, Serving, Storage) |
| **Advantages** | 60-80% cost reduction |
| **Disadvantages** | Spot VM preemptions, autoscaling lag, compression accuracy drop |
| **Scalability** | Same as standard architecture |
| **Security Controls** | IAM |
| **Cost Strategy** | Spot VMs, autoscaling, compression, storage lifecycle |
| **Best Use Cases** | Cost-sensitive workloads, batch training, variable traffic |
| **Multi-region Options** | Use spot VMs in cheapest regions |
| **Open Source Alternatives** | TensorFlow Model Optimization, ONNX Runtime |

---

<div align="center">

### 🌟 Star this repository if you find it helpful!

Made with ❤️ by [Jaydeep Gohel](https://jaydeepgohel.com)

</div>
