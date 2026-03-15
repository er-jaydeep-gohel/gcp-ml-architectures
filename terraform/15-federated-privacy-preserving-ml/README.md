# Federated & Privacy-Preserving ML Architecture

This directory contains the Terraform implementation and sample application for the **Federated & Privacy-Preserving ML Architecture**.

## Architecture Overview

**Privacy-first ML architecture** using **Federated Learning** and **Differential Privacy** to train models on decentralized data without centralizing sensitive information, enabling GDPR/HIPAA compliance and cross-organizational collaboration.

### High-Level Diagram

```
┌────────────────────────────────────────────────────────────────────────────────────────────────────────┐
│                                    FEDERATED LEARNING WORKFLOW                                         │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Central Server (GKE with Confidential Computing)                                                │  │
│  │  • Global Model (Round 0): Randomly initialized or pre-trained                                   │  │
│  │  • Stored in GCS (encrypted with CMEK)                                                           │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
│                                         │                                                             │
│                                         │ Distribute Model                                            │
│                                         ▼                                                             │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Device Selection: Select 100 devices out of 1 million (0.01%)                                   │  │
│  │  Criteria: Battery > 50%, Wi-Fi connected, Idle                                                  │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
│                                         │                                                             │
│           ┌─────────────────────────────┼─────────────────────────────┐                               │
│           │                             │                             │                               │
│           ▼                             ▼                             ▼                               │
│  ┌────────────────┐           ┌────────────────┐           ┌────────────────┐                        │
│  │  Device 1      │           │  Device 2      │           │  Device 100    │                        │
│  │  Local Data:   │           │  Local Data:   │           │  Local Data:   │                        │
│  │  • 1,000 msgs  │           │  • 1,500 msgs  │           │  • 800 msgs    │                        │
│  │  Training:     │           │  Training:     │           │  Training:     │                        │
│  │  • Download    │           │  • Download    │           │  • Download    │                        │
│  │    global model│           │    global model│           │    global model│                        │
│  │  • Train on    │           │  • Train on    │           │  • Train on    │                        │
│  │    local data  │           │    local data  │           │    local data  │                        │
│  │  • Compute     │           │  • Compute     │           │  • Compute     │                        │
│  │    gradient Δ₁ │           │    gradient Δ₂ │           │    gradient Δ₁₀₀│                       │
│  └────────┬───────┘           └────────┬───────┘           └────────┬───────┘                        │
│           │ Upload Δ₁                  │ Upload Δ₂                  │ Upload Δ₁₀₀                     │
│           │ (encrypted)                │ (encrypted)                │ (encrypted)                     │
│           └────────────────────────────┼────────────────────────────┘                                │
│                                        │                                                             │
│                                        ▼                                                             │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Secure Aggregation (Confidential Computing TEE)                                                 │  │
│  │  • Decrypt gradients (only inside TEE)                                                           │  │
│  │  • Compute average: Δ_avg = (Δ₁ + Δ₂ + ... + Δ₁₀₀) / 100                                        │  │
│  │  • Add Differential Privacy noise: Δ_avg + Noise(σ=0.01)                                        │  │
│  │  • Server NEVER sees individual gradients                                                        │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
│                                         │                                                             │
│                                         ▼                                                             │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Model Update: Global Model (Round 1) = Global Model (Round 0) + Δ_avg                          │  │
│  │  Repeat for 100 rounds                                                                            │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────────────────────────────────────────────┘
```

## When to Use

✅ **Use this architecture when:**
- You have **sensitive data** (medical, financial, personal messages)
- You need **GDPR/HIPAA compliance** (data minimization, privacy by design)
- You have **data silos** across organizations (hospitals, banks, telcos)
- You want to **train on user devices** (mobile phones, IoT devices)
- You need **cross-border ML** without data transfer

❌ **Do NOT use this architecture when:**
- Your data is **not sensitive** (public datasets)
- You can **centralize data** without privacy concerns
- You have **low device count** (<1,000 devices)

## Implementation Details

### Terraform Resources

- **Networking**: VPC, Subnet with secondary ranges for GKE, Private Service Access (PSA)
- **Storage**: GCS buckets for global models and encrypted gradients
- **BigQuery**: Dataset and tables for training rounds, device metrics, and model updates
- **GKE**: Private cluster with Confidential Computing enabled for secure aggregation
- **Monitoring**: Alert policies for device participation and dashboard
- **IAM**: Least-privilege service accounts with Workload Identity

### Security Features

- **Data Minimization**: Raw data never leaves devices/organizations
- **Differential Privacy**: Gaussian noise added to gradients (ε=1.0)
- **Secure Aggregation**: Gradients encrypted before upload, decrypted only in TEE
- **Confidential Computing**: GKE nodes with Confidential VMs for secure aggregation
- **Workload Identity**: GKE pods use IAM service accounts (no static credentials)
- **Private Networking**: All traffic via PSA (no public IPs)
- **CMEK Encryption**: All data at rest encrypted with customer-managed keys

## How to Deploy

### Prerequisites

1. GCP Project with billing enabled
2. Required APIs enabled:
   - Kubernetes Engine API
   - Compute Engine API
   - Cloud Storage API
   - BigQuery API
   - Cloud Monitoring API
   - Service Networking API

3. Terraform >= 1.5.0 installed

### Deployment Steps

1. **Initialize Terraform**:
   ```bash
   cd terraform/15-federated-privacy-preserving-ml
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

The `app/` directory contains a Python script to simulate federated learning.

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
     --models-bucket MODELS_BUCKET \
     --dataset-id DATASET_ID \
     --num-devices 100 \
     --num-rounds 5 \
     --epsilon 1.0
   ```

### What the Test App Does

1. **Initializes Global Model**: Creates random model weights
2. **Simulates Device Training**: Generates local gradients for 100 devices
3. **Aggregates with DP**: Computes average gradient and adds Gaussian noise
4. **Updates Global Model**: Applies aggregated gradient to global model
5. **Records Metrics**: Stores training rounds and device metrics in BigQuery

## Workflow

1. **Initialization**: Upload global model to GCS (encrypted with CMEK)
2. **Device Selection**: Select devices based on battery, Wi-Fi, and idle status
3. **Model Distribution**: Send global model to selected devices
4. **Local Training**: Each device trains on local data (5 epochs)
5. **Gradient Encryption**: Devices encrypt gradients before upload
6. **Secure Aggregation**: TEE decrypts, averages, and adds DP noise to gradients
7. **Model Update**: Update global model with aggregated gradient
8. **Repeat**: Iterate for 100 rounds until convergence

## Cost Estimation

### Monthly Costs (1M devices, 100 rounds)

| Service | Usage | Estimated Cost |
|---------|-------|----------------|
| GKE Cluster | 1 node (n2d-standard-4) | ~$120/month |
| Confidential Computing | Premium for TEE | ~$30/month |
| Cloud Storage | 100GB models + gradients | $2/month |
| BigQuery Storage | 10GB metrics | $0.20/month |
| Cloud KMS | 1 key | $1/month |
| **Total** | | **~$155/month** |

### Cost Optimization Tips

- **Device Compute**: Training happens on user devices (free compute)
- **No Data Transfer**: No bandwidth costs for raw data upload
- **Gradient Compression**: Reduce gradient size by 10x

## Networking Model

### Private Service Access (PSA)

All GKE and BigQuery traffic uses private IP addresses via PSA:
- VPC peering with Google services
- No public IPs for GKE nodes
- Private connectivity for BigQuery

### GKE Private Cluster

- Private nodes (no public IPs)
- Private master endpoint (accessible via VPN/Cloud Shell)
- Secondary IP ranges for pods and services

### Security

- **Workload Identity**: GKE pods use IAM service accounts
- **Confidential Computing**: TEE for secure aggregation
- **CMEK**: Customer-managed encryption keys for all data
- **Audit Logs**: Track all training activities

## GCP Services Used

| Service | Purpose |
|---------|---------|
| **GKE** | Federated learning orchestration with Confidential Computing |
| **Cloud Storage** | Global model storage (encrypted) |
| **BigQuery** | Training metrics and device participation tracking |
| **Cloud KMS** | Customer-managed encryption keys |
| **Cloud Monitoring** | Training progress and device participation alerts |
| **VPC** | Private networking for all services |

## Troubleshooting

### Common Issues

1. **Low Device Participation**
   - Verify device selection criteria (battery, Wi-Fi)
   - Check network connectivity
   - Review device eligibility logs

2. **Privacy Budget Exceeded**
   - Reduce number of training rounds
   - Increase epsilon (weaker privacy)
   - Use privacy accounting tools

3. **Slow Convergence**
   - Increase number of devices per round
   - Adjust learning rate
   - Use FedProx instead of FedAvg

## Architecture Comparison

| Category | Description |
|----------|-------------|
| **Architecture Name** | Federated & Privacy-Preserving ML |
| **GCP Services Used** | GKE, Cloud Storage, BigQuery, Confidential Computing, KMS |
| **Flow Summary** | Distribute Model → Local Training → Secure Aggregation → Update Global Model |
| **ML Lifecycle Stage** | Model Training (Privacy-Preserving) |
| **Advantages** | Privacy, GDPR/HIPAA compliance, no data centralization |
| **Disadvantages** | Slower convergence, complex orchestration |
| **Scalability** | Millions of devices |
| **Security Controls** | Differential Privacy, Secure Aggregation, TEE, Workload Identity |
| **Cost Strategy** | No data transfer costs, free device compute |
| **Best Use Cases** | Mobile keyboards, healthcare (cross-hospital), finance (cross-bank) |

## Open Source Alternatives

### TensorFlow Federated (TFF)
- **Description**: Open-source federated learning framework
- **Pros**: Free, flexible, integrates with TensorFlow
- **Cons**: You manage infrastructure and orchestration

### PySyft
- **Description**: Privacy-preserving ML library
- **Pros**: Supports federated learning, differential privacy, secure aggregation
- **Cons**: Research-oriented, less production-ready

### Flower
- **Description**: Federated learning framework
- **Pros**: Framework-agnostic (PyTorch, TensorFlow, JAX)
- **Cons**: You manage infrastructure

## Best Practices

✅ **Use Differential Privacy**: Add noise to gradients (ε=1.0)
✅ **Secure Aggregation**: Encrypt gradients, use TEE
✅ **Device Selection**: Only train on devices with battery and Wi-Fi
✅ **Model Compression**: Use quantization to reduce model size
✅ **Privacy Accounting**: Track cumulative privacy budget across rounds
✅ **Robust Aggregation**: Use median instead of mean to handle malicious devices

## Next Steps

1. Deploy the infrastructure using Terraform
2. Configure GKE cluster for federated learning orchestration
3. Implement device-side training logic
4. Set up secure aggregation in Confidential Computing TEE
5. Monitor device participation and model convergence
6. Validate privacy guarantees with membership inference attacks

---

<div align="center">

### 🌟 Star this repository if you find it helpful!

Made with ❤️ by [Jaydeep Gohel](https://jaydeepgohel.com)

</div>
