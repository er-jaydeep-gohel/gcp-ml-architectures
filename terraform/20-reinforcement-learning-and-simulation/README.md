# Reinforcement Learning & Simulation Architecture

This directory contains the Terraform implementation and sample application for the **Reinforcement Learning (RL) & Simulation Architecture**.

## Architecture Overview

**Reinforcement Learning (RL) architecture** using **Vertex AI** and **simulation environments** to train agents that learn optimal policies through trial-and-error interaction with environments. This architecture supports use cases like robotics control, game AI, resource optimization, and autonomous systems.

### High-Level Diagram

```
┌────────────────────────────────────────────────────────────────────────────────────────────────────────┐
│                                    RL TRAINING WORKFLOW                                                │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Simulation Environment (e.g., Robot Arm)                                                        │  │
│  │  • State: [arm_pos, obj_pos]                                                                     │  │
│  │  • Action: [move_left, move_right]                                                               │  │
│  │  • Reward: +10 (success), -1 (step)                                                              │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
│                                         │                                                             │
│                                         ▼                                                             │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Distributed Simulation (Compute Engine / Vertex AI)                                             │  │
│  │  • Run N parallel simulations                                                                    │  │
│  │  • Collect experiences (state, action, reward, next_state)                                       │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
│                                         │                                                             │
│                                         ▼                                                             │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Replay Buffer (Cloud Storage)                                                                   │  │
│  │  • Store experiences for training                                                                │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
│                                         │                                                             │
│                                         ▼                                                             │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  RL Agent Training (Vertex AI Training - GPU)                                                    │  │
│  │  • Algorithm: PPO / DQN / SAC                                                                    │  │
│  │  • Update Policy Network using experiences                                                       │  │
│  │  • Log metrics to Vertex AI TensorBoard                                                          │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
│                                         │                                                             │
│                                         ▼                                                             │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Deployment (Vertex AI Endpoint)                                                                 │  │
│  │  • Serve trained policy for inference                                                            │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────────────────────────────────────────────┘
```

## When to Use

✅ **Use this architecture when:**
-   You have **sequential decision-making** problems (robotics, games).
-   You can **simulate the environment**.
-   You have a **reward signal** (no labeled data).
-   You need **long-term optimization**.

❌ **Do NOT use this architecture when:**
-   You have **labeled data** (use supervised learning).
-   You **can't simulate** the environment.
-   You don't have a **clear reward signal**.

## Implementation Details

### Terraform Resources

-   **Networking**: VPC, Subnet, Private Service Access (PSA).
-   **Storage**:
    -   `replay-buffer`: Bucket for storing experiences.
    -   `checkpoints`: Bucket for model checkpoints.
    -   `logs`: Bucket for TensorBoard logs.
    -   **Cloud KMS**: CMEK encryption for all buckets.
-   **Vertex AI**:
    -   **TensorBoard**: Managed TensorBoard instance for visualization.
    -   **Endpoint**: Private endpoint for serving the policy.
-   **IAM**: Least-privilege service accounts for training and serving.
-   **Monitoring**: Dashboard for training status and latency.

### RL Workflow

1.  **Simulation**: Run simulations to collect experiences.
2.  **Storage**: Save experiences to GCS (Replay Buffer).
3.  **Training**: Train RL agent on Vertex AI (GPU) using collected experiences.
4.  **Logging**: Visualize reward and loss on Vertex AI TensorBoard.
5.  **Deployment**: Deploy trained policy to Vertex AI Endpoint.

## How to Deploy

### Prerequisites

1.  GCP Project with billing enabled.
2.  Required APIs enabled:
    -   Vertex AI API
    -   Cloud Storage API
    -   Cloud Monitoring API
    -   Service Networking API
3.  Terraform >= 1.5.0 installed.

### Deployment Steps

1.  **Initialize Terraform**:
    ```bash
    cd terraform/20-reinforcement-learning-and-simulation
    terraform init
    ```

2.  **Configure Variables**:
    ```bash
    cp terraform.tfvars.example terraform.tfvars
    # Edit terraform.tfvars with your values
    ```

3.  **Review Plan**:
    ```bash
    terraform plan
    ```

4.  **Apply**:
    ```bash
    terraform apply
    ```

5.  **Note Outputs**:
    ```bash
    terraform output
    ```

## Testing with Sample App

The `app/` directory contains a Python script to simulate the RL workflow.

### Setup

1.  **Install Dependencies**:
    ```bash
    cd app
    pip install -r requirements.txt
    ```

2.  **Run the Test App**:
    ```bash
    python main.py \
      --project-id YOUR_PROJECT_ID \
      --bucket-replay REPLAY_BUCKET_NAME \
      --bucket-checkpoints CHECKPOINTS_BUCKET_NAME
    ```

### What the Test App Does

1.  **Simulates Environment**: Runs a simple simulated environment (e.g., random rewards).
2.  **Collects Experience**: Generates state-action-reward tuples.
3.  **Simulates Training**: Runs a mock training loop.
4.  **Logs Metrics**: Prints episode rewards (simulating TensorBoard logging).
5.  **Saves Checkpoints**: Simulates saving model checkpoints to GCS.

## Cost Estimation

### Monthly Costs (Example Workload)

| Component | Configuration | Estimated Cost |
|-----------|---------------|----------------|
| Vertex AI Training | 20 hours/month (T4 GPU) | ~$20 |
| Vertex AI Endpoint | 1 node (n1-standard-2) | ~$50 |
| Cloud Storage | 100 GB standard | ~$2 |
| Vertex AI TensorBoard | Monthly fee | ~$300 (Enterprise) / Free (Standard) |
| **Total** | | **~$372/month** |

**Cost Optimization**:
-   Use **Spot VMs** for simulation and training.
-   Scale endpoint to zero when not in use.
-   Delete old checkpoints and replay buffers.

## Networking Model

### Private Service Access (PSA)

All Vertex AI traffic uses private IP addresses via PSA:
-   VPC peering with Google services.
-   No public IPs for Vertex AI endpoints.
-   Secure communication between VPC and managed services.

## Security

-   **IAM**: Service accounts with least-privilege roles.
-   **CMEK**: Customer-managed encryption keys for all data.
-   **Encryption**: TLS in transit, CMEK at rest.
-   **VPC**: Private network for all resources.

## GCP Services Used

| Service | Purpose |
|---------|---------|
| **Vertex AI Training** | Train RL agents (GPU) |
| **Vertex AI Endpoint** | Serve trained policies |
| **Vertex AI TensorBoard** | Visualize training metrics |
| **Cloud Storage** | Store replay buffer and checkpoints |
| **Cloud KMS** | Manage encryption keys |
| **Cloud Monitoring** | Monitor infrastructure |

## Troubleshooting

### Common Issues

1.  **Training Instability**: RL is notoriously unstable.
    -   Solution: Tune hyperparameters, use stable algorithms (PPO, SAC).
2.  **Slow Simulation**: Data collection is the bottleneck.
    -   Solution: Parallelize simulation (distributed training).
3.  **OOM Errors**: Replay buffer too large.
    -   Solution: Use GCS-backed replay buffer or reduce buffer size.

## Architecture Comparison

| Category | Description |
|----------|-------------|
| **Architecture Name** | Reinforcement Learning & Simulation |
| **GCP Services Used** | Vertex AI, GCS, TensorBoard |
| **Flow Summary** | Simulation → Experience → Training → Deployment |
| **ML Lifecycle Stage** | Model Training (RL) |
| **Advantages** | Learns from interaction, no labeled data needed |
| **Disadvantages** | Slow training, complex setup |
| **Scalability** | Distributed simulation |
| **Security Controls** | IAM, CMEK, Private Networking |
| **Cost Strategy** | Spot VMs |
| **Best Use Cases** | Robotics, Games, Optimization |

## Open Source Alternatives

### Stable Baselines3
-   **Description**: Reliable implementations of RL algorithms (PyTorch).
-   **Pros**: Easy to use, well-tested.
-   **Cons**: You manage infrastructure.

### Ray RLlib
-   **Description**: Scalable RL library.
-   **Pros**: Distributed training, supports many algorithms.
-   **Cons**: Complex setup.

## Best Practices

✅ **Use Simulation**: Train in simulation first.
✅ **Distributed Training**: Parallelize data collection.
✅ **Checkpointing**: Save frequently.
✅ **Reward Shaping**: Design rewards carefully.

---

<div align="center">

### 🌟 Star this repository if you find it helpful!

Made with ❤️ by [Jaydeep Gohel](https://jaydeepgohel.com)

</div>
