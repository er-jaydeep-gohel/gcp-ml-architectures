# 02. Feature Store & Real-time Serving

## Summary

A centralized **Feature Store architecture** using **Vertex AI Feature Store** to manage, serve, and monitor machine learning features. This architecture solves the "training-serving skew" problem by ensuring that the features used for training models in batch are mathematically identical to the features served for online inference in real-time.

---

## Intent / Problem

**Problem**: ML teams often face:
*   **Training-Serving Skew**: Logic for calculating features (e.g., "avg_spend_30d") differs between SQL (training) and Java/Python (serving), leading to model degradation.
*   **Duplication**: Multiple teams rebuild the same features (e.g., "customer_age") from scratch.
*   **Point-in-Time Leakage**: Training data accidentally includes future information (e.g., using churn label from tomorrow to predict churn today).
*   **Latency**: Hard to serve complex aggregate features in <10ms.

**Intent**: Implement a Feature Store that:
*   **Centralizes Logic**: Define feature logic once, serve everywhere.
*   **Ensures Consistency**: Guarantees offline-online consistency.
*   **Enables Time-Travel**: Correctly generates point-in-time snapshots for training.
*   **Low Latency**: Serves features from a high-performance online store (Bigtable-backed).

---

## When to Use

✅ **Use this architecture when:**
*   You have **multiple models** sharing the same entities (Users, Products, Stores).
*   You require **real-time inference** with low latency (<20ms).
*   You need to calculate **windowed aggregates** (e.g., clicks in last 5 mins) in real-time.
*   You need to ensure **point-in-time correctness** for historical training datasets.
*   You want to **share features** across different data science teams.

❌ **Do NOT use this architecture when:**
*   **Single Model**: You have one simple model with static features (use BigQuery directly).
*   **Batch Only**: You only do batch scoring (BigQuery is sufficient and cheaper).
*   **Unstructured Data**: You are working primarily with images or text (Feature Stores are for structured data).
*   **Extreme Latency**: You need <2ms latency (consider on-device or custom Redis).

---

## Google Cloud Architecture Framework Mapping

### Operational Excellence ✅
*   **Centralized Management**: One place to define and manage feature schemas (Infrastructure as Code).
*   **Backfills**: Automated backfilling of feature values from historical data.
*   **Monitoring**: Built-in monitoring for feature drift and serving quality.

### Security ✅
*   **Access Control**: Granular IAM roles (`Featurestore User`, `Admin`) per Feature View.
*   **Network Security**: VPC Service Controls protect the API.
*   **Encryption**: Data encrypted at rest (CMEK) and in transit.

### Reliability ✅
*   **High Availability**: Online Store is a managed service with regional HA.
*   **Consistency**: Strong consistency models for feature updates.
*   **SLA**: Vertex AI Feature Store SLA ensures serving availability.

### Cost Optimization ✅
*   **Autoscaling**: Online serving nodes scale up/down based on QPS.
*   **Storage Tiers**: Offline store uses BigQuery (cheap storage); Online store uses optimized hot storage.
*   **Pruning**: Lifecycle policies to delete old feature values.

### Performance Efficiency ✅
*   **Low Latency**: Online serving backed by Bigtable technology for millisecond retrieval.
*   **Streaming Ingest**: Dataflow streaming ingestion for near real-time feature freshness.

---

## Vertex AI Best Practices Mapping

✅ **Entity Design**: Group features by Entity (User, Item) not by Model.
✅ **Time Travel**: Always use point-in-time lookups for training sets.
✅ **Feature Registry**: Register all features to avoid duplication.
✅ **Monitoring**: Set alerts for feature freshness (e.g., "if feature is > 1 hour old").

---

## GCP Services Used

| Service | Purpose | Configuration |
| :--- | :--- | :--- |
| **Vertex AI Feature Store** | Core Feature Management | Online Store (Bigtable/Optimized), Offline Store (BigQuery). |
| **BigQuery** | Batch Source & Offline Store | Partitioned tables for historical data. |
| **Dataflow** | Streaming Ingestion | Streaming jobs to calculate and write features. |
| **Pub/Sub** | Real-time Event Source | Topics for clickstreams, transactions. |
| **Cloud Build** | CI/CD for Feature Defs | Apply Terraform/Python SDK changes. |
| **Vertex AI Pipelines** | Training Orchestration | Fetches training data from Feature Store. |

---

## Architecture Diagram (ASCII)

```
┌────────────────────────────────────────────────────────────────────────────────────────────────────────┐
│                                          FEATURE ENGINEERING & INGESTION                               │
│                                                                                                        │
│  ┌──────────────┐      ┌──────────────┐      ┌──────────────────────────────┐      ┌────────────────┐  │
│  │  Raw Data    │      │  Batch       │      │    Vertex AI Feature Store   │      │  Feature       │  │
│  │  Sources     │      │  Processing  │      │                              │      │  Registry      │  │
│  │              │      │              │      │  ┌────────────────────────┐  │      │                │  │
│  │  ┌───────┐   │Batch │  ┌────────┐  │Write │  │     Offline Store      │  │Sync  │  ┌──────────┐  │  │
│  │  │BigQuery├──┼─────►│  │BigQuery├──┼─────►│  │      (BigQuery)        │◄─┼──────┤  │ Metadata │  │  │
│  │  └───────┘   │SQL   │  └────────┘  │      │  └────────────────────────┘  │      │  │ Catalog  │  │  │
│  │              │      │              │      │              │               │      │  └──────────┘  │  │
│  │  ┌───────┐   │Stream│  ┌────────┐  │Write │              │ Sync          │      │       ▲        │  │
│  │  │Pub/Sub├───┼─────►│  │Dataflow├──┼─────►│              ▼               │      │       │        │  │
│  │  └───────┘   │Window│  └────────┘  │      │  ┌────────────────────────┐  │      │       │        │  │
│  └──────────────┘      └──────────────┘      │  │      Online Store      │  │      │       │        │  │
│                                              │  │   (Bigtable/Optimized) │  │      │       │        │  │
│                                              │  └────────────────────────┘  │      │       │        │  │
│                                              └──────────────┬───────────────┘      │       │        │  │
└─────────────────────────────────────────────────────────────┼──────────────────────┼───────┼────────┘
                                                              │                      │       │
┌─────────────────────────────────────────────────────────────┼──────────────────────┼───────┼────────┐
│                                          CONSUMPTION        │                      │       │        │
│                                                             │                      │       │        │
│  ┌──────────────────────────────┐                 ┌─────────▼───────────────────┐  │       │        │
│  │    Model Training (Batch)    │                 │   Model Serving (Online)    │  │       │        │
│  │                              │                 │                             │  │       │        │
│  │  ┌────────────────────────┐  │ Point-in-Time   │  ┌───────────────────────┐  │  │       │        │
│  │  │ Vertex AI Pipelines    │◄─┼─────────────────┤  │ Vertex AI Endpoint    │  │  │       │        │
│  │  │ (Training Job)         │  │ Batch Fetch     │  │ (Prediction Service)  │  │  │       │        │
│  │  └────────────────────────┘  │                 │  └───────────────────────┘  │  │       │        │
│  │                              │                 │              ▲              │  │       │        │
│  └──────────────────────────────┘                 │              │ Online Fetch │  │       │        │
│                                                   │              │ (Low Latency)│  │       │        │
│                                                   └──────────────┼──────────────┘  │       │        │
│                                                                  │                 │       │        │
│                                                           ┌──────┴──────┐          │       │        │
│                                                           │ Client App  │          │       │        │
│                                                           └─────────────┘          │       │        │
└────────────────────────────────────────────────────────────────────────────────────┴───────┴────────┘
```

---

## Detailed Flow Explanation

### Phase 1: Feature Definition & Engineering
1.  **Definition**: Data Scientists define `EntityTypes` (e.g., `User`, `Product`) and `Features` (e.g., `avg_spend`, `last_login`) using the Vertex AI SDK or Terraform.
2.  **Logic**:
    *   **Batch Features**: SQL queries in BigQuery that run nightly to calculate aggregate metrics.
    *   **Streaming Features**: Dataflow jobs that window Pub/Sub events (e.g., "clicks in last 10 mins").

### Phase 2: Ingestion
1.  **Batch Ingest**: A scheduled job imports the results of the BigQuery SQL into the **Offline Store**.
2.  **Streaming Ingest**: Dataflow writes real-time feature values directly to the **Online Store** via the API.
3.  **Sync**: The Feature Store automatically syncs data between Offline (for history) and Online (for serving) views (depending on configuration, or dual-write).

### Phase 3: Training (Offline Fetch)
1.  **Request**: The training pipeline requests a training dataset. It provides a list of `(entity_id, timestamp)` pairs.
2.  **Time Travel**: The Offline Store performs a "point-in-time" lookup. For each training example, it finds the feature value that was valid *at that specific timestamp*.
3.  **Export**: The result is a BigQuery table or CSV ready for training.

### Phase 4: Serving (Online Fetch)
1.  **Request**: A client app calls the Prediction Endpoint with a `user_id`.
2.  **Fetch**: The model container calls the Feature Store Online Serving API with `user_id`.
3.  **Response**: The Online Store returns the *latest* feature values (e.g., `avg_spend=50.2`) in milliseconds.
4.  **Inference**: The model uses these features to generate a prediction.

---

## Security Design

### Pipeline Security
*   **IAM**: Use `roles/aiplatform.featurestoreUser` for serving apps and `roles/aiplatform.featurestoreAdmin` for CI/CD pipelines.
*   **Service Accounts**: Dedicated SAs for Dataflow ingestion and Vertex Endpoints.

### Infrastructure Security
*   **VPC-SC**: Enforce a perimeter around the Feature Store to prevent unauthorized API access.
*   **CMEK**: Encrypt the underlying storage (BigQuery and Online nodes) with customer-managed keys.

---

## Data Governance & Lineage

### Feature Registry
*   **Single Source of Truth**: The Feature Store acts as the registry. No more "mystery columns" in CSV files.
*   **Metadata**: Store descriptions, owners, and types for every feature.

### Quality Gates
*   **Schema Enforcement**: Feature Store rejects data that doesn't match the defined type (e.g., string vs int).
*   **Drift Detection**: Monitor the distribution of feature values over time.

---

## Monitoring & Observability

### Operational Metrics
*   **Online Serving Latency**: P95/P99 latency for `read` operations.
*   **Throughput**: QPS (Queries Per Second) for serving.
*   **Freshness**: Age of the latest feature value (e.g., "Is the click count lagging by > 5 mins?").

### Alerts
*   **Staleness**: Alert if streaming ingestion stops updating features.
*   **Errors**: Alert on 5xx errors from the serving API.

---

## Scalability & Cost

### Scalability
*   **Online Store**: Scales horizontally by adding nodes. Supports thousands of QPS.
*   **Offline Store**: Scales with BigQuery (petabytes).

### Cost Optimization
*   **Node Sizing**: Choose the right node type for the Online Store based on QPS and storage needs.
*   **Autoscaling**: Configure min/max nodes to handle traffic spikes without over-provisioning.
*   **Offline Storage**: BigQuery storage is cheap; prune very old history if not needed for retraining.

---

## Compliance & Reliability

### Regulatory Compliance
*   **Access Logs**: Audit logs track exactly which user/service accessed which feature.
*   **Deletion**: Supports deleting entity data (GDPR) from both online and offline stores.

### Reliability & DR
*   **Regional HA**: Online Store is replicated across zones within a region.
*   **Backup**: Offline data in BigQuery is durable. Online store can be rebuilt from Offline store if necessary (though slow).

---

## Testing Strategy

### Code Tests
*   **Feature Logic**: Unit test the SQL or Dataflow logic used to calculate features.

### System Tests
*   **Consistency Check**: Fetch a feature from Online Store and Offline Store for the same timestamp and verify they match.
*   **Latency Test**: Load test the Online API to ensure it meets the <20ms SLA under load.

---

## Best Practices Checklist

*   ✅ **Group by Entity**: Organize features logically (User, Item).
*   ✅ **Use Point-in-Time**: Never train on "current" data; always use historical snapshots.
*   ✅ **Monitor Freshness**: Ensure real-time features are actually real-time.
*   ✅ **Automate Backfills**: Have a script to re-compute history when logic changes.
*   ✅ **Prune Old Data**: Don't pay to store 5 years of clickstream if you only train on 1 year.

---

## Alternatives & Tradeoffs

### Alternative 1: Feast (Open Source)
*   **Pros**: Open source, runs on Kubernetes, supports many backends (Redis, DynamoDB, BigQuery).
*   **Cons**: You manage the infrastructure (Redis, etc.). High operational overhead compared to Vertex Managed Feature Store.
*   **Tradeoff**: Use Feast if you need a cloud-agnostic solution or extreme customization.

### Alternative 2: Custom (Redis + BigQuery)
*   **Pros**: Maximum control.
*   **Cons**: You must build the "Point-in-Time" join logic yourself (very hard to get right). You must build the sync pipelines.
*   **Tradeoff**: Only build custom if you have a massive engineering team and unique requirements.

---

## Architecture Comparison Table

| Category | Description |
| :--- | :--- |
| **Architecture Name** | Vertex AI Feature Store & Serving |
| **GCP Services Used** | Vertex Feature Store, BigQuery, Dataflow, Pub/Sub |
| **Flow Summary** | Source → Calc → Feature Store (Sync) → Train/Serve |
| **ML Lifecycle Stage** | Feature Engineering & Serving (Prep) |
| **Advantages** | Solves skew, managed infrastructure, point-in-time correctness |
| **Disadvantages** | Cost of online nodes, learning curve for API |
| **Scalability** | High QPS online, Petabyte scale offline |
| **Security Controls** | IAM, VPC-SC, CMEK |
| **Cost Strategy** | Autoscaling nodes, Pruning history |
| **Best Use Cases** | Recommender systems, Fraud detection, Personalization |
| **Multi-region Options** | Deploy Feature Stores in multiple regions (no native global sync yet) |
| **Open Source Alternatives** | Feast, Hopsworks |

---

<div align="center">

### 🌟 Star this repository if you find it helpful!

Made with ❤️ by [Jaydeep Gohel](https://jaydeepgohel.com)

</div>
