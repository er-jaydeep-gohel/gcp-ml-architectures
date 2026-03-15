# 08. Edge & On-Device ML Inference

## Summary

A decentralized **Edge AI architecture** for running ML models directly on edge devices (IoT sensors, mobile phones, factory gateways) using **Vertex AI Edge**, **TensorFlow Lite**, and **Edge TPU**. This architecture minimizes latency, reduces bandwidth costs, and enables offline operation by processing data where it's generated.

---

## Intent / Problem

**Problem**: Cloud-centric ML faces critical limitations:
*   **Latency**: Sending video frames to the cloud and back takes 100-500ms (too slow for robotics, AR/VR).
*   **Bandwidth**: Uploading high-frequency sensor data (1000 Hz) is prohibitively expensive.
*   **Connectivity**: Remote locations (oil rigs, ships, mines) have intermittent or no internet.
*   **Privacy**: Medical devices and cameras cannot send raw data to the cloud (HIPAA, GDPR).
*   **Cost**: Cloud inference costs scale linearly with volume.

**Intent**: Deploy ML to the edge to:
*   **Ultra-Low Latency**: <10ms inference for real-time control loops.
*   **Offline Operation**: Devices function without internet connectivity.
*   **Privacy**: Data never leaves the device.
*   **Cost Reduction**: Eliminate cloud ingress/egress and compute costs.

---

## When to Use

✅ **Use this architecture when:**
*   You need **<10ms latency** (autonomous vehicles, robotics, AR/VR).
*   **Connectivity is unreliable** (remote factories, shipping containers, agriculture).
*   **Privacy is critical** (medical devices, security cameras in sensitive areas).
*   You have **high-frequency data** (sensor readings at 1000 Hz).
*   You need **offline operation** (devices must work without internet).

❌ **Do NOT use this architecture when:**
*   You have **unlimited bandwidth** and **low latency requirements** (use cloud inference).
*   Your model is **too large** for edge devices (>1GB models don't fit on most edge hardware).
*   You need **frequent model updates** (edge deployment is slower than cloud).

---

## Google Cloud Architecture Framework Mapping

### Operational Excellence ✅
*   **Centralized Management**: Vertex AI Edge Manager orchestrates deployments to thousands of devices.
*   **OTA Updates**: Over-the-air model updates without physical access.
*   **Fleet Management**: Group devices and deploy to specific cohorts (canary, production).

### Security ✅
*   **Device Authentication**: Devices authenticate via X.509 certificates (mTLS).
*   **Model Signing**: Models are cryptographically signed to prevent tampering.
*   **Least Privilege**: Edge agents only have permission to download specific models.

### Reliability ✅
*   **Offline Resilience**: Devices continue to function indefinitely without cloud connectivity.
*   **Atomic Updates**: Model updates are atomic (never leave device in a broken state).
*   **Rollback**: Automatically revert to previous model version if new one crashes.

### Cost Optimization ✅
*   **Bandwidth Savings**: Only upload "interesting" events (anomalies, defects) instead of raw streams.
*   **Cloud Cost Reduction**: Eliminate cloud inference costs (pay only for edge hardware).
*   **Quantization**: Use int8 quantization to reduce model size and inference time by 4x.

### Performance Efficiency ✅
*   **Hardware Acceleration**: Edge TPU provides 4 TOPS (trillion operations/sec) for $25.
*   **Optimized Models**: TensorFlow Lite models are optimized for mobile/edge CPUs.

---

## Vertex AI Best Practices Mapping

✅ **Quantize Models**: Use int8 quantization for 4x speedup on Edge TPU.
✅ **Test on Hardware**: Always test models on physical devices before fleet deployment.
✅ **Implement Store-and-Forward**: Buffer logs and upload when connectivity is available.
✅ **Use Staged Rollouts**: Deploy to 1% of devices first (canary).

---

## GCP Services Used

| Service | Purpose | Configuration |
| :--- | :--- | :--- |
| **Vertex AI Training** | Train Models | Export to TensorFlow Lite format. |
| **TensorFlow Lite** | On-Device Inference | Optimized for mobile/edge CPUs. |
| **Edge TPU Compiler** | Hardware Optimization | Compile models for Coral Edge TPU. |
| **Vertex AI Edge Manager** | Fleet Orchestration | Deploy models to device fleets. |
| **Cloud Storage** | Model Artifacts | Stores .tflite model files. |
| **BigQuery** | Aggregated Logs | Stores edge logs (synced when online). |

---

## Architecture Diagram (ASCII)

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

---

## Detailed Flow Explanation

### Phase 1: Model Development & Optimization
1.  **Training**: Train a model in Vertex AI (e.g., MobileNetV2 for image classification).
2.  **Export**: Export the model to TensorFlow Lite format (`.tflite`).
3.  **Quantization**: Apply post-training quantization (int8) to reduce model size by 4x.
4.  **Edge TPU Compilation**: Compile the model for Edge TPU using the Edge TPU Compiler.
5.  **Upload**: Upload the optimized model to Cloud Storage.

### Phase 2: Fleet Management & Deployment
1.  **Registration**: Register the new model version in Vertex AI Edge Manager.
2.  **Deployment Configuration**: Create a deployment targeting a specific device group:
    *   **Canary**: Deploy to 1% of devices (e.g., 10 out of 1000 cameras).
    *   **Production**: After validation, deploy to remaining 99%.
3.  **Sync**: Edge devices poll the Edge Manager API (e.g., every 5 minutes) to check for updates.

### Phase 3: On-Device Inference
1.  **Download**: The Edge Agent downloads the new model version from Cloud Storage.
2.  **Hot-Swap**: The agent loads the new model into memory and atomically switches from the old model (zero downtime).
3.  **Sensor Data**: The device reads data from sensors (camera frames, vibration readings).
4.  **Inference**: The TensorFlow Lite runtime runs inference on the Edge TPU:
    *   **Input**: 224x224 image.
    *   **Output**: Defect probability (0.92 = defect detected).
    *   **Latency**: 8ms.
5.  **Action**: If defect probability > 0.9:
    *   Stop the conveyor belt (via GPIO).
    *   Sound an alarm.
    *   Capture the image and buffer it for upload.

### Phase 4: Logging & Telemetry
1.  **Buffering**: The Edge Agent buffers inference logs (timestamp, prediction, confidence) locally.
2.  **Upload**: When internet connectivity is available, logs are uploaded to BigQuery for analysis.
3.  **Metrics**: The agent sends heartbeat and health metrics to Cloud Monitoring.

---

## Security Design

### Device Security
*   **Authentication**: Devices authenticate using X.509 certificates (mTLS) when connecting to Edge Manager.
*   **Model Integrity**: Models are cryptographically signed; the Edge Agent verifies the signature before loading.
*   **Least Privilege**: Edge Agent only has permission to download models for its assigned group.

### Infrastructure Security
*   **Physical Security**: Devices should be physically secured (locked cabinets) in sensitive environments.
*   **Secure Boot**: Use hardware-based secure boot to prevent tampering with the OS.

---

## Data Governance & Lineage

### Fleet Tracking
*   **Device Registry**: Edge Manager tracks which model version is running on which device.
*   **Audit**: Logs record when models were deployed and by whom.

---

## Monitoring & Observability

### Device Metrics
*   **Heartbeat**: Devices send periodic heartbeats to confirm they're online.
*   **Inference Latency**: Monitor P95 latency on-device.
*   **Model Version**: Track which version is running on each device.

### Operational Metrics
*   **Deployment Progress**: Monitor how many devices have successfully updated.
*   **Error Rate**: Monitor devices that failed to download or load the model.

---

## Scalability & Cost

### Scalability
*   **Fleet Size**: Manage thousands of devices as a single group.
*   **Staged Rollouts**: Deploy to 1% -> 10% -> 100% to minimize risk.

### Cost Optimization
*   **Bandwidth**: Only upload "interesting" events (defects detected) instead of all frames.
*   **Hardware**: Edge TPU costs $25-75 per device (one-time cost vs. ongoing cloud costs).

---

## Compliance & Reliability

### Regulatory Compliance
*   **Local Processing**: Ensure sensitive video feeds are processed locally and never stored in the cloud (HIPAA, GDPR).

### Reliability & DR
*   **Offline Mode**: Devices function indefinitely without cloud connectivity.
*   **Rollback**: If a new model crashes, the Edge Agent automatically reverts to the previous version.

---

## Failure Modes & Mitigations

| Failure Mode | Impact | Probability | Mitigation |
| :--- | :--- | :--- | :--- |
| Model Download Fails | Device stuck on old version | Medium | Retry with exponential backoff, alert after 3 failures |
| Model Crashes | Inference stops | Low | Automatic rollback to previous version |
| Hardware Failure | Device offline | Medium | Redundant devices in critical locations |
| Network Partition | Can't upload logs | High | Store-and-forward buffer (upload when online) |

---

## Testing Strategy

### Hardware-in-the-Loop
*   **Lab Testing**: Test models on physical devices in a lab before fleet deployment.
*   **Latency Testing**: Measure inference latency on target hardware (Raspberry Pi, Coral).

### System Tests
*   **Canary Deployment**: Deploy to 1 device first and monitor for 24 hours.

---

## Best Practices Checklist

*   ✅ **Quantize to int8**: Essential for Edge TPU performance.
*   ✅ **Implement Store-and-Forward**: Buffer logs and upload when connectivity is available.
*   ✅ **Secure Physical Access**: Lock devices in cabinets in sensitive areas.
*   ✅ **Use Docker Containers**: Package application logic in containers for easy updates.
*   ✅ **Test on Hardware**: Always test on physical devices before fleet deployment.

---

## Alternatives & Tradeoffs

### Alternative 1: TensorFlow.js (Browser)
*   **Pros**: Runs in web browsers (no app installation).
*   **Cons**: Limited to browser environment. No access to hardware accelerators.
*   **Tradeoff**: Use TF.js for web apps; use TFLite for native apps and IoT.

### Alternative 2: ML Kit (Mobile)
*   **Pros**: Easy integration for iOS/Android apps. Pre-trained models available.
*   **Cons**: Limited to mobile devices. Less control than TFLite.
*   **Tradeoff**: Use ML Kit for quick prototypes; use TFLite for production.

### Alternative 3: ONNX Runtime (Cross-Platform)
*   **Pros**: Framework-agnostic (supports PyTorch, TensorFlow, etc.).
*   **Cons**: Larger binary size than TFLite. Less optimized for mobile.
*   **Tradeoff**: Use ONNX for cross-framework compatibility; use TFLite for mobile optimization.

---

## Open Source Alternatives

### TensorFlow Lite
*   **Description**: Lightweight ML framework for mobile/edge.
*   **Pros**: Open-source, optimized for mobile CPUs.
*   **Cons**: Requires manual fleet management (no managed service like Edge Manager).

### NVIDIA Jetson
*   **Description**: Edge AI platform with GPU acceleration.
*   **Pros**: Powerful (can run large models). Good for robotics.
*   **Cons**: Higher cost ($100-$500) and power consumption (10-30W) than Coral.

---

## Architecture Comparison Table

| Category | Description |
| :--- | :--- |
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
| **Multi-region Options** | Deploy fleets in multiple geographic regions |
| **Open Source Alternatives** | TensorFlow Lite, ONNX Runtime, NVIDIA Jetson |

---

<div align="center">

### 🌟 Star this repository if you find it helpful!

Made with ❤️ by [Jaydeep Gohel](https://jaydeepgohel.com)

</div>
