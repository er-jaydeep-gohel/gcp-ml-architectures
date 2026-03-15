# 14. A/B Testing & Canary Deployments for ML Models

## Summary

Production **model deployment strategy** using **A/B testing** and **canary rollouts** to safely validate new model versions before full deployment. This architecture uses **traffic splitting**, **statistical significance testing**, and **automated rollback** to minimize risk when deploying model updates, ensuring new models improve business metrics without degrading user experience.

## Intent / Problem

**Problem**: Deploying new ML models to production is risky:
*   **Offline Metrics Mislead**: A model with 95% offline accuracy may perform poorly in production due to distribution shift.
*   **Business Impact Unknown**: Offline metrics (accuracy, F1) don't directly measure business outcomes (revenue, engagement, churn).
*   **Deployment Failures**: New models may have bugs, latency issues, or unexpected behavior.
*   **No Rollback Plan**: If a new model fails, rolling back is manual and slow.
*   **User Impact**: Bad models directly harm user experience (wrong recommendations, incorrect predictions).

**Intent**: Deploy models safely by:
*   **A/B Testing**: Compare new model (B) vs current model (A) on real traffic to measure business impact.
*   **Canary Rollouts**: Gradually increase traffic to new model (1% → 10% → 50% → 100%) to detect issues early.
*   **Statistical Validation**: Use hypothesis testing to determine if new model is significantly better.
*   **Automated Rollback**: Automatically revert to old model if metrics degrade.

---

## When to Use

✅ **Use this architecture when:**
*   You deploy **user-facing models** (recommendations, search ranking, fraud detection).
*   You need to **measure business impact** (revenue, engagement, conversion rate).
*   You want to **minimize deployment risk** (gradual rollout, not big-bang).
*   You have **sufficient traffic** for statistical significance (>10,000 requests/day).
*   You need **automated rollback** if new model fails.

❌ **Do NOT use this architecture when:**
*   You have **low traffic** (<1,000 requests/day) - insufficient for statistical significance.
*   Your model is **not user-facing** (internal analytics, batch scoring).
*   **Offline metrics are sufficient** (no business metrics to measure).

---

## Google Cloud Architecture Framework Mapping

### Operational Excellence ✅
*   **Automated Deployment**: Canary rollouts are automated (no manual traffic shifting).
*   **Monitoring**: Real-time tracking of business and model metrics.
*   **Rollback**: Automated rollback if metrics degrade.

### Security ✅
*   **Access Control**: IAM controls who can deploy models and configure A/B tests.
*   **Audit**: Track which model version served which users.

### Reliability ✅
*   **Gradual Rollout**: Canary deployment limits blast radius (only 1% of users affected initially).
*   **Quality Gates**: Block full rollout if canary metrics fail.

### Cost Optimization ✅
*   **Traffic Splitting**: No need to duplicate infrastructure (both models run on same endpoint).

### Performance Efficiency ✅
*   **Low Latency**: Traffic splitting adds <5ms overhead.

---

## Vertex AI Best Practices Mapping

✅ **Use Traffic Splitting**: Deploy multiple model versions to the same endpoint with traffic percentages.
✅ **Monitor Business Metrics**: Track revenue, engagement, conversion (not just accuracy).
✅ **Statistical Significance**: Use hypothesis testing to validate improvements.
✅ **Automated Rollback**: Configure alerts to trigger rollback if metrics degrade.

---

## GCP Services Used

| Service | Purpose | Configuration |
| :--- | :--- | :--- |
| **Vertex AI Endpoints** | Traffic Splitting | Deploy multiple model versions with traffic percentages. |
| **Cloud Monitoring** | Metrics Tracking | Business metrics (revenue, engagement) + model metrics (latency, errors). |
| **BigQuery** | Experiment Analysis | Store prediction logs for statistical analysis. |
| **Cloud Functions** | Automated Rollback | Trigger rollback if metrics degrade. |
| **Cloud Logging** | Audit Trail | Track which model version served which user. |

---

## Architecture Diagram (ASCII)

```
┌────────────────────────────────────────────────────────────────────────────────────────────────────────┐
│                                    CANARY DEPLOYMENT WORKFLOW                                          │
│                                                                                                        │
│  Phase 1: Deploy Canary (1% traffic)                                                                  │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Vertex AI Endpoint                                                                              │  │
│  │  ┌────────────────────────────────────────────────────────────────────────────────────────────┐  │  │
│  │  │  Traffic Split:                                                                            │  │  │
│  │  │  • Model A (current): 99% traffic                                                          │  │  │
│  │  │  • Model B (canary):   1% traffic                                                          │  │  │
│  │  └────────────────────────────────────────────────────────────────────────────────────────────┘  │  │
│  │                                                                                                  │  │
│  │  100 requests/sec                                                                                │  │
│  │  ├─ 99 requests → Model A (v1.0)                                                                 │  │
│  │  └─  1 request  → Model B (v2.0) ← Canary                                                        │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
│                                         │                                                             │
│                                         ▼                                                             │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Monitoring (Cloud Monitoring)                                                                   │  │
│  │  ┌────────────────────────────────────────────────────────────────────────────────────────────┐  │  │
│  │  │  Metrics (per model version):                                                              │  │  │
│  │  │  ┌─────────────────┬─────────────────┬─────────────────┬─────────────────┐                │  │  │
│  │  │  │ Metric          │ Model A (99%)   │ Model B (1%)    │ Threshold       │                │  │  │
│  │  │  ├─────────────────┼─────────────────┼─────────────────┼─────────────────┤                │  │  │
│  │  │  │ Latency (p99)   │ 45ms            │ 48ms            │ <100ms ✓        │                │  │  │
│  │  │  │ Error Rate      │ 0.1%            │ 0.2%            │ <1% ✓           │                │  │  │
│  │  │  │ CTR (business)  │ 3.2%            │ 3.5%            │ >3.0% ✓         │                │  │  │
│  │  │  │ Revenue/user    │ $1.20           │ $1.25           │ >$1.00 ✓        │                │  │  │
│  │  │  └─────────────────┴─────────────────┴─────────────────┴─────────────────┘                │  │  │
│  │  │  Status: All metrics PASS → Proceed to Phase 2                                            │  │  │
│  │  └────────────────────────────────────────────────────────────────────────────────────────────┘  │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────────────────────────────────────────────┘
                                          │
┌─────────────────────────────────────────▼─────────────────────────────────────────────────────────────┐
│  Phase 2: Increase Canary (10% traffic)                                                               │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Traffic Split:                                                                                  │  │
│  │  • Model A: 90% traffic                                                                          │  │
│  │  • Model B: 10% traffic                                                                          │  │
│  │                                                                                                  │  │
│  │  Wait 1 hour → Monitor metrics → If PASS, proceed to Phase 3                                    │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────────────────────────────────────────────┘
                                          │
┌─────────────────────────────────────────▼─────────────────────────────────────────────────────────────┐
│  Phase 3: Increase Canary (50% traffic) - A/B TEST                                                    │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Traffic Split:                                                                                  │  │
│  │  • Model A: 50% traffic (Control Group)                                                          │  │
│  │  • Model B: 50% traffic (Treatment Group)                                                        │  │
│  │                                                                                                  │  │
│  │  Wait 1 week → Collect data → Statistical Analysis                                              │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
│                                         │                                                             │
│                                         ▼                                                             │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Statistical Analysis (BigQuery)                                                                 │  │
│  │  ┌────────────────────────────────────────────────────────────────────────────────────────────┐  │  │
│  │  │  Hypothesis Test: Is Model B significantly better than Model A?                           │  │  │
│  │  │                                                                                            │  │  │
│  │  │  Metric: Click-Through Rate (CTR)                                                         │  │  │
│  │  │  • Model A (Control):   CTR = 3.2% (n=500,000 users)                                      │  │  │
│  │  │  • Model B (Treatment): CTR = 3.5% (n=500,000 users)                                      │  │  │
│  │  │                                                                                            │  │  │
│  │  │  Two-Sample Z-Test:                                                                        │  │  │
│  │  │  • Null Hypothesis (H0): CTR_A = CTR_B                                                     │  │  │
│  │  │  • Alternative (H1): CTR_B > CTR_A                                                         │  │  │
│  │  │  • p-value: 0.001 (< 0.05) → REJECT H0                                                     │  │  │
│  │  │  • Conclusion: Model B is SIGNIFICANTLY BETTER (95% confidence)                            │  │  │
│  │  │  • Effect Size: +9.4% relative improvement                                                 │  │  │
│  │  └────────────────────────────────────────────────────────────────────────────────────────────┘  │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────────────────────────────────────────────┘
                                          │
┌─────────────────────────────────────────▼─────────────────────────────────────────────────────────────┐
│  Phase 4: Full Rollout (100% traffic)                                                                 │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Traffic Split:                                                                                  │  │
│  │  • Model A:   0% traffic (retired)                                                              │  │
│  │  • Model B: 100% traffic                                                                         │  │
│  │                                                                                                  │  │
│  │  Model A is kept as backup for 7 days (in case rollback is needed)                             │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────────────────────────────────────────────┘
                                          │
┌─────────────────────────────────────────▼─────────────────────────────────────────────────────────────┐
│  AUTOMATED ROLLBACK (if metrics degrade)                                                               │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Cloud Monitoring Alert:                                                                         │  │
│  │  IF (error_rate > 1%) OR (latency_p99 > 100ms) OR (revenue_per_user < $1.00)                    │  │
│  │  THEN trigger Cloud Function → Rollback to Model A                                              │  │
│  │                                                                                                  │  │
│  │  Rollback Action:                                                                                │  │
│  │  • Set Model A traffic to 100%                                                                   │  │
│  │  • Set Model B traffic to 0%                                                                     │  │
│  │  • Send alert to on-call engineer                                                               │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────────────────────────────────────────────┘
```

---

## Detailed Flow Explanation

### Phase 1: Canary Deployment (1% Traffic)
1.  **Deploy Model B**: Upload new model version (v2.0) to Vertex AI Model Registry.
2.  **Configure Traffic Split**: Update Vertex AI Endpoint to route 1% of traffic to Model B, 99% to Model A.
3.  **Monitor**: Track metrics for 1 hour:
    *   **Model Metrics**: Latency (p50, p99), error rate, throughput.
    *   **Business Metrics**: Click-through rate (CTR), revenue per user, conversion rate.
4.  **Quality Gate**: If any metric fails threshold (e.g., error rate > 1%), automatically rollback to 100% Model A.

### Phase 2: Increase Canary (10% Traffic)
1.  **Increase Traffic**: If Phase 1 passes, increase Model B traffic to 10%.
2.  **Monitor**: Wait 1 hour, monitor metrics.
3.  **Quality Gate**: If metrics pass, proceed to Phase 3.

### Phase 3: A/B Test (50% Traffic)
1.  **Equal Split**: Route 50% of traffic to Model A (control), 50% to Model B (treatment).
2.  **Collect Data**: Run for 1 week to collect sufficient data for statistical significance.
3.  **Statistical Analysis**: Use BigQuery to run hypothesis tests:
    *   **Metric**: Click-through rate (CTR).
    *   **Hypothesis**: Is Model B's CTR significantly higher than Model A's?
    *   **Test**: Two-sample Z-test (or t-test).
    *   **Result**: If p-value < 0.05, Model B is significantly better.
4.  **Decision**: If Model B is significantly better, proceed to full rollout. Otherwise, keep Model A.

### Phase 4: Full Rollout (100% Traffic)
1.  **Full Traffic**: Route 100% of traffic to Model B.
2.  **Retire Model A**: Keep Model A deployed for 7 days as a backup (in case rollback is needed).

### Automated Rollback
1.  **Alerts**: Configure Cloud Monitoring alerts for critical metrics:
    *   Error rate > 1%.
    *   Latency p99 > 100ms.
    *   Revenue per user < $1.00.
2.  **Trigger**: If any alert fires, trigger a Cloud Function.
3.  **Rollback**: Cloud Function updates traffic split to 100% Model A, 0% Model B.
4.  **Notification**: Send alert to on-call engineer.

---

## Security Design

### Access Control
*   **IAM**: `roles/aiplatform.admin` to configure traffic splits, `roles/aiplatform.user` to request predictions.

### Audit
*   **Logging**: Log which model version served which user (for debugging and compliance).

---

## Data Governance & Lineage

### Experiment Tracking
*   **Metadata**: Store A/B test configuration (traffic split, duration, metrics) in Model Registry.
*   **Results**: Store statistical test results (p-value, effect size) as metadata.

---

## Monitoring & Observability

### Metrics
*   **Model Metrics**: Latency, error rate, throughput (per model version).
*   **Business Metrics**: CTR, revenue per user, conversion rate (per model version).

### Dashboards
*   **Real-time Dashboard**: Show metrics for Model A vs Model B side-by-side.

---

## Scalability & Cost

### Scalability
*   **Traffic Splitting**: Vertex AI handles traffic splitting at scale (millions of requests/sec).

### Cost
*   **No Duplication**: Both models run on the same endpoint (no need to duplicate infrastructure).

---

## Compliance & Reliability

### Reliability
*   **Gradual Rollout**: Limits blast radius (only 1% of users affected initially).
*   **Automated Rollback**: Minimizes downtime if new model fails.

---

## Failure Modes & Mitigations

| Failure Mode | Impact | Probability | Mitigation |
| :--- | :--- | :--- | :--- |
| New Model Has Bugs | Errors for 1% of users | Medium | Canary deployment (1% traffic), automated rollback |
| Latency Spike | Slow predictions | Low | Monitor latency, rollback if p99 > threshold |
| Business Metric Degradation | Revenue loss | Medium | A/B test with statistical validation |
| Insufficient Traffic | Can't reach statistical significance | High (for low-traffic apps) | Run A/B test longer (e.g., 2 weeks instead of 1) |

---

## Testing Strategy

### Pre-Deployment Tests
*   **Offline Evaluation**: Evaluate Model B on held-out test set.
*   **Load Testing**: Ensure Model B can handle production traffic.

### Canary Tests
*   **Smoke Test**: Deploy to 1% traffic, verify no errors.

### A/B Test
*   **Statistical Test**: Hypothesis testing to validate improvement.

---

## Best Practices Checklist

*   ✅ **Gradual Rollout**: Start with 1% traffic, gradually increase.
*   ✅ **Monitor Business Metrics**: Track revenue, engagement (not just accuracy).
*   ✅ **Statistical Validation**: Use hypothesis testing to validate improvements.
*   ✅ **Automated Rollback**: Configure alerts to trigger rollback if metrics degrade.
*   ✅ **Sufficient Sample Size**: Ensure A/B test has enough data for statistical significance.

---

## Alternatives & Tradeoffs

### Alternative 1: Blue-Green Deployment
*   **Pros**: Instant rollback (switch traffic from Blue to Green).
*   **Cons**: Requires duplicate infrastructure (2x cost). No gradual rollout.
*   **Tradeoff**: Use canary for cost efficiency; use blue-green for instant rollback.

### Alternative 2: Shadow Deployment
*   **Pros**: New model receives traffic but predictions are not served to users (zero risk).
*   **Cons**: Can't measure business impact (users don't see predictions).
*   **Tradeoff**: Use shadow for initial validation, then canary for business validation.

### Alternative 3: Multi-Armed Bandit
*   **Pros**: Automatically adjusts traffic to maximize reward (no manual traffic splits).
*   **Cons**: Complex to implement. Requires clear reward signal.
*   **Tradeoff**: Use A/B test for simplicity; use bandit for dynamic optimization.

---

## Open Source Alternatives

### Seldon Core
*   **Description**: Open-source ML deployment platform with A/B testing.
*   **Pros**: Kubernetes-native, supports canary and A/B tests.
*   **Cons**: You manage infrastructure.

### KFServing (now KServe)
*   **Description**: Kubernetes-based model serving with traffic splitting.
*   **Pros**: Open-source, integrates with Kubeflow.
*   **Cons**: Complex setup, you manage infrastructure.

---

## Architecture Comparison Table

| Category | Description |
| :--- | :--- |
| **Architecture Name** | A/B Testing & Canary Deployments |
| **GCP Services Used** | Vertex AI Endpoints, Cloud Monitoring, BigQuery, Cloud Functions |
| **Flow Summary** | Canary (1%) → Increase (10%) → A/B Test (50%) → Full Rollout (100%) |
| **ML Lifecycle Stage** | Model Deployment & Validation |
| **Advantages** | Safe deployment, business validation, automated rollback |
| **Disadvantages** | Requires sufficient traffic, longer deployment time |
| **Scalability** | Millions of requests/sec |
| **Security Controls** | IAM, Audit Logs |
| **Cost Strategy** | No infrastructure duplication |
| **Best Use Cases** | User-facing models (recommendations, search, fraud detection) |
| **Multi-region Options** | Deploy canary in each region independently |
| **Open Source Alternatives** | Seldon Core, KServe |

---

<div align="center">

### 🌟 Star this repository if you find it helpful!

Made with ❤️ by [Jaydeep Gohel](https://jaydeepgohel.com)

</div>
