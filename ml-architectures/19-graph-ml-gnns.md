# 19. Graph ML & Graph Neural Networks (GNNs)

## Summary

**Graph-based ML architecture** using **Graph Neural Networks (GNNs)** on **Vertex AI** to model relational data (social networks, knowledge graphs, fraud rings, molecular structures). This architecture uses **BigQuery Graph**, **Neo4j**, and **PyTorch Geometric** to build, store, and train on graph-structured data, enabling tasks like node classification, link prediction, and graph classification.

---

## Intent / Problem

**Problem**: Traditional ML assumes data is independent (tabular rows), but many real-world problems involve relationships:
*   **Social Networks**: Users are connected (friends, followers). Predicting user behavior requires understanding their network.
*   **Fraud Detection**: Fraudsters form rings (shared devices, addresses). Detecting fraud requires analyzing the entire network.
*   **Knowledge Graphs**: Entities (people, places, products) are connected by relationships. Answering questions requires traversing the graph.
*   **Molecular Chemistry**: Atoms are connected by bonds. Predicting molecular properties requires understanding the graph structure.
*   **Recommendation Systems**: Users interact with items. Recommendations require understanding user-item and item-item relationships.

**Intent**: Model relational data using Graph Neural Networks:
*   **Node Classification**: Predict node properties (e.g., user interests, fraudulent accounts).
*   **Link Prediction**: Predict missing edges (e.g., friend recommendations, product recommendations).
*   **Graph Classification**: Predict graph properties (e.g., molecular toxicity).
*   **Graph Embeddings**: Learn vector representations of nodes/graphs for downstream tasks.

---

## When to Use

✅ **Use this architecture when:**
*   Your data has **explicit relationships** (social networks, knowledge graphs, molecules).
*   You need to **predict node properties** (user classification, fraud detection).
*   You need to **predict links** (recommendations, knowledge graph completion).
*   You need to **classify graphs** (molecular property prediction).
*   Traditional ML **ignores relationships** (treats data as independent).

❌ **Do NOT use this architecture when:**
*   Your data is **tabular with no relationships** (use standard ML).
*   Your graph is **too large** (>100M nodes) - GNNs don't scale well.
*   You can **solve the problem without graphs** (simpler is better).

---

## Google Cloud Architecture Framework Mapping

### Operational Excellence ✅
*   **Managed Services**: Vertex AI for training, BigQuery Graph for graph queries.
*   **Automation**: Automated graph feature engineering.

### Security ✅
*   **IAM**: Control access to graph data.
*   **Encryption**: Encrypt graph data at rest and in transit.

### Reliability ✅
*   **Checkpointing**: Save training checkpoints for long-running GNN training.

### Cost Optimization ✅
*   **Sampling**: Train on graph samples (not the entire graph) to reduce compute.

### Performance Efficiency ✅
*   **GPU Training**: Use GPUs for GNN training (10-100x faster than CPUs).

---

## Vertex AI Best Practices Mapping

✅ **Use Graph Sampling**: Train on subgraphs (not the entire graph) to reduce memory.
✅ **GPU Training**: Use GPUs for GNN training.
✅ **Feature Engineering**: Extract graph features (degree, centrality, clustering coefficient).

---

## GCP Services Used

| Service | Purpose | Configuration |
| :--- | :--- | :--- |
| **BigQuery Graph** | Graph Storage & Queries | Store graph as tables (nodes, edges), query with GRAPH syntax. |
| **Vertex AI Training** | GNN Training | Train PyTorch Geometric models on GPUs. |
| **Vertex AI Prediction** | GNN Serving | Serve node embeddings and predictions. |
| **Cloud Storage** | Graph Data Storage | Store raw graph data (CSV, JSON). |
| **Neo4j (GCE)** | Graph Database (Optional) | For complex graph queries and traversals. |

---

## Architecture Diagram (ASCII)

```
┌────────────────────────────────────────────────────────────────────────────────────────────────────────┐
│                                    GRAPH DATA PREPARATION                                              │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Raw Data (Social Network Example)                                                               │  │
│  │  ┌────────────────────────────────────────────────────────────────────────────────────────────┐  │  │
│  │  │  Users Table:                                                                              │  │  │
│  │  │  ┌────────────────────────────────────────────────────────────────────────────────────┐    │  │  │
│  │  │  │ user_id | age | location | interests                                               │    │  │  │
│  │  │  ├────────────────────────────────────────────────────────────────────────────────────┤    │  │  │
│  │  │  │ 1       | 25  | NYC      | [sports, tech]                                          │    │  │  │
│  │  │  │ 2       | 30  | SF       | [tech, music]                                           │    │  │  │
│  │  │  │ 3       | 22  | LA       | [sports, travel]                                        │    │  │  │
│  │  │  └────────────────────────────────────────────────────────────────────────────────────┘    │  │  │
│  │  │                                                                                            │  │  │
│  │  │  Friendships Table (Edges):                                                                │  │  │
│  │  │  ┌────────────────────────────────────────────────────────────────────────────────────┐    │  │  │
│  │  │  │ user_id_1 | user_id_2 | friendship_date                                            │    │  │  │
│  │  │  ├────────────────────────────────────────────────────────────────────────────────────┤    │  │  │
│  │  │  │ 1         | 2         | 2023-01-01                                                 │    │  │  │
│  │  │  │ 1         | 3         | 2023-02-01                                                 │    │  │  │
│  │  │  │ 2         | 3         | 2023-03-01                                                 │    │  │  │
│  │  │  └────────────────────────────────────────────────────────────────────────────────────┘    │  │  │
│  │  └────────────────────────────────────────────────────────────────────────────────────────────┘  │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
│                                         │                                                             │
│                                         ▼                                                             │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  BigQuery Graph (Graph Representation)                                                           │  │
│  │  ┌────────────────────────────────────────────────────────────────────────────────────────────┐  │  │
│  │  │  GRAPH social_network                                                                      │  │  │
│  │  │  NODE TABLE users                                                                          │  │  │
│  │  │    KEY (user_id)                                                                           │  │  │
│  │  │    PROPERTIES (age, location, interests)                                                   │  │  │
│  │  │  EDGE TABLE friendships                                                                    │  │  │
│  │  │    SOURCE KEY (user_id_1) REFERENCES users (user_id)                                       │  │  │
│  │  │    DESTINATION KEY (user_id_2) REFERENCES users (user_id)                                  │  │  │
│  │  │    PROPERTIES (friendship_date)                                                            │  │  │
│  │  └────────────────────────────────────────────────────────────────────────────────────────────┘  │  │
│  │                                                                                                  │  │
│  │  Graph Visualization:                                                                            │  │
│  │  ┌────────────────────────────────────────────────────────────────────────────────────────────┐  │  │
│  │  │         (User 1)                                                                           │  │  │
│  │  │         age: 25                                                                            │  │  │
│  │  │         location: NYC                                                                      │  │  │
│  │  │            │                                                                               │  │  │
│  │  │            │ friendship                                                                    │  │  │
│  │  │            ▼                                                                               │  │  │
│  │  │         (User 2) ◄──────────► (User 3)                                                    │  │  │
│  │  │         age: 30                age: 22                                                     │  │  │
│  │  │         location: SF           location: LA                                                │  │  │
│  │  │            │                      ▲                                                        │  │  │
│  │  │            │                      │                                                        │  │  │
│  │  │            └──────────────────────┘                                                        │  │  │
│  │  │                 friendship                                                                 │  │  │
│  │  └────────────────────────────────────────────────────────────────────────────────────────────┘  │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────────────────────────────────────────────┘
                                          │
┌─────────────────────────────────────────▼─────────────────────────────────────────────────────────────┐
│                                    GNN TRAINING                                                        │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Feature Engineering                                                                             │  │
│  │  ┌────────────────────────────────────────────────────────────────────────────────────────────┐  │  │
│  │  │  Node Features:                                                                            │  │  │
│  │  │  • User 1: [age=25, location_NYC=1, interests_sports=1, interests_tech=1, degree=2]       │  │  │
│  │  │  • User 2: [age=30, location_SF=1, interests_tech=1, interests_music=1, degree=2]         │  │  │
│  │  │  • User 3: [age=22, location_LA=1, interests_sports=1, interests_travel=1, degree=2]      │  │  │
│  │  │                                                                                            │  │  │
│  │  │  Graph Features:                                                                           │  │  │
│  │  │  • Degree: Number of friends per user                                                      │  │  │
│  │  │  • Centrality: PageRank, Betweenness Centrality                                            │  │  │
│  │  │  • Clustering Coefficient: How connected are a user's friends?                            │  │  │
│  │  └────────────────────────────────────────────────────────────────────────────────────────────┘  │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
│                                         │                                                             │
│                                         ▼                                                             │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Vertex AI Training (PyTorch Geometric)                                                          │  │
│  │  ┌────────────────────────────────────────────────────────────────────────────────────────────┐  │  │
│  │  │  GNN Architecture: Graph Convolutional Network (GCN)                                       │  │  │
│  │  │                                                                                            │  │  │
│  │  │  Layer 1: Graph Convolution                                                                │  │  │
│  │  │  • Input: Node features (age, location, interests, degree)                                │  │  │
│  │  │  • Operation: Aggregate neighbor features                                                 │  │  │
│  │  │    h₁ = σ(W₁ · (h₀ + Σ(neighbor features)))                                               │  │  │
│  │  │  • Output: Updated node embeddings (128-dim)                                               │  │  │
│  │  │                                                                                            │  │  │
│  │  │  Layer 2: Graph Convolution                                                                │  │  │
│  │  │  • Input: Layer 1 embeddings                                                               │  │  │
│  │  │  • Operation: Aggregate neighbor embeddings                                                │  │  │
│  │  │    h₂ = σ(W₂ · (h₁ + Σ(neighbor embeddings)))                                             │  │  │
│  │  │  • Output: Updated node embeddings (64-dim)                                                │  │  │
│  │  │                                                                                            │  │  │
│  │  │  Layer 3: Classification                                                                   │  │  │
│  │  │  • Input: Layer 2 embeddings                                                               │  │  │
│  │  │  • Operation: Linear layer + Softmax                                                       │  │  │
│  │  │  • Output: Predicted user interests (sports, tech, music, travel)                         │  │  │
│  │  │                                                                                            │  │  │
│  │  │  Training:                                                                                 │  │  │
│  │  │  • Loss: Cross-Entropy (predicted interests vs true interests)                            │  │  │
│  │  │  • Optimizer: Adam (lr=0.001)                                                              │  │  │
│  │  │  • Epochs: 100                                                                             │  │  │
│  │  │  • GPU: NVIDIA T4 (10x faster than CPU)                                                    │  │  │
│  │  └────────────────────────────────────────────────────────────────────────────────────────────┘  │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────────────────────────────────────────────┘
                                          │
┌─────────────────────────────────────────▼─────────────────────────────────────────────────────────────┐
│                                    GNN INFERENCE                                                       │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Use Case 1: Node Classification (Predict User Interests)                                       │  │
│  │  ┌────────────────────────────────────────────────────────────────────────────────────────────┐  │  │
│  │  │  Input: User 4 (new user)                                                                  │  │  │
│  │  │  • Features: age=28, location=NYC, friends=[User 1, User 2]                                │  │  │
│  │  │                                                                                            │  │  │
│  │  │  GNN Inference:                                                                            │  │  │
│  │  │  • Aggregate features from friends (User 1, User 2)                                        │  │  │
│  │  │  • Predict interests: [sports: 0.6, tech: 0.8, music: 0.4, travel: 0.2]                   │  │  │
│  │  │  • Top interests: Tech (0.8), Sports (0.6)                                                 │  │  │
│  │  └────────────────────────────────────────────────────────────────────────────────────────────┘  │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Use Case 2: Link Prediction (Friend Recommendations)                                           │  │
│  │  ┌────────────────────────────────────────────────────────────────────────────────────────────┐  │  │
│  │  │  Input: User 1                                                                             │  │  │
│  │  │  • Current friends: [User 2, User 3]                                                       │  │  │
│  │  │                                                                                            │  │  │
│  │  │  GNN Inference:                                                                            │  │  │
│  │  │  • Compute embeddings for all users                                                        │  │  │
│  │  │  • Compute similarity: sim(User 1, User 4) = cosine(emb₁, emb₄) = 0.85                    │  │  │
│  │  │  • Recommend: User 4 (high similarity, not yet friends)                                    │  │  │
│  │  └────────────────────────────────────────────────────────────────────────────────────────────┘  │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────────────────────────────────────────────┘
```

---

## Detailed Flow Explanation

### Phase 1: Graph Data Preparation
1.  **Raw Data**: Users table (nodes) and Friendships table (edges).
2.  **BigQuery Graph**: Create a graph in BigQuery using GRAPH syntax.
3.  **Graph Queries**: Query the graph (e.g., find all friends of User 1, find shortest path between User 1 and User 3).

### Phase 2: Feature Engineering
1.  **Node Features**: Extract features for each node (age, location, interests, degree).
2.  **Graph Features**: Compute graph statistics (centrality, clustering coefficient).

### Phase 3: GNN Training
1.  **Architecture**: Graph Convolutional Network (GCN) with 2 graph convolution layers + 1 classification layer.
2.  **Graph Convolution**: Each layer aggregates features from neighbors:
    *   Layer 1: Aggregate raw features from neighbors.
    *   Layer 2: Aggregate embeddings from neighbors.
3.  **Training**: Train on labeled nodes (users with known interests) to predict interests.
4.  **GPU**: Use NVIDIA T4 GPU for 10x faster training.

### Phase 4: GNN Inference
1.  **Node Classification**: Predict interests for new users based on their friends' interests.
2.  **Link Prediction**: Recommend friends by computing similarity between user embeddings.

---

## Security Design

### Access Control
*   **IAM**: Control who can access graph data.

### Encryption
*   **At-Rest**: Encrypt graph data in BigQuery and Cloud Storage.
*   **In-Transit**: Encrypt data between services (TLS).

---

## Data Governance & Lineage

### Graph Lineage
*   **Track**: Which graph version was used to train which model.

---

## Monitoring & Observability

### Training Metrics
*   **Loss**: Track training loss over epochs.
*   **Accuracy**: Track node classification accuracy.

---

## Scalability & Cost

### Scalability
*   **Graph Sampling**: Train on subgraphs (not the entire graph) to reduce memory.
*   **Mini-Batch Training**: Train on batches of nodes (not all nodes at once).

### Cost
*   **GPU Training**: Use GPUs for faster training (10-100x faster than CPUs).

---

## Compliance & Reliability

### Reliability
*   **Checkpointing**: Save training checkpoints for long-running GNN training.

---

## Failure Modes & Mitigations

| Failure Mode | Impact | Probability | Mitigation |
| :--- | :--- | :--- | :--- |
| Graph Too Large | Out of memory | High | Graph sampling, mini-batch training |
| Sparse Graph | Poor GNN performance | Medium | Add more edges (e.g., k-NN graph), use graph augmentation |
| Overfitting | Poor generalization | Medium | Dropout, early stopping |

---

## Testing Strategy

### Model Tests
*   **Node Classification Test**: Verify accuracy on held-out nodes.
*   **Link Prediction Test**: Verify AUC on held-out edges.

---

## Best Practices Checklist

*   ✅ **Use Graph Sampling**: Train on subgraphs to reduce memory.
*   ✅ **GPU Training**: Use GPUs for GNN training.
*   ✅ **Feature Engineering**: Extract graph features (degree, centrality).
*   ✅ **Regularization**: Use dropout to prevent overfitting.

---

## Alternatives & Tradeoffs

### Alternative 1: Traditional ML (Ignore Graph Structure)
*   **Pros**: Simpler, faster training.
*   **Cons**: Ignores relationships (lower accuracy).
*   **Tradeoff**: Use GNNs when relationships are important; use traditional ML when they're not.

### Alternative 2: Graph Embeddings (Node2Vec, DeepWalk)
*   **Pros**: Simpler than GNNs, faster training.
*   **Cons**: Doesn't use node features (only graph structure).
*   **Tradeoff**: Use GNNs for rich node features; use graph embeddings for pure graph structure.

---

## Open Source Alternatives

### PyTorch Geometric
*   **Description**: Open-source GNN library for PyTorch.
*   **Pros**: Free, supports many GNN architectures (GCN, GAT, GraphSAGE).
*   **Cons**: You manage infrastructure.

### DGL (Deep Graph Library)
*   **Description**: Open-source GNN library.
*   **Pros**: Free, supports PyTorch and TensorFlow.
*   **Cons**: You manage infrastructure.

### Neo4j
*   **Description**: Open-source graph database.
*   **Pros**: Powerful graph queries (Cypher), visualization.
*   **Cons**: You manage infrastructure.

---

## Architecture Comparison Table

| Category | Description |
| :--- | :--- |
| **Architecture Name** | Graph ML & Graph Neural Networks |
| **GCP Services Used** | BigQuery Graph, Vertex AI Training, Vertex AI Prediction, GCS |
| **Flow Summary** | Graph Data → Feature Engineering → GNN Training → Inference (Node Classification, Link Prediction) |
| **ML Lifecycle Stage** | Model Training & Inference (Graph Data) |
| **Advantages** | Models relationships, higher accuracy for graph data |
| **Disadvantages** | Complex, doesn't scale to very large graphs (>100M nodes) |
| **Scalability** | Graph sampling, mini-batch training |
| **Security Controls** | IAM, Encryption |
| **Cost Strategy** | GPU training, graph sampling |
| **Best Use Cases** | Social networks, fraud detection, knowledge graphs, molecular chemistry, recommendations |
| **Multi-region Options** | Deploy GNN models in multiple regions |
| **Open Source Alternatives** | PyTorch Geometric, DGL, Neo4j |

---

<div align="center">

### 🌟 Star this repository if you find it helpful!

Made with ❤️ by [Jaydeep Gohel](https://jaydeepgohel.com)

</div>
