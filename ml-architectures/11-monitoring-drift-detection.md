# 11. Model Monitoring & Drift Detection

## Summary

A comprehensive **Model Monitoring architecture** using **Vertex AI Model Monitoring** to detect training-serving skew, prediction drift, and feature attribution drift in production models. This architecture ensures models remain accurate over time by alerting teams when model performance degrades or input distributions shift.

---

## Intent / Problem

**Problem**: Production models silently degrade:
*   **Concept Drift**: The relationship between features and labels changes (e.g., COVID changes shopping patterns).
*   **Data Drift**: Input feature distributions shift (e.g., new user demographics).
*   **Training-Serving Skew**: Production data differs from training data.
*   **Silent Failures**: Models return predictions even when confidence is low.
*   **No Alerts**: Teams discover model failures weeks later through business metrics.

**Intent**: Build a monitoring system that:
*   **Detects Drift**: Automatically identifies when input or output distributions change.
*   **Alerts Teams**: Sends notifications when drift exceeds thresholds.
*   **Tracks Performance**: Monitors prediction quality metrics over time.
*   **Enables Debugging**: Provides detailed logs for root cause analysis.

---

## When to Use

✅ **Use this architecture when:**
*   You have **production models** serving real traffic.
*   Your data distribution **changes over time** (seasonality, trends).
*   You need **SLAs** on model accuracy.
*   You operate in **regulated industries** requiring monitoring (finance, healthcare).
*   You want to **detect issues proactively** before business impact.

❌ **Do NOT use this architecture when:**
*   You have **static data** that never changes.
*   You are in **early R&D** (no production deployment yet).

---

## Google Cloud Architecture Framework Mapping

### Operational Excellence ✅
*   **Automated Monitoring**: Continuous drift detection without manual intervention.
*   **Alerting**: Integration with Cloud Monitoring for notifications.
*   **Dashboards**: Pre-built dashboards for visualizing drift metrics.

### Security ✅
*   **Access Control**: IAM controls who can view monitoring data.
*   **Data Privacy**: Sampling strategies to avoid logging sensitive data.

### Reliability ✅
*   **Early Warning**: Detect issues before they impact users.
*   **Automatic Rollback**: Trigger rollback when drift exceeds threshold.

### Cost Optimization ✅
*   **Sampling**: Monitor a sample of predictions (e.g., 10%) to reduce costs.
*   **Alerting**: Only investigate when alerts fire (not continuous manual checks).

### Performance Efficiency ✅
*   **Real-time Analysis**: Drift detection runs continuously on streaming data.

---

## Vertex AI Best Practices Mapping

✅ **Enable Request Logging**: Required for drift detection.
✅ **Set Drift Thresholds**: Configure alerts based on business requirements.
✅ **Monitor Feature Attribution**: Detect which features are drifting.
✅ **Use Ground Truth**: Collect labels for production predictions to measure accuracy.

---

## GCP Services Used

| Service | Purpose | Configuration |
| :--- | :--- | :--- |
| **Vertex AI Model Monitoring** | Drift Detection | Skew, drift, and attribution monitoring. |
| **BigQuery** | Log Storage | Stores prediction requests/responses. |
| **Cloud Monitoring** | Alerting | Sends alerts when drift detected. |
| **Cloud Logging** | Detailed Logs | Stores detailed monitoring logs. |
| **Vertex AI Endpoint** | Prediction Serving | Generates predictions to monitor. |

---

## Architecture Diagram (ASCII)

```
┌────────────────────────────────────────────────────────────────────────────────────────────────────────┐
│                                          PRODUCTION SERVING                                            │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Vertex AI Endpoint                                                                              │  │
│  │  • Model: fraud-detector-v2                                                                      │  │
│  │  • Request Logging: ENABLED (Sample: 10%)                                                        │  │
│  └──────────────────────────────────────┬───────────────────────────────────────────────────────────┘  │
│                                         │ Predictions + Logging                                       │
└─────────────────────────────────────────┼─────────────────────────────────────────────────────────────┘
                                          │
┌─────────────────────────────────────────▼─────────────────────────────────────────────────────────────┐
│                                    DATA COLLECTION                                                     │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  BigQuery: Prediction Logs                                                                       │  │
│  │                                                                                                  │  │
│  │  Table: ml_monitoring.fraud_predictions                                                          │  │
│  │  ┌────────────────────────────────────────────────────────────────────────────────────────────┐  │  │
│  │  │ timestamp          | user_id | transaction_amt | merchant_cat | prediction | confidence   │  │  │
│  │  ├────────────────────────────────────────────────────────────────────────────────────────────┤  │  │
│  │  │ 2024-02-15 10:00:00| 12345   | 500.00          | retail       | 0.05       | 0.95         │  │  │
│  │  │ 2024-02-15 10:01:00| 67890   | 2000.00         | travel       | 0.92       | 0.92         │  │  │
│  │  │ ...                                                                                          │  │  │
│  │  └────────────────────────────────────────────────────────────────────────────────────────────┘  │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
│                                         │                                                             │
└─────────────────────────────────────────┼─────────────────────────────────────────────────────────────┘
                                          │
┌─────────────────────────────────────────▼─────────────────────────────────────────────────────────────┐
│                                    DRIFT DETECTION (VERTEX AI MODEL MONITORING)                        │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Monitoring Job Configuration                                                                    │  │
│  │  • Baseline: Training data distribution (fraud_train_2024_01)                                    │  │
│  │  • Target: Production predictions (last 24 hours)                                                │  │
│  │  • Frequency: Hourly                                                                             │  │
│  │  • Sampling: 10% of predictions                                                                  │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Drift Analysis                                                                                  │  │
│  │                                                                                                  │  │
│  │  ┌────────────────────────────┐    ┌────────────────────────────┐    ┌──────────────────────┐   │  │
│  │  │ 1. Training-Serving Skew   │    │ 2. Prediction Drift        │    │ 3. Feature           │   │  │
│  │  │                            │    │                            │    │    Attribution Drift │   │  │
│  │  │ Compare:                   │    │ Compare:                   │    │                      │   │  │
│  │  │ • Training data features   │    │ • Prediction distribution  │    │ Identify:            │   │  │
│  │  │ • Production features      │    │   (Week 1 vs Week 2)       │    │ • Which features     │   │  │
│  │  │                            │    │                            │    │   changed most       │   │  │
│  │  │ Metric: Jensen-Shannon     │    │ Metric: Jensen-Shannon     │    │                      │   │  │
│  │  │ Threshold: 0.1             │    │ Threshold: 0.1             │    │ Method: SHAP values  │   │  │
│  │  └────────────┬───────────────┘    └────────────┬───────────────┘    └──────────┬───────────┘   │  │
│  │               │ ALERT                           │ ALERT                         │ ALERT         │  │
│  │               ▼                                 ▼                               ▼               │  │
│  │  ┌────────────────────────────────────────────────────────────────────────────────────────────┐  │  │
│  │  │  Drift Detected!                                                                           │  │  │
│  │  │  • Feature: "transaction_amt" - Distribution shifted (JS divergence: 0.15 > 0.1)          │  │  │
│  │  │  • Prediction: Fraud rate increased from 2% to 8%                                         │  │  │
│  │  └────────────────────────────────────────────────────────────────────────────────────────────┘  │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────────────────────────────────────────────┘
                                          │
┌─────────────────────────────────────────▼─────────────────────────────────────────────────────────────┐
│                                    ALERTING & RESPONSE                                                 │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Cloud Monitoring Alerts                                                                         │  │
│  │                                                                                                  │  │
│  │  Alert Policy: "Fraud Model Drift"                                                              │  │
│  │  • Condition: JS divergence > 0.1                                                               │  │
│  │  • Notification Channels: [Email, Slack, PagerDuty]                                             │  │
│  └──────────────────────────────────────┬───────────────────────────────────────────────────────────┘  │
│                                         │ Trigger                                                     │
│                                         ▼                                                             │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Response Actions                                                                                │  │
│  │                                                                                                  │  │
│  │  ┌────────────────┐    ┌────────────────┐    ┌────────────────┐    ┌────────────────┐          │  │
│  │  │ 1. Investigate │───►│ 2. Retrain     │───►│ 3. A/B Test    │───►│ 4. Deploy New  │          │  │
│  │  │ (Dashboard)    │    │ (New Data)     │    │ (Canary)       │    │ (Full Rollout) │          │  │
│  │  └────────────────┘    └────────────────┘    └────────────────┘    └────────────────┘          │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────────────────────────────────────────────┘
```

---

## Detailed Flow Explanation

### Phase 1: Data Collection
1.  **Prediction Logging**: Vertex AI Endpoint logs 10% of prediction requests/responses to BigQuery.
2.  **Schema**: Each log entry includes:
    *   Input features (transaction_amt, merchant_cat, etc.).
    *   Prediction (fraud_probability).
    *   Confidence score.
    *   Timestamp.

### Phase 2: Drift Detection
1.  **Baseline**: Define a baseline distribution (training data from January 2024).
2.  **Target**: Compare against production data (last 24 hours).
3.  **Analysis**: Vertex AI Model Monitoring runs three types of analysis:
    *   **Training-Serving Skew**: Compares training data distribution vs production data distribution.
        *   Metric: Jensen-Shannon (JS) divergence.
        *   Example: `transaction_amt` mean shifted from $100 to $500 (JS = 0.15).
    *   **Prediction Drift**: Compares prediction distribution over time.
        *   Example: Fraud rate increased from 2% (Week 1) to 8% (Week 2).
    *   **Feature Attribution Drift**: Identifies which features contribute most to drift.
        *   Method: SHAP values.
        *   Example: `merchant_cat` importance increased by 30%.

### Phase 3: Alerting
1.  **Threshold Exceeded**: If JS divergence > 0.1, an alert is triggered.
2.  **Notification**: Cloud Monitoring sends alerts via:
    *   Email to the ML team.
    *   Slack message to #ml-alerts channel.
    *   PagerDuty for on-call engineer.

### Phase 4: Response
1.  **Investigation**: ML Engineer opens the Vertex AI Monitoring dashboard to visualize drift.
2.  **Root Cause**: Discovers that a new merchant category ("crypto") was introduced, which wasn't in training data.
3.  **Retrain**: Retrains the model with recent data including "crypto" transactions.
4.  **Deploy**: Deploys the new model via canary (10% traffic) and monitors for improvement.

---

## Security Design

### Access Control
*   **IAM**: `roles/aiplatform.modelMonitoringUser` to view monitoring data.
*   **Data Privacy**: Sampling reduces exposure of sensitive data in logs.

---

## Data Governance & Lineage

### Audit Trail
*   **Monitoring Logs**: Record when drift was detected and who was notified.

---

## Monitoring & Observability

### Drift Metrics
*   **JS Divergence**: Measure of distribution difference (0 = identical, 1 = completely different).
*   **Prediction Drift**: Change in prediction distribution over time.
*   **Feature Drift**: Per-feature drift scores.

---

## Scalability & Cost

### Scalability
*   **High Throughput**: Can monitor millions of predictions per day.

### Cost Optimization
*   **Sampling**: Monitor 10% of predictions instead of 100% to reduce BigQuery storage costs.

---

## Compliance & Reliability

### Regulatory Compliance
*   **Model Validation**: Continuous monitoring ensures models remain compliant.

---

## Failure Modes & Mitigations

| Failure Mode | Impact | Probability | Mitigation |
| :--- | :--- | :--- | :--- |
| False Positive Alert | Alert fatigue | Medium | Tune thresholds based on historical data |
| Missed Drift | Silent model degradation | Low | Use multiple drift metrics (JS, KL, Wasserstein) |
| Logging Disabled | No monitoring | Low | Alert if no logs received in 1 hour |

---

## Testing Strategy

### System Tests
*   **Synthetic Drift**: Inject synthetic drift (shift feature distribution) and verify alert fires.

---

## Best Practices Checklist

*   ✅ **Enable Request Logging**: Required for monitoring.
*   ✅ **Set Baseline**: Use representative training data.
*   ✅ **Tune Thresholds**: Avoid alert fatigue.
*   ✅ **Monitor Multiple Metrics**: JS divergence, prediction drift, feature attribution.
*   ✅ **Automate Response**: Trigger retraining pipelines on drift.

---

## Alternatives & Tradeoffs

### Alternative 1: Custom (BigQuery + Notebooks)
*   **Pros**: Full control.
*   **Cons**: Manual implementation of drift detection algorithms.
*   **Tradeoff**: Use Vertex AI for managed solution.

---

## Open Source Alternatives

### Evidently AI
*   **Description**: Open-source ML monitoring.
*   **Pros**: Flexible, supports many drift metrics.
*   **Cons**: You manage infrastructure.

---

## Architecture Comparison Table

| Category | Description |
| :--- | :--- |
| **Architecture Name** | Model Monitoring & Drift Detection |
| **GCP Services Used** | Vertex AI Model Monitoring, BigQuery, Cloud Monitoring |
| **Flow Summary** | Serve → Log → Detect Drift → Alert → Retrain |
| **ML Lifecycle Stage** | Production Monitoring |
| **Advantages** | Automated, managed, multiple drift metrics |
| **Disadvantages** | Cost of logging, tuning thresholds |
| **Scalability** | Millions of predictions/day |
| **Security Controls** | IAM, Sampling |
| **Cost Strategy** | Sampling, alerting |
| **Best Use Cases** | Production models, regulated industries |
| **Multi-region Options** | Monitor endpoints in multiple regions |
| **Open Source Alternatives** | Evidently AI, Alibi Detect, WhyLabs |

---

<div align="center">

### 🌟 Star this repository if you find it helpful!

Made with ❤️ by [Jaydeep Gohel](https://jaydeepgohel.com)

</div>
