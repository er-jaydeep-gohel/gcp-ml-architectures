# Edge & On-Device ML Inference

This directory contains the Terraform implementation and sample application for the **Edge & On-Device ML Inference Architecture**.

## Architecture Overview

A decentralized **Edge AI architecture** for running ML models directly on edge devices (IoT sensors, mobile phones, factory gateways) using **Vertex AI Edge**, **TensorFlow Lite**, and **Edge TPU**. This architecture minimizes latency, reduces bandwidth costs, and enables offline operation by processing data where it's generated.

### High-Level Diagram

```
┌────────────────────────────────────────────────────────────────────────────────────────────────────────┐
│                                          CLOUD REGION                                                  │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Model Development & Training                                                                    │  │
│  │                                                                                                  │  │
│  │  ┌────────────────┐    ┌────────────────┐    ┌────────────────┐    ┌────────────────┐          │  │
│  │  │ Vertex AI      │───►│ Export to      │───►│ Edge TPU       │───►│ Cloud Storage  │          │  │
│  │  │ Training       │    │ TensorFlow Lite│    │ Compiler       │    │ (model.tflite) │          │  │
│  │  └────────────────┘    └────────────────┘    └────────────────┘    └────────┬───────┘          │  │
│  └──────────────────────────────────────────────────────────────────────────────┼──────────────────┘  │
│                                                                                  │                     │
│  ┌──────────────────────────────────────────────────────────────────────────────▼──────────────────┐  │
│  │  Fleet Management                                                                               │  │
│  │                                                                                                  │  │
│  │  ┌────────────────────────────────────────────────────────────────────────────────────────────┐  │  │
│  │  │  Vertex AI Edge Manager                                                                    │  │  │
│  │  │  • Device Registry (1000s of devices)                                                      │  │  │
│  │  │  • Deployment Groups: [Canary: 1%] [Production: 99%]                                       │  │  │
│  │  │  • Model Versions: v1 (stable), v2 (canary)                                                │  │  │
│  │  └────────────────────────────────────────────────────────────────────────────────────────────┘  │  │
│  └──────────────────────────────────────────────────────────────────┬───────────────────────────────┘  │
│                                                                      │ Sync (when online)              │
└──────────────────────────────────────────────────────────────────────┼─────────────────────────────────┘
                                                                       │
                                                                       │ Download Model
                                                                       │ Upload Logs
                                                                       ▼
┌────────────────────────────────────────────────────────────────────────────────────────────────────────┐
│                                          EDGE LOCATION (Factory / Remote Site)                         │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Edge Gateway / Device                                                                           │  │
│  │                                                                                                  │  │
│  │  ┌────────────────────────────────────────────────────────────────────────────────────────────┐  │  │
│  │  │  Edge Agent (Container / Process)                                                          │  │  │
│  │  │  • Polls Edge Manager for model updates                                                    │  │  │
│  │  │  • Downloads new model versions                                                            │  │  │
│  │  │  • Hot-swaps models (zero downtime)                                                        │  │  │
│  │  │  • Buffers logs for upload                                                                 │  │  │
│  │  └────────────────────────────────────────────────────────────────────────────────────────────┘  │  │
│  │                                         │                                                        │  │
│  │                                         ▼                                                        │  │
│  │  ┌────────────────────────────────────────────────────────────────────────────────────────────┐  │  │
│  │  │  Inference Runtime                                                                         │  │  │
│  │  │  • TensorFlow Lite Interpreter                                                             │  │  │
│  │  │  • Model: defect_detector_v2.tflite (5 MB)                                                 │  │  │
│  │  │  • Latency: 8ms per frame                                                                  │  │  │
│  │  └────────────────────────────────────────────────────────────────────────────────────────────┘  │  │
│  │                                         │                                                        │  │
│  │                                         ▼                                                        │  │
│  │  ┌────────────────────────────────────────────────────────────────────────────────────────────┐  │  │
│  │  │  Edge TPU (Coral Accelerator)                                                              │  │  │
│  │  │  • 4 TOPS (int8)                                                                           │  │  │
│  │  │  • 2W power consumption                                                                    │  │  │
│  │  └────────────────────────────────────────────────────────────────────────────────────────────┘  │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
│                                         ▲                    │                                        │
│                                         │ Read               │ Action                                 │
│                                         │                    ▼                                        │
│  ┌────────────────────────────┐         │         ┌────────────────────────────┐                      │
│  │  Sensor / Camera           │─────────┘         │  Actuator / Alert          │                      │
│  │  • 1920x1080 @ 30 FPS      │                   │  • Stop conveyor belt      │                      │
│  │  • 1000 Hz vibration data  │                   │  • Sound alarm             │                      │
│  └────────────────────────────┘                   └────────────────────────────┘                      │
└────────────────────────────────────────────────────────────────────────────────────────────────────────┘
```

## When to Use

✅ **Use this architecture when:**
- You need **<10ms latency** (autonomous vehicles, robotics, AR/VR)
- **Connectivity is unreliable** (remote factories, shipping containers, agriculture)
- **Privacy is critical** (medical devices, security cameras in sensitive areas)
- You have **high-frequency data** (sensor readings at 1000 Hz)
- You need **offline operation** (devices must work without internet)

❌ **Do NOT use this architecture when:**
- You have **unlimited bandwidth** and **low latency requirements** (use cloud inference)
- Your model is **too large** for edge devices (>1GB models don't fit on most edge hardware)
- You need **frequent model updates** (edge deployment is slower than cloud)

## Implementation Details

### Terraform Resources

- **Cloud Storage**: Buckets for models, TFLite files, and edge logs
- **BigQuery**: Datasets and tables for inference logs and device metrics
- **Artifact Registry**: Container images for edge agents
- **Pub/Sub**: Topics for device telemetry and commands
- **IoT Core**: Device registry for fleet management
- **KMS**: Customer-managed encryption keys and model signing keys
- **IAM**: Least-privilege service accounts for edge agents and training
- **Monitoring**: Dashboards, alerts, and logging

### Security Features

- **Device Authentication**: X.509 certificates for mTLS
- **Model Signing**: Cryptographic signatures to prevent tampering
- **Encryption**: All data at rest encrypted with customer-managed KMS keys
- **Least Privilege**: Edge agents only have permission to download specific models
- **Secure Boot**: Hardware-based secure boot (device-level)

### Networking Model

- **Offline Operation**: Devices function indefinitely without cloud connectivity
- **Store-and-Forward**: Logs buffered locally and uploaded when online
- **Sync Interval**: Configurable polling interval for model updates (default: 5 minutes)

## How to Deploy

### Prerequisites

1. GCP Project with billing enabled
2. Required APIs enabled:
   - Vertex AI API
   - Cloud Storage API
   - BigQuery API
   - Pub/Sub API
   - IoT Core API
   - Cloud KMS API
   - Artifact Registry API

3. Terraform >= 1.5.0 installed
4. Edge TPU Compiler (for Edge TPU compilation)

### Deployment Steps

1. **Initialize Terraform**:
   ```bash
   cd terraform/08-edge-and-on-device-inference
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

## Model Conversion

Convert trained models to TFLite format:

1. **Navigate to tools directory**:
   ```bash
   cd tools
   pip install -r requirements.txt
   ```

2. **Convert model**:
   ```bash
   python convert_model.py \
     --saved-model /path/to/saved_model \
     --output model.tflite \
     --quantization int8 \
     --edge-tpu \
     --benchmark
   ```

3. **Upload to GCS**:
   ```bash
   gsutil cp model.tflite gs://TFLITE_BUCKET/models/v1.tflite
   ```

## Deploying Edge Agent

Build and deploy the edge agent container:

1. **Build container**:
   ```bash
   cd edge_agent
   docker build -t REGION-docker.pkg.dev/PROJECT_ID/REGISTRY/edge-agent:latest .
   ```

2. **Push to Artifact Registry**:
   ```bash
   docker push REGION-docker.pkg.dev/PROJECT_ID/REGISTRY/edge-agent:latest
   ```

3. **Run on edge device**:
   ```bash
   docker run -d \
     -e PROJECT_ID=YOUR_PROJECT \
     -e DEVICE_ID=edge-device-001 \
     -e REGISTRY_ID=REGISTRY_ID \
     -e REGION=us-central1 \
     -e TFLITE_BUCKET=BUCKET_NAME \
     -e BQ_DATASET=DATASET_ID \
     -e TELEMETRY_TOPIC=TOPIC_NAME \
     -v /path/to/credentials.json:/app/credentials.json \
     -e GOOGLE_APPLICATION_CREDENTIALS=/app/credentials.json \
     REGION-docker.pkg.dev/PROJECT_ID/REGISTRY/edge-agent:latest
   ```

## Testing with Sample App

The `app/` directory contains a Python script to verify the setup.

### Setup

1. **Install Dependencies**:
   ```bash
   cd app
   pip install -r requirements.txt
   ```

2. **Create a test TFLite model** (or use an existing one)

3. **Run the Test App**:
   ```bash
   python main.py \
     --project-id YOUR_PROJECT_ID \
     --region us-central1 \
     --registry-id REGISTRY_ID \
     --device-id test-device-001 \
     --tflite-bucket TFLITE_BUCKET \
     --model-path /path/to/model.tflite \
     --bq-dataset DATASET_ID \
     --bq-table inference_logs \
     --telemetry-topic TELEMETRY_TOPIC \
     --num-inferences 10
   ```

### What the Test App Does

1. **Registers Device**: Creates test device in IoT Core
2. **Uploads Model**: Uploads TFLite model to GCS
3. **Simulates Inference**: Generates synthetic inference logs
4. **Uploads Logs**: Inserts logs into BigQuery
5. **Sends Telemetry**: Publishes device metrics to Pub/Sub
6. **Validates**: Queries BigQuery to verify logs

## Cost Estimation

### One-Time Hardware Costs

| Hardware | Cost | Notes |
|----------|------|-------|
| Raspberry Pi 4 (4GB) | $55 | Base compute |
| Coral Edge TPU USB | $60 | ML acceleration |
| Camera Module | $25 | Optional |
| Power Supply + Case | $20 | Accessories |
| **Total per Device** | **~$160** | One-time cost |

### Monthly Cloud Costs (1000 devices)

| Service | Usage | Estimated Cost |
|---------|-------|----------------|
| Cloud Storage | 100GB models + logs | $2/month |
| BigQuery Storage | 50GB | $1/month |
| BigQuery Queries | 100GB processed | $0.50/month |
| Pub/Sub | 1M messages/day | $40/month |
| IoT Core | 1000 devices | $0.50/month |
| Cloud KMS | 2 keys | $2/month |
| **Total** | | **~$46/month** |

### Cost Optimization Tips

- **Bandwidth Savings**: Only upload "interesting" events (defects) instead of all frames
- **Quantization**: Use int8 quantization to reduce model size by 4x
- **Log Buffering**: Batch logs before uploading to reduce API calls
- **Lifecycle Policies**: Auto-delete old logs after 90 days

## Open Source Alternatives

### TensorFlow Lite
- **Description**: Lightweight ML framework for mobile/edge
- **Pros**: Open-source, optimized for mobile CPUs
- **Cons**: Requires manual fleet management (no managed service like Edge Manager)

### NVIDIA Jetson
- **Description**: Edge AI platform with GPU acceleration
- **Pros**: Powerful (can run large models), good for robotics
- **Cons**: Higher cost ($100-$500) and power consumption (10-30W) than Coral

### ONNX Runtime
- **Description**: Cross-platform inference engine
- **Pros**: Framework-agnostic (supports PyTorch, TensorFlow, etc.)
- **Cons**: Larger binary size than TFLite, less optimized for mobile

## Troubleshooting

### Common Issues

1. **Model download fails**
   - Check edge agent service account permissions
   - Verify network connectivity
   - Check GCS bucket access

2. **High inference latency**
   - Ensure Edge TPU is properly connected
   - Verify model is compiled for Edge TPU
   - Check CPU/memory usage on device

3. **Logs not appearing in BigQuery**
   - Verify BigQuery dataset and table exist
   - Check service account permissions
   - Review edge agent logs for errors

4. **Device offline**
   - Check network connectivity
   - Verify IoT Core device registration
   - Review device heartbeat metrics

## Monitoring & Observability

### Key Metrics to Monitor

- **Device Online Status**: Track which devices are connected
- **Inference Latency**: Monitor P95 latency (alert if >20ms)
- **Model Update Success Rate**: Track deployment success
- **Device Temperature**: Alert if temperature >70°C
- **Error Rate**: Monitor failed inferences

### Dashboards

Access the monitoring dashboard:
```
https://console.cloud.google.com/monitoring/dashboards
```

### Logs

View device logs:
```bash
gcloud logging read "resource.type=cloudiot_device" --limit 50
```

## Security Considerations

### Device Security
- **Authentication**: Devices authenticate using X.509 certificates (mTLS)
- **Model Integrity**: Models cryptographically signed and verified before loading
- **Least Privilege**: Edge agents only download models for assigned group
- **Physical Security**: Devices should be physically secured in sensitive environments

### Data Protection
- All data encrypted at rest with CMEK
- Logs buffered locally and uploaded over encrypted connections
- No raw sensor data sent to cloud (privacy-preserving)

### Compliance
- **Local Processing**: Sensitive data processed locally (HIPAA, GDPR compliant)
- **Audit Logs**: Cloud Audit Logs track all API calls
- **Data Residency**: Data stays on device unless explicitly uploaded

## Architecture Comparison

| Category | Description |
|----------|-------------|
| **Architecture Name** | Edge & On-Device ML Inference |
| **GCP Services Used** | Vertex AI Training, TFLite, Edge TPU, Edge Manager, GCS |
| **Flow Summary** | Train → Export → Compile → Deploy to Fleet → On-Device Inference |
| **ML Lifecycle Stage** | Edge Deployment & Inference |
| **Advantages** | Ultra-low latency, offline operation, privacy, cost savings |
| **Disadvantages** | Model size limits, deployment complexity, hardware constraints |
| **Scalability** | Thousands of devices per fleet |
| **Security Controls** | mTLS, Model Signing, Secure Boot, Physical Security |
| **Cost Strategy** | Bandwidth savings, one-time hardware cost, quantization |
| **Best Use Cases** | Robotics, AR/VR, remote IoT, medical devices, security cameras |

## Best Practices

✅ **Quantize to int8**: Essential for Edge TPU performance (4x speedup)
✅ **Implement Store-and-Forward**: Buffer logs and upload when connectivity is available
✅ **Secure Physical Access**: Lock devices in cabinets in sensitive areas
✅ **Use Docker Containers**: Package application logic in containers for easy updates
✅ **Test on Hardware**: Always test on physical devices before fleet deployment
✅ **Staged Rollouts**: Deploy to 1% → 10% → 100% to minimize risk
✅ **Monitor Temperature**: Set alerts for overheating devices

## Next Steps

1. Train a model in Vertex AI
2. Convert to TFLite with int8 quantization
3. Compile for Edge TPU
4. Upload to Cloud Storage
5. Register edge devices in IoT Core
6. Deploy edge agent to devices
7. Monitor fleet via dashboard

## Support

For issues or questions:
- Check Cloud Logging for detailed error messages
- Review IoT Core device status
- Consult Edge TPU documentation: https://coral.ai/docs/
- Open an issue in the repository

---

<div align="center">

### 🌟 Star this repository if you find it helpful!

Made with ❤️ by [Jaydeep Gohel](https://jaydeepgohel.com)

</div>
