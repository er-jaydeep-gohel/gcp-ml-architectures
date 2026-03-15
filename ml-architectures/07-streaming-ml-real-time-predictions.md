# 07. Streaming ML & Real-time Event Processing

## Summary

An event-driven **Streaming ML architecture** using **Pub/Sub** for ingestion and **Dataflow** for real-time processing and prediction. This architecture enables making ML predictions on data as it arrives (stream) rather than waiting for batches, critical for use cases like fraud detection, anomaly detection, and dynamic pricing.

---

## Intent / Problem

**Problem**: Real-time decision-making requires immediate action:
*   **Latency**: Batch processing introduces hours/days of delay; fraud must be detected in seconds.
*   **Freshness**: Recommendations based on stale data (yesterday's clicks) are less effective.
*   **Event-Driven**: Systems need to react to events (transaction, click, sensor reading) immediately.
*   **Scale**: Need to process millions of events per second.
*   **Complexity**: Combining streaming data with ML predictions is architecturally complex.

**Intent**: Build a streaming pipeline that:
*   **Low Latency**: Processes events and returns predictions in seconds.
*   **Scalable**: Handles spikes from 100 to 100,000 events/sec automatically.
*   **Enriches Streams**: Adds ML predictions to event streams for downstream consumption.
*   **Exactly-Once**: Ensures no duplicate predictions (critical for billing, fraud).

---

## When to Use

✅ **Use this architecture when:**
*   You need to **detect fraud** in real-time (block transactions before they complete).
*   You need **anomaly detection** on sensor data (IoT, manufacturing).
*   You need **dynamic pricing** based on real-time demand.
*   You need to **enrich event streams** with ML predictions for downstream systems.
*   Your data arrives as a **continuous stream** (clickstreams, logs, IoT).

❌ **Do NOT use this architecture when:**
*   You can wait **hours/days** for results (use Batch Prediction).
*   You have **extremely high throughput** with simple logic (consider simple Cloud Functions).
*   You need **<100ms latency** (use Online Prediction directly, skip Dataflow).

---

## Google Cloud Architecture Framework Mapping

### Operational Excellence ✅
*   **Managed Services**: Pub/Sub and Dataflow are fully managed (no cluster management).
*   **Auto-scaling**: Dataflow automatically scales workers based on backlog.
*   **Monitoring**: Built-in metrics for lag, throughput, and errors.

### Security ✅
*   **Encrypted Streams**: Pub/Sub messages encrypted in transit and at rest.
*   **Private Workers**: Dataflow workers run in a private VPC.
*   **IAM**: Fine-grained permissions for publishing and subscribing.

### Reliability ✅
*   **Exactly-Once**: Dataflow guarantees exactly-once processing semantics.
*   **Dead Letter Queues**: Failed messages routed to DLQ for inspection.
*   **Automatic Retries**: Transient failures are retried automatically.

### Cost Optimization ✅
*   **Streaming Engine**: Offloads state management to reduce worker costs.
*   **Autoscaling**: Scale down to zero workers when no events (with Streaming Engine).
*   **Filtering**: Filter out irrelevant events early to save compute.

### Performance Efficiency ✅
*   **Horizontal Scaling**: Add workers to handle throughput spikes.
*   **Windowing**: Aggregate events over time windows for efficient processing.

---

## Vertex AI Best Practices Mapping

✅ **Use RunInference**: Load model inside Dataflow for low-latency predictions.
✅ **Batch Requests**: Micro-batch requests to Vertex AI Endpoint for higher throughput.
✅ **Monitor Lag**: Set alerts for System Lag > 5 minutes.
✅ **Use Feature Store**: Fetch real-time features from Vertex Feature Store.

---

## GCP Services Used

| Service | Purpose | Configuration |
| :--- | :--- | :--- |
| **Pub/Sub** | Event Ingestion Buffer | Ordered delivery (optional), message retention 7 days. |
| **Dataflow** | Stream Processing Engine | Apache Beam, Streaming Engine enabled, autoscaling. |
| **Vertex AI Endpoint** | Model Serving | Online endpoint for predictions (alternative to RunInference). |
| **BigQuery** | Results Storage | Streaming inserts for historical analysis. |
| **Cloud Monitoring** | Observability | System Lag, backlog, error rate metrics. |

---

## Architecture Diagram (ASCII)

```
┌────────────────────────────────────────────────────────────────────────────────────────────────────────┐
│                                          EVENT SOURCES                                                 │
│                                                                                                        │
│  ┌──────────────┐      ┌──────────────┐      ┌──────────────┐      ┌──────────────┐                   │
│  │  Mobile App  │      │  Web App     │      │  IoT Devices │      │  Backend API │                   │
│  │  (Clicks)    │      │  (Events)    │      │  (Sensors)   │      │  (Txns)      │                   │
│  └──────┬───────┘      └──────┬───────┘      └──────┬───────┘      └──────┬───────┘                   │
│         │ Publish             │ Publish             │ Publish             │ Publish                   │
│         ▼                     ▼                     ▼                     ▼                           │
└─────────┼─────────────────────┼─────────────────────┼─────────────────────┼───────────────────────────┘
          │                     │                     │                     │
┌─────────▼─────────────────────▼─────────────────────▼─────────────────────▼───────────────────────────┐
│                                    INGESTION LAYER (PUB/SUB)                                           │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Pub/Sub Topic: "events-stream"                                                                  │  │
│  │  • Message Rate: 10,000 msg/sec                                                                  │  │
│  │  • Retention: 7 days                                                                             │  │
│  │  • Ordering: Enabled (per key)                                                                   │  │
│  └──────────────────────────────────────┬───────────────────────────────────────────────────────────┘  │
│                                         │ Subscribe                                                   │
└─────────────────────────────────────────┼─────────────────────────────────────────────────────────────┘
                                          │
┌─────────────────────────────────────────▼─────────────────────────────────────────────────────────────┐
│                                    STREAM PROCESSING (DATAFLOW)                                        │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Dataflow Streaming Pipeline                                                                     │  │
│  │                                                                                                  │  │
│  │  ┌────────────┐    ┌────────────┐    ┌────────────┐    ┌────────────┐    ┌────────────┐        │  │
│  │  │ 1. Read    │───►│ 2. Parse   │───►│ 3. Window  │───►│ 4. Enrich  │───►│ 5. Predict │        │  │
│  │  │ (Pub/Sub)  │    │ (JSON)     │    │ (5 min)    │    │ (Features) │    │ (ML Model) │        │  │
│  │  └────────────┘    └────────────┘    └────────────┘    └────────────┘    └─────┬──────┘        │  │
│  │                                                                                  │               │  │
│  │                                                                                  │ API Call      │  │
│  │                                                                                  ▼               │  │
│  │                                                                         ┌────────────────┐       │  │
│  │                                                                         │ Vertex AI      │       │  │
│  │                                                                         │ Endpoint       │       │  │
│  │                                                                         │ (Alternative)  │       │  │
│  │                                                                         └────────────────┘       │  │
│  │                                                                                  │               │  │
│  │  ┌────────────┐    ┌────────────┐                                              │               │  │
│  │  │ 6. Write   │◄───│ 5b. Format │◄─────────────────────────────────────────────┘               │  │
│  │  │ (Output)   │    │ (Result)   │                                                              │  │
│  │  └─────┬──────┘    └────────────┘                                                              │  │
│  │        │                                                                                        │  │
│  │        │ Error?                                                                                 │  │
│  │        ▼                                                                                        │  │
│  │  ┌────────────┐                                                                                 │  │
│  │  │ Dead Letter│                                                                                 │  │
│  │  │ Queue (DLQ)│                                                                                 │  │
│  │  └────────────┘                                                                                 │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
│                                         │                                                             │
└─────────────────────────────────────────┼─────────────────────────────────────────────────────────────┘
                                          │
┌─────────────────────────────────────────▼─────────────────────────────────────────────────────────────┐
│                                    OUTPUT & CONSUMPTION                                                │
│                                                                                                        │
│  ┌────────────────────┐         ┌────────────────────┐         ┌────────────────────┐                 │
│  │  Pub/Sub Topic     │         │  BigQuery          │         │  Downstream Apps   │                 │
│  │  "predictions"     │         │  (History)         │         │                    │                 │
│  │                    │         │                    │         │  • Alerting System │                 │
│  │  Enriched events   │         │  • event_id        │         │  • Dashboard       │                 │
│  │  with predictions  │         │  • prediction      │         │  • Action Service  │                 │
│  └────────────────────┘         │  • timestamp       │         └────────────────────┘                 │
│                                 └────────────────────┘                                                │
└────────────────────────────────────────────────────────────────────────────────────────────────────────┘
```

---

## Detailed Flow Explanation

### Phase 1: Event Ingestion
1.  **Event Generation**: Applications (mobile, web, IoT) publish events to a Pub/Sub topic.
2.  **Buffering**: Pub/Sub buffers the messages and guarantees delivery to subscribers.
3.  **Ordering**: (Optional) If ordering is enabled, messages with the same key are delivered in order.

### Phase 2: Stream Processing (Dataflow)
1.  **Read**: Dataflow pipeline subscribes to the Pub/Sub topic and reads messages.
2.  **Parse**: Decode the message (JSON, Avro, Protobuf) into structured data.
3.  **Windowing**: (Optional) Group events into time windows (e.g., "all clicks in the last 5 minutes").
    *   **Fixed Windows**: Non-overlapping (0-5 min, 5-10 min).
    *   **Sliding Windows**: Overlapping (0-5 min, 1-6 min).
    *   **Session Windows**: Based on user activity gaps.
4.  **Enrichment**: Fetch additional features:
    *   **Vertex Feature Store**: Fetch user profile features (age, location).
    *   **Side Inputs**: Join with static data (product catalog) from GCS/BigQuery.
5.  **Prediction**:
    *   **Option A (RunInference)**: Load the model inside the Dataflow worker and run inference locally (low latency).
    *   **Option B (API Call)**: Send a request to a Vertex AI Endpoint (higher latency, easier model updates).
6.  **Format**: Prepare the output (add prediction, timestamp, model version).
7.  **Write**:
    *   **Pub/Sub**: Publish enriched events to an output topic for downstream consumers.
    *   **BigQuery**: Stream insert for historical analysis and dashboards.
8.  **Error Handling**: If prediction fails (malformed input, model error), send the message to a Dead Letter Queue (DLQ) for manual inspection.

### Phase 3: Consumption
1.  **Real-time Action**: Downstream services subscribe to the output Pub/Sub topic:
    *   **Alerting**: If fraud probability > 0.9, send alert to security team.
    *   **Blocking**: If fraud probability > 0.95, block the transaction immediately.
2.  **Historical Analysis**: Data Scientists query BigQuery to analyze prediction accuracy and drift.

---

## Security Design

### Pipeline Security
*   **Service Account**: Dataflow workers run as a dedicated SA with permissions to:
    *   Read from input Pub/Sub topic.
    *   Write to output Pub/Sub topic and BigQuery.
    *   Invoke Vertex AI Endpoint (if using API calls).
*   **Private Google Access**: Workers access Google APIs without public IPs.

### Infrastructure Security
*   **VPC-SC**: Enforce a Service Perimeter around Pub/Sub, Dataflow, and Vertex AI.
*   **Encryption**: Pub/Sub messages encrypted at rest and in transit.

---

## Data Governance & Lineage

### Stream Lineage
*   **Dataflow Metadata**: Tracks the flow: `Input Topic -> Pipeline -> Output Topic/BigQuery`.
*   **Message IDs**: Preserve original message IDs for traceability.

---

## Monitoring & Observability

### Pipeline Metrics
*   **System Lag**: How far behind is the pipeline? (Alert if > 5 minutes).
*   **Backlog**: Number of unprocessed messages in Pub/Sub subscription.
*   **Throughput**: Elements processed per second.
*   **Error Rate**: Percentage of messages sent to DLQ.

### Operational Metrics
*   **Worker Count**: Number of active Dataflow workers (verify autoscaling).
*   **CPU/Memory**: Resource utilization of workers.

---

## Scalability & Cost

### Scalability
*   **Horizontal Scaling**: Dataflow automatically adds workers to handle backlog.
*   **Pub/Sub**: Scales to millions of messages per second globally.

### Cost Optimization
*   **Streaming Engine**: Enable Dataflow Streaming Engine to reduce worker costs by 30-50%.
*   **Filtering**: Filter out irrelevant events early in the pipeline to save compute.
*   **Batching**: Micro-batch requests to Vertex AI Endpoint (e.g., 10 predictions per API call) to reduce costs.

---

## Compliance & Reliability

### Regulatory Compliance
*   **PII Masking**: Mask sensitive fields (email, SSN) in Dataflow before writing to BigQuery.
*   **Data Retention**: Configure Pub/Sub retention (7 days) to comply with policies.

### Reliability & DR
*   **Exactly-Once**: Dataflow guarantees exactly-once processing (critical for billing, fraud).
*   **Draining**: Update pipelines by "draining" (finish processing in-flight messages) before stopping.
*   **Regional Failover**: Deploy pipelines in multiple regions for DR.

---

## Failure Modes & Mitigations

| Failure Mode | Impact | Probability | Mitigation |
| :--- | :--- | :--- | :--- |
| Endpoint Down | Predictions fail | Low | Retry with exponential backoff, send to DLQ after 3 retries |
| Backlog Spike | Increased lag | High | Autoscaling, set max workers high enough |
| Bad Message Format | Parse fails | Medium | Dead Letter Queue, schema validation |
| Worker Crash | Processing pauses | Low | Dataflow auto-restarts workers |
| Quota Exceeded | Pipeline throttled | Medium | Request quota increase, monitor usage |

---

## Testing Strategy

### Code Tests
*   **DirectRunner**: Test the pipeline locally with a small file input (not Pub/Sub).
*   **Unit Tests**: Test individual DoFns (parsing, prediction logic).

### System Tests
*   **Integration Test**: Publish synthetic messages to a test topic and verify output in BigQuery.
*   **Load Test**: Publish high-volume messages to verify autoscaling and latency.

---

## Best Practices Checklist

*   ✅ **Use RunInference**: For low-latency predictions (load model in Dataflow).
*   ✅ **Implement Dead Letter Queues**: Never let a bad message crash the pipeline.
*   ✅ **Enable Streaming Engine**: Reduces costs and improves performance.
*   ✅ **Monitor System Lag**: Set alerts for lag > 5 minutes.
*   ✅ **Use Exactly-Once**: Critical for financial or fraud use cases.
*   ✅ **Batch API Calls**: Micro-batch requests to Vertex AI Endpoint for efficiency.

---

## Alternatives & Tradeoffs

### Alternative 1: Cloud Functions (Event-by-Event)
*   **Pros**: Extremely simple. Serverless. Good for low-volume use cases.
*   **Cons**: No windowing/aggregation. Cold start latency. Harder to manage state.
*   **Tradeoff**: Use Cloud Functions for simple event-by-event processing; use Dataflow for complex transformations and windowing.

### Alternative 2: Spark Structured Streaming (on Dataproc)
*   **Pros**: Familiar to Spark users. Rich ecosystem.
*   **Cons**: Higher operational overhead (cluster management). Slower autoscaling.
*   **Tradeoff**: Use Dataproc if migrating from on-prem Spark; use Dataflow for greenfield.

### Alternative 3: Kafka + Flink (Self-Managed)
*   **Pros**: Full control. Cloud-agnostic.
*   **Cons**: Extremely high operational overhead (managing Kafka, Flink, ZooKeeper).
*   **Tradeoff**: Only use if you have strong requirements for on-prem or multi-cloud.

---

## Open Source Alternatives

### Apache Kafka
*   **Description**: Distributed event streaming platform.
*   **Pros**: Industry standard, high throughput.
*   **Cons**: Operational complexity (brokers, ZooKeeper) vs Pub/Sub (serverless).

### Apache Flink
*   **Description**: Stream processing framework.
*   **Pros**: Low latency, exactly-once semantics.
*   **Cons**: Requires managing Flink clusters (on K8s or VMs).

### Apache Spark Structured Streaming
*   **Description**: Streaming API for Spark.
*   **Pros**: Unified batch and streaming API.
*   **Cons**: Higher latency than Flink/Dataflow.

---

## Architecture Comparison Table

| Category | Description |
| :--- | :--- |
| **Architecture Name** | Streaming ML & Real-time Event Processing |
| **GCP Services Used** | Pub/Sub, Dataflow, Vertex AI Endpoint, BigQuery |
| **Flow Summary** | Events → Pub/Sub → Dataflow (Parse → Window → Predict) → Output |
| **ML Lifecycle Stage** | Real-time Inference & Stream Processing |
| **Advantages** | Low latency, scalable, exactly-once, managed |
| **Disadvantages** | Complexity, cost for high-volume streams |
| **Scalability** | Millions of events/sec |
| **Security Controls** | IAM, VPC-SC, Encryption, Private Workers |
| **Cost Strategy** | Streaming Engine, filtering, batching |
| **Best Use Cases** | Fraud detection, anomaly detection, real-time recommendations |
| **Multi-region Options** | Deploy pipelines in multiple regions |
| **Open Source Alternatives** | Kafka, Flink, Spark Structured Streaming |

---

<div align="center">

### 🌟 Star this repository if you find it helpful!

Made with ❤️ by [Jaydeep Gohel](https://jaydeepgohel.com)

</div>
