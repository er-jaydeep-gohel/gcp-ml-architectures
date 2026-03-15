# 05. Online Inference & Low-Latency Serving

## Summary

A production-grade **Online Inference architecture** using **Vertex AI Prediction** for managed, auto-scaling model serving with millisecond latency. This architecture supports A/B testing, canary deployments, and blue-green rollouts to safely deploy model updates to production with zero downtime.

---

## Intent / Problem

**Problem**: Deploying models to production is fraught with challenges:
*   **Latency**: Users expect predictions in <100ms; manual VM deployments are slow and unreliable.
*   **Scaling**: Traffic spikes (Black Friday, viral events) overwhelm static infrastructure.
*   **Downtime**: Deploying new model versions requires taking the service offline.
*   **Monitoring**: No visibility into prediction latency, error rates, or model drift.
*   **Rollback**: When a bad model is deployed, there's no instant rollback mechanism.

**Intent**: Build a robust serving platform that:
*   **Low Latency**: Serves predictions in <50ms at P95.
*   **Auto-Scales**: Handles 10 QPS or 10,000 QPS without manual intervention.
*   **Zero Downtime**: Deploys new models with traffic splitting (canary, blue-green).
*   **Observable**: Provides real-time metrics on latency, errors, and drift.

---

## When to Use

✅ **Use this architecture when:**
*   You need **real-time predictions** (fraud detection, recommendations, dynamic pricing).
*   Traffic is **variable** and unpredictable (need auto-scaling).
*   You require **high availability** (99.9%+ uptime SLA).
*   You need to **A/B test** multiple model versions simultaneously.
*   You want **managed infrastructure** (no manual VM patching).

❌ **Do NOT use this architecture when:**
*   **Batch Scoring**: You can wait hours for results (use Vertex Batch Prediction).
*   **Extreme Latency**: You need <5ms latency (use on-device inference or custom Redis).
*   **Static Traffic**: You have constant, predictable load (a single VM might be cheaper).

---

## Google Cloud Architecture Framework Mapping

### Operational Excellence ✅
*   **Managed Service**: Vertex AI handles infrastructure, patching, and scaling.
*   **Traffic Splitting**: Deploy new models to 10% of traffic first, then gradually increase.
*   **Rollback**: Instant rollback by updating traffic split to 100% on the old model.

### Security ✅
*   **Private Endpoints**: Use Private Service Connect to keep traffic within your VPC.
*   **Authentication**: IAM-based authentication (Bearer Token) for API calls.
*   **Encryption**: End-to-end TLS encryption for requests and responses.

### Reliability ✅
*   **Multi-Zone**: Replicas are automatically distributed across availability zones.
*   **Health Checks**: Unhealthy containers are automatically removed from the load balancer.
*   **SLA**: Vertex AI Prediction offers a 99.9% uptime SLA.

### Cost Optimization ✅
*   **Autoscaling**: Scale replicas from 1 to 100 based on CPU/GPU utilization.
*   **Min Replicas**: Set min=1 for low-traffic models (or use Cloud Run for scale-to-zero).
*   **Machine Types**: Use the smallest instance that meets latency requirements.

### Performance Efficiency ✅
*   **GPU Acceleration**: Attach NVIDIA T4/A100 GPUs for deep learning models.
*   **Optimized Containers**: Use TensorFlow Serving, TorchServe, or Triton for high throughput.
*   **gRPC**: Use gRPC instead of REST for 2-3x higher throughput.

---

## Vertex AI Best Practices Mapping

✅ **Enable Request Logging**: Capture inputs/outputs for drift detection.
✅ **Use Traffic Split**: Never deploy directly to 100%; start with 10%.
✅ **Set Autoscaling Policies**: Configure min/max replicas based on expected traffic.
✅ **Monitor Latency**: Set alerts for P95 latency > 100ms.

---

## GCP Services Used

| Service | Purpose | Configuration |
| :--- | :--- | :--- |
| **Vertex AI Prediction** | Managed Model Serving | Online Endpoints with traffic splitting. |
| **Cloud Load Balancing** | Global Entry Point | HTTPS Load Balancer for multi-region routing. |
| **Cloud Run** | Alternative for CPU Models | Serverless, scale-to-zero for lightweight models. |
| **Artifact Registry** | Container Storage | Stores prediction containers (TF Serving, Triton). |
| **Cloud Monitoring** | Observability | Latency, error rate, throughput metrics. |
| **BigQuery** | Payload Logging | Stores request/response logs for drift analysis. |

---

## Architecture Diagram (ASCII)

```
┌────────────────────────────────────────────────────────────────────────────────────────────────────────┐
│                                          CLIENT LAYER                                                  │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Client Applications                                                                             │  │
│  │  • Mobile App (iOS/Android)                                                                      │  │
│  │  • Web Frontend (React/Vue)                                                                      │  │
│  │  • Backend Service (Python/Java)                                                                 │  │
│  └──────────────────────────────────────────┬───────────────────────────────────────────────────────┘  │
│                                             │ HTTPS/gRPC Request                                      │
└─────────────────────────────────────────────┼─────────────────────────────────────────────────────────┘
                                              │
┌─────────────────────────────────────────────▼─────────────────────────────────────────────────────────┐
│                                    GLOBAL LOAD BALANCING                                               │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Cloud Load Balancer (Global HTTPS)                                                              │  │
│  │  • SSL Termination                                                                               │  │
│  │  • Geographic Routing (route to nearest region)                                                  │  │
│  │  • DDoS Protection                                                                               │  │
│  └──────────────────────────────────────────┬───────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────┼─────────────────────────────────────────────────────────┘
                                              │
┌─────────────────────────────────────────────▼─────────────────────────────────────────────────────────┐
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
│  └──────────────────────────────────────────┬───────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────┼─────────────────────────────────────────────────────────┘
                                              │
┌─────────────────────────────────────────────▼─────────────────────────────────────────────────────────┐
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

---

## Detailed Flow Explanation

### Phase 1: Request Routing
1.  **Client Request**: A mobile app sends a prediction request (JSON) to the API endpoint.
2.  **Load Balancer**: The Global HTTPS Load Balancer:
    *   Terminates SSL.
    *   Routes the request to the nearest regional Vertex AI Endpoint.
3.  **Authentication**: The request includes an IAM Bearer Token (or API Key) for authentication.

### Phase 2: Traffic Splitting & Inference
1.  **Traffic Split**: The Vertex AI Endpoint applies the configured traffic split:
    *   90% of requests → Deployment 1 (Model v1).
    *   10% of requests → Deployment 2 (Model v2 - Canary).
2.  **Container Selection**: The request is routed to one of the replicas in the selected deployment.
3.  **Inference**:
    *   The TensorFlow Serving container loads the model from memory.
    *   It runs inference on the input features.
    *   It returns the prediction (e.g., `{"fraud_probability": 0.85}`).
4.  **Response**: The prediction is returned to the client (typically in <50ms).

### Phase 3: Logging & Monitoring
1.  **Request Logging**: If enabled, the request and response are logged to BigQuery for drift analysis.
2.  **Metrics**: Cloud Monitoring records:
    *   Latency (P50, P95, P99).
    *   QPS (Queries Per Second).
    *   Error rate (4xx, 5xx).
3.  **Drift Detection**: Vertex AI Model Monitoring analyzes the logged data to detect:
    *   **Training-Serving Skew**: Input distribution differs from training data.
    *   **Prediction Drift**: Output distribution changes over time.

### Phase 4: Autoscaling
1.  **Load Increase**: Traffic spikes from 100 QPS to 1000 QPS.
2.  **Scaling Trigger**: CPU utilization exceeds 70% (configured threshold).
3.  **Scale Up**: Vertex AI automatically provisions additional replicas (from 3 to 10).
4.  **Load Decrease**: Traffic drops back to 100 QPS.
5.  **Scale Down**: After a cooldown period, replicas are reduced back to 3.

---

## Security Design

### API Security
*   **Authentication**: Use IAM-based authentication. Clients must include a valid Bearer Token.
*   **Authorization**: Use IAM roles (`roles/aiplatform.user`) to control who can invoke the endpoint.
*   **Rate Limiting**: Configure Cloud Armor to prevent abuse.

### Network Security
*   **Private Endpoint**: Use Private Service Connect to keep traffic within your VPC (no public internet).
*   **VPC-SC**: Enforce a Service Perimeter around the endpoint to prevent data exfiltration.
*   **TLS**: All traffic is encrypted end-to-end (TLS 1.2+).

---

## Data Governance & Lineage

### Model Versioning
*   **Immutable Deployments**: Each deployment is tied to a specific model version in the Registry.
*   **Rollback**: Instantly revert to the previous model by updating the traffic split to 100% on the old deployment.

### Payload Logging
*   **Audit Trail**: BigQuery logs capture:
    *   Who made the request (Service Account).
    *   What input was provided.
    *   What prediction was returned.
    *   When it happened (timestamp).

---

## Monitoring & Observability

### Operational Metrics
*   **Latency**: Monitor P50, P95, P99 latency. Alert if P95 > 100ms.
*   **Throughput**: Monitor QPS. Ensure autoscaling is working correctly.
*   **Error Rate**: Monitor 4xx (client errors) and 5xx (server errors). Alert if error rate > 1%.
*   **Resource Utilization**: Monitor CPU/GPU utilization. If consistently <50%, downsize the machine type.

### Model Metrics
*   **Prediction Distribution**: Monitor the distribution of predictions (e.g., % of "fraud" predictions).
*   **Feature Distribution**: Monitor the distribution of input features to detect drift.

---

## Scalability & Cost

### Scalability
*   **Horizontal Scaling**: Autoscaling can provision up to 100 replicas (configurable).
*   **Multi-Region**: Deploy endpoints in multiple regions (us-central1, europe-west1) and use a Global Load Balancer for geographic routing.

### Cost Optimization
*   **Min Replicas**: Set `min_replica_count=1` for low-traffic models. For very low traffic, consider Cloud Run (scale-to-zero).
*   **Machine Type**: Use `n1-standard-2` for small models, `n1-highmem-4` for larger models. Don't over-provision.
*   **GPU**: Only attach GPUs if latency requirements demand it. CPUs are 10x cheaper.

---

## Compliance & Reliability

### Regulatory Compliance
*   **Data Residency**: Deploy endpoints in specific regions to comply with GDPR/CCPA.
*   **Audit Logs**: Cloud Audit Logs record all API calls (who invoked the endpoint).

### Reliability & DR
*   **Multi-Zone**: Replicas are distributed across zones within a region for high availability.
*   **Multi-Region**: For critical services, deploy to multiple regions and use a Global Load Balancer for failover.
*   **Health Checks**: Vertex AI automatically removes unhealthy replicas from the load balancer.

---

## Failure Modes & Mitigations

| Failure Mode | Impact | Probability | Mitigation |
| :--- | :--- | :--- | :--- |
| Bad Model Deployment | Incorrect predictions | Medium | Canary deployment (10% traffic first), monitor error rate |
| Container Crash | 5xx errors | Low | Health checks remove unhealthy replicas, auto-restart |
| Cold Start | High latency | Medium | Set min_replica_count > 0 to avoid cold starts |
| Traffic Spike | Latency increase | High | Autoscaling, set max_replica_count high enough |
| Region Outage | Service down | Very Low | Multi-region deployment with Global Load Balancer |

---

## Testing Strategy

### Load Testing
*   **Tool**: Use Locust or JMeter to simulate production traffic.
*   **Test**: Verify autoscaling behavior (does it scale from 1 to 10 replicas under load?).
*   **Test**: Verify latency remains <100ms at P95 under 1000 QPS.

### Canary Testing
*   **Deploy**: Deploy new model to 10% of traffic.
*   **Monitor**: Compare error rate and latency between v1 (90%) and v2 (10%).
*   **Decision**: If v2 error rate is higher, rollback. If equal or better, increase to 50%, then 100%.

---

## Best Practices Checklist

*   ✅ **Enable Request Logging**: Critical for drift detection and debugging.
*   ✅ **Use Optimized Containers**: TensorFlow Serving, TorchServe, or Triton (not custom Flask apps).
*   ✅ **Set Autoscaling Policies**: Configure min/max replicas based on expected traffic.
*   ✅ **Use gRPC**: For high-throughput use cases (2-3x faster than REST).
*   ✅ **Monitor Latency**: Set alerts for P95 latency degradation.
*   ✅ **Canary Deployments**: Never deploy directly to 100%; always test with 10% first.

---

## Alternatives & Tradeoffs

### Alternative 1: Cloud Run
*   **Pros**: Cheaper for CPU-based models. Scales to zero (no cost when idle). Simpler than Vertex AI.
*   **Cons**: No GPU support (yet). Less ML-specific features (no traffic splitting UI, no drift detection).
*   **Tradeoff**: Use Cloud Run for lightweight CPU models; use Vertex AI for GPU models or when you need ML-specific features.

### Alternative 2: GKE (Kubernetes)
*   **Pros**: Full control over infrastructure. Can run any workload (not just ML).
*   **Cons**: High operational overhead (managing K8s, Istio, monitoring). Requires DevOps expertise.
*   **Tradeoff**: Use GKE if you need extreme customization or already have a K8s platform; use Vertex AI for simplicity.

### Alternative 3: Cloud Functions
*   **Pros**: Extremely simple. Serverless.
*   **Cons**: Cold start latency (seconds). Not suitable for ML models (limited memory, no GPU).
*   **Tradeoff**: Never use Cloud Functions for ML inference; use Cloud Run or Vertex AI.

---

## Open Source Alternatives

### TensorFlow Serving (Self-Hosted)
*   **Description**: High-performance serving system for TensorFlow models.
*   **Pros**: Free, highly optimized.
*   **Cons**: You manage the infrastructure (VMs, load balancers, autoscaling).

### TorchServe (Self-Hosted)
*   **Description**: Serving framework for PyTorch models.
*   **Pros**: Native PyTorch support.
*   **Cons**: Less mature than TF Serving. You manage infrastructure.

### Triton Inference Server (Self-Hosted)
*   **Description**: NVIDIA's multi-framework serving platform.
*   **Pros**: Supports TensorFlow, PyTorch, ONNX. GPU-optimized.
*   **Cons**: Complex configuration. You manage infrastructure.

### KServe (on Kubernetes)
*   **Description**: Serverless ML inference on Kubernetes.
*   **Pros**: Open-source, cloud-agnostic.
*   **Cons**: Requires managing a K8s cluster.

---

## Architecture Comparison Table

| Category | Description |
| :--- | :--- |
| **Architecture Name** | Online Inference & Low-Latency Serving |
| **GCP Services Used** | Vertex AI Prediction, Cloud Load Balancing, Cloud Monitoring |
| **Flow Summary** | Client → LB → Vertex Endpoint (Traffic Split) → Model → Response |
| **ML Lifecycle Stage** | Model Serving (Online) |
| **Advantages** | Managed, auto-scaling, traffic splitting, low latency |
| **Disadvantages** | Cost for 24/7 replicas, learning curve for traffic management |
| **Scalability** | 1 to 100+ replicas, multi-region |
| **Security Controls** | IAM, Private Endpoints, VPC-SC, TLS |
| **Cost Strategy** | Autoscaling, min replicas, right-sized machines |
| **Best Use Cases** | Fraud detection, recommendations, real-time scoring |
| **Multi-region Options** | Deploy to multiple regions with Global Load Balancer |
| **Open Source Alternatives** | TensorFlow Serving, TorchServe, Triton, KServe |

---

<div align="center">

### 🌟 Star this repository if you find it helpful!

Made with ❤️ by [Jaydeep Gohel](https://jaydeepgohel.com)

</div>
