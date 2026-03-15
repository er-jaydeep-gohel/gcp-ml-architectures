# Graph ML & Graph Neural Networks (GNNs) Architecture

This directory contains the Terraform implementation and sample application for the **Graph ML & Graph Neural Networks (GNNs) Architecture**.

## Architecture Overview

**Graph-based ML architecture** using **Graph Neural Networks (GNNs)** on **Vertex AI** to model relational data (social networks, knowledge graphs, fraud rings, molecular structures). This architecture uses **BigQuery Graph**, **Vertex AI**, and **PyTorch Geometric** to build, store, and train on graph-structured data.

### High-Level Diagram

```
┌────────────────────────────────────────────────────────────────────────────────────────────────────────┐
│                                    GRAPH DATA PREPARATION                                              │
│                                                                                                        │
│  Raw Data (Nodes & Edges) → BigQuery Graph (Graph Representation)                                     │
│  • Nodes Table: Users (id, features)                                                                  │
│  • Edges Table: Friendships (source, dest, weight)                                                    │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  BigQuery Graph                                                                                  │  │
│  │  ┌────────────────────────────────────────────────────────────────────────────────────────────┐  │  │
│  │  │  GRAPH social_network                                                                      │  │  │
│  │  │  NODE TABLE users (age, location, interests)                                               │  │  │
│  │  │  EDGE TABLE friendships (date, weight)                                                     │  │  │
│  │  └────────────────────────────────────────────────────────────────────────────────────────────┘  │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────────────────────────────────────────────┘
                                          │
┌─────────────────────────────────────────▼─────────────────────────────────────────────────────────────┐
│                                    GNN TRAINING                                                        │
│                                                                                                        │
│  Feature Engineering:                                                                                 │
│  • Extract node features (age, location)                                                              │
│  • Compute graph features (degree, centrality)                                                        │
│                                                                                                        │
│  Vertex AI Training (PyTorch Geometric):                                                              │
│  • Architecture: Graph Convolutional Network (GCN)                                                    │
│  • Layers: GraphConv → GraphConv → Classification                                                     │
│  • Hardware: NVIDIA T4 GPU (10x faster)                                                               │
│  • Output: Node embeddings & trained model                                                            │
└────────────────────────────────────────────────────────────────────────────────────────────────────────┘
                                          │
┌─────────────────────────────────────────▼─────────────────────────────────────────────────────────────┐
│                                    GNN INFERENCE                                                       │
│                                                                                                        │
│  Vertex AI Endpoint:                                                                                  │
│  • Serve predictions for new nodes/edges                                                              │
│                                                                                                        │
│  Use Case 1: Node Classification                                                                      │
│  • Predict user interests based on friends' interests                                                 │
│  • Input: User features + Friend connections                                                          │
│  • Output: [Sports: 0.8, Tech: 0.6]                                                                   │
│                                                                                                        │
│  Use Case 2: Link Prediction                                                                          │
│  • Recommend new friends                                                                              │
│  • Input: User embedding                                                                              │
│  • Output: Recommended User IDs (high similarity)                                                     │
└────────────────────────────────────────────────────────────────────────────────────────────────────────┘
```

## When to Use

✅ **Use this architecture when:**
- Your data has **explicit relationships** (social networks, knowledge graphs)
- You need to **predict node properties** (fraud detection, user classification)
- You need to **predict links** (recommendations)
- You need to **classify graphs** (molecular properties)
- Traditional ML **ignores relationships**

❌ **Do NOT use this architecture when:**
- Your data is **tabular with no relationships**
- Your graph is **too large** (>100M nodes) - GNNs don't scale well
- You can **solve the problem without graphs** (simpler is better)

## Implementation Details

### Terraform Resources

- **Networking**: VPC, Subnet, Private Service Access (PSA)
- **Storage**: GCS buckets for graph data and models (CMEK encrypted)
- **BigQuery**: Dataset with tables for nodes, edges, embeddings, and predictions
- **Vertex AI**: Endpoint for GNN inference
- **IAM**: Least-privilege service accounts for training and serving
- **Monitoring**: Dashboard for training status and prediction latency

### Graph ML Workflow

1.  **Data Ingestion**: Store nodes and edges in BigQuery tables
2.  **Feature Engineering**: Compute graph statistics (degree, centrality)
3.  **Training**: Train GCN model using PyTorch Geometric on Vertex AI (GPU)
4.  **Inference**: Deploy model to Vertex AI Endpoint for real-time predictions
5.  **Analysis**: Store embeddings and predictions in BigQuery for analysis

## How to Deploy

### Prerequisites

1.  GCP Project with billing enabled
2.  Required APIs enabled:
    -   Vertex AI API
    -   Cloud Storage API
    -   BigQuery API
    -   Cloud Monitoring API
    -   Service Networking API
3.  Terraform >= 1.5.0 installed

### Deployment Steps

1.  **Initialize Terraform**:
    ```bash
    cd terraform/19-graph-ml-gnns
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

The `app/` directory contains a Python script to simulate the Graph ML workflow.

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
      --dataset-id DATASET_ID \
      --num-users 100
    ```

### What the Test App Does

1.  **Creates Sample Graph**: Generates random users (nodes) and friendships (edges)
2.  **Computes Features**: Calculates node degree (number of friends)
3.  **Simulates Training**: Simulates GNN training metrics (loss, accuracy)
4.  **Node Classification**: Predicts user interests based on friends
5.  **Link Prediction**: Recommends new friends based on interest similarity

## Cost Estimation

### Monthly Costs (Example Workload)

| Component | Configuration | Estimated Cost |
|-----------|---------------|----------------|
| Vertex AI Training | 10 hours/month (T4 GPU) | $10 |
| Vertex AI Endpoint | 1 node (n1-standard-2) | $50 |
| BigQuery | 100 GB storage + queries | $5 |
| Cloud Storage | 50 GB standard | $1 |
| **Total** | | **~$66/month** |

**Cost Optimization**:
- Use **Graph Sampling** to reduce memory usage
- Use **Spot Instances** for training (60-70% cheaper)
- Scale endpoint to zero when not in use (if supported)

## Networking Model

### Private Service Access (PSA)

All Vertex AI traffic uses private IP addresses via PSA:
-   VPC peering with Google services
-   No public IPs for Vertex AI endpoints
-   Secure communication between VPC and managed services

### Security

-   **IAM**: Service accounts with least-privilege roles
-   **CMEK**: Customer-managed encryption keys for all data
-   **Encryption**: TLS in transit, CMEK at rest
-   **VPC**: Private network for all resources

## GCP Services Used

| Service | Purpose |
|---------|---------|
| **BigQuery** | Store graph data (nodes, edges) and embeddings |
| **Vertex AI Training** | Train GNN models using PyTorch Geometric |
| **Vertex AI Prediction** | Serve GNN models for inference |
| **Cloud Storage** | Store raw data and model artifacts |
| **Cloud KMS** | Manage encryption keys |
| **Cloud Monitoring** | Monitor training jobs and endpoint latency |

## Troubleshooting

### Common Issues

1.  **OOM Errors**: Graph is too large for GPU memory
    -   Solution: Use graph sampling (NeighborLoader) or mini-batch training
2.  **Poor Accuracy**: GNN is overfitting or underfitting
    -   Solution: Add regularization (dropout), use more layers, or add more features
3.  **Slow Training**: CPU bottleneck
    -   Solution: Ensure data loading is efficient, use GPU

## Architecture Comparison

| Category | Description |
|----------|-------------|
| **Architecture Name** | Graph ML & Graph Neural Networks |
| **GCP Services Used** | BigQuery, Vertex AI, GCS |
| **Flow Summary** | Graph Data → Feature Engineering → GNN Training → Inference |
| **ML Lifecycle Stage** | Training & Inference (Graph Data) |
| **Advantages** | Models relationships, higher accuracy for connected data |
| **Disadvantages** | Complex, scaling limits (>100M nodes) |
| **Scalability** | Graph sampling, mini-batch training |
| **Security Controls** | IAM, CMEK, Private Networking |
| **Cost Strategy** | GPU training, graph sampling |
| **Best Use Cases** | Social networks, fraud detection, recommendations |

## Open Source Alternatives

### PyTorch Geometric
-   **Description**: Geometric Deep Learning extension library for PyTorch
-   **Pros**: Comprehensive, easy to use, state-of-the-art models
-   **Cons**: Requires managing infrastructure

### DGL (Deep Graph Library)
-   **Description**: Python package for deep learning on graphs
-   **Pros**: Framework agnostic (PyTorch, TensorFlow, MXNet)
-   **Cons**: Requires managing infrastructure

## Best Practices

✅ **Use Graph Sampling**: Train on subgraphs to handle large graphs
✅ **GPU Training**: Use GPUs for significant speedup
✅ **Feature Engineering**: Extract rich node and edge features
✅ **Regularization**: Use dropout to prevent overfitting
✅ **Monitoring**: Track training loss and prediction latency

---

<div align="center">

### 🌟 Star this repository if you find it helpful!

Made with ❤️ by [Jaydeep Gohel](https://jaydeepgohel.com)

</div>
