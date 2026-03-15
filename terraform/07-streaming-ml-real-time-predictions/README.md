# Streaming ML & Real-Time Event Processing

This directory contains the Terraform implementation and sample application for the **Streaming ML & Real-Time Event Processing Architecture**.

## Architecture Overview

An event-driven **Streaming ML architecture** using **Pub/Sub** for ingestion and **Dataflow** for real-time processing and prediction. This architecture enables making ML predictions on data as it arrives (stream) rather than waiting for batches, critical for use cases like fraud detection, anomaly detection, and dynamic pricing.

### High-Level Diagram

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

## When to Use

✅ **Use this architecture when:**
- You need to **detect fraud** in real-time (block transactions before they complete)
- You need **anomaly detection** on sensor data (IoT, manufacturing)
- You need **dynamic pricing** based on real-time demand
- You need to **enrich event streams** with ML predictions for downstream systems
- Your data arrives as a **continuous stream** (clickstreams, logs, IoT)

❌ **Do NOT use this architecture when:**
- You can wait **hours/days** for results (use Batch Prediction)
- You have **extremely high throughput** with simple logic (consider simple Cloud Functions)
- You need **<100ms latency** (use Online Prediction directly, skip Dataflow)

## Implementation Details

### Terraform Resources

- **VPC**: Private network with subnets, Cloud NAT, and firewall rules
- **Pub/Sub**: Input topic, output topic, DLQ topic with subscriptions
- **BigQuery**: Predictions dataset and DLQ table with partitioning
- **Cloud Storage**: Buckets for Dataflow temp/staging and models
- **KMS**: Customer-managed encryption keys for data encryption
- **Dataflow**: Streaming pipeline with private workers
- **IAM**: Least-privilege service accounts for all components
- **Monitoring**: Dashboards, alerts, and logging

### Security Features

- **Encryption**: All data at rest encrypted with customer-managed KMS keys
- **Private Connectivity**: VPC with private IP, Cloud NAT for outbound access
- **IAM**: Dedicated service accounts with minimal permissions
- **Network Security**: Firewall rules, no public IPs on workers
- **Audit Logging**: Cloud Audit Logs for all API calls

### Networking Model

- **Private VPC**: All resources deployed in private subnet
- **Cloud NAT**: Outbound internet access for workers
- **VPC Service Controls**: (Optional) Service perimeter for data exfiltration prevention
- **Private Google Access**: Access to GCP APIs without public IPs

## How to Deploy

### Prerequisites

1. GCP Project with billing enabled
2. Required APIs enabled:
   - Dataflow API
   - Pub/Sub API
   - BigQuery API
   - Cloud Storage API
   - Vertex AI API
   - Cloud KMS API
   - Compute Engine API

3. Terraform >= 1.5.0 installed

### Deployment Steps

1. **Initialize Terraform**:
   ```bash
   cd terraform/07-streaming-ml-real-time-predictions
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

## Deploying the Dataflow Pipeline

After Terraform creates the infrastructure, deploy the streaming pipeline:

1. **Navigate to pipeline directory**:
   ```bash
   cd pipeline
   ```

2. **Install dependencies**:
   ```bash
   pip install -r requirements.txt
   ```

3. **Deploy pipeline**:
   ```bash
   bash deploy.sh \
     YOUR_PROJECT_ID \
     us-central1 \
     INPUT_SUBSCRIPTION \
     OUTPUT_TOPIC \
     DLQ_TOPIC \
     PROJECT:DATASET.TABLE \
     PROJECT:DATASET.DLQ_TABLE \
     TEMP_BUCKET \
     STAGING_BUCKET \
     SERVICE_ACCOUNT_EMAIL \
     NETWORK \
     SUBNETWORK
   ```

## Testing with Sample App

The `app/` directory contains a Python script to verify the setup.

### Setup

1. **Install Dependencies**:
   ```bash
   cd app
   pip install -r requirements.txt
   ```

2. **Set Environment Variables**:
   ```bash
   export GOOGLE_APPLICATION_CREDENTIALS=/path/to/service-account-key.json
   ```

3. **Run the Test App**:
   ```bash
   python main.py \
     --project-id YOUR_PROJECT_ID \
     --input-topic INPUT_TOPIC_NAME \
     --input-subscription INPUT_SUBSCRIPTION_NAME \
     --predictions-dataset PREDICTIONS_DATASET \
     --predictions-table PREDICTIONS_TABLE \
     --dlq-table DLQ_TABLE \
     --num-events 100
   ```

### What the Test App Does

1. **Generates Synthetic Events**: Creates 100 event records
2. **Publishes to Pub/Sub**: Sends events to input topic
3. **Monitors Pipeline**: Waits for processing
4. **Validates Predictions**: Queries BigQuery for results
5. **Checks DLQ**: Verifies error handling

## Cost Estimation

### Monthly Cost Breakdown (Assumptions: 1M events/day, n1-standard-2 workers)

| Service | Usage | Estimated Cost |
|---------|-------|----------------|
| Dataflow (Streaming Engine) | 24/7 processing | $300-400/month |
| Pub/Sub | 1M messages/day | $40/month |
| BigQuery Storage | 100GB | $2/month |
| BigQuery Streaming Inserts | 1M rows/day | $50/month |
| Cloud Storage | 100GB | $2/month |
| Cloud KMS | 1 key | $1/month |
| VPC/Networking | Standard | $5-10/month |
| **Total** | | **~$400-505/month** |

### Cost Optimization Tips

- Enable **Streaming Engine** (30-50% savings on workers)
- Use **autoscaling** to scale down during low traffic
- Filter irrelevant events early in pipeline
- Use **Flex templates** for faster startup
- Optimize window duration to balance latency and throughput

## Open Source Alternatives

### Apache Kafka
- **Description**: Distributed event streaming platform
- **Pros**: Industry standard, high throughput
- **Cons**: Operational complexity (brokers, ZooKeeper) vs Pub/Sub (serverless)

### Apache Flink
- **Description**: Stream processing framework
- **Pros**: Low latency, exactly-once semantics
- **Cons**: Requires managing Flink clusters (on K8s or VMs)

### Apache Spark Structured Streaming
- **Description**: Streaming API for Spark
- **Pros**: Unified batch and streaming API
- **Cons**: Higher latency than Flink/Dataflow

## Troubleshooting

### Common Issues

1. **High system lag**
   - Increase max workers
   - Enable Streaming Engine
   - Optimize DoFn logic
   - Check for bottlenecks in BigQuery writes

2. **Messages in DLQ**
   - Check DLQ table for error messages
   - Validate input message schema
   - Review Cloud Logging for detailed errors

3. **Pipeline fails to start**
   - Verify service account permissions
   - Check VPC/subnet configuration
   - Ensure all APIs are enabled

4. **High costs**
   - Enable autoscaling
   - Use Streaming Engine
   - Optimize worker machine type
   - Filter events early

## Monitoring & Observability

### Key Metrics to Monitor

- **System Lag**: How far behind is the pipeline (alert if >5 minutes)
- **Backlog**: Number of unprocessed messages
- **Throughput**: Elements processed per second
- **Error Rate**: Percentage of messages in DLQ
- **Worker Count**: Number of active workers

### Dashboards

Access the monitoring dashboard:
```
https://console.cloud.google.com/monitoring/dashboards
```

### Logs

View Dataflow logs:
```bash
gcloud logging read "resource.type=dataflow_step" --limit 50
```

## Security Considerations

### Data Protection
- All data encrypted at rest with CMEK
- Data in transit encrypted with TLS
- No data leaves GCP network (private IPs)

### Access Control
- Service accounts follow least-privilege principle
- IAM conditions for time-based access (optional)
- VPC Service Controls for data perimeter

### Compliance
- Cloud Audit Logs enabled for all API calls
- Data residency: Process data in same region as storage
- GDPR/HIPAA: Use appropriate data handling policies
- PII masking in pipeline before writing to BigQuery

## Architecture Comparison

| Category | Description |
|----------|-------------|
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

## Best Practices

✅ **Use RunInference**: For low-latency predictions (load model in Dataflow)
✅ **Implement Dead Letter Queues**: Never let a bad message crash the pipeline
✅ **Enable Streaming Engine**: Reduces costs and improves performance
✅ **Monitor System Lag**: Set alerts for lag >5 minutes
✅ **Use Exactly-Once**: Critical for financial or fraud use cases
✅ **Batch API Calls**: Micro-batch requests to Vertex AI Endpoint for efficiency

## Next Steps

1. Deploy a trained model to Vertex AI Model Registry
2. Customize the pipeline logic for your use case
3. Set up alerting for production workloads
4. Configure VPC Service Controls for enhanced security
5. Implement feature enrichment from Vertex Feature Store

## Support

For issues or questions:
- Check Cloud Logging for detailed error messages
- Review Dataflow documentation: https://cloud.google.com/dataflow/docs
- Open an issue in the repository

---

<div align="center">

### 🌟 Star this repository if you find it helpful!

Made with ❤️ by [Jaydeep Gohel](https://jaydeepgohel.com)

</div>
