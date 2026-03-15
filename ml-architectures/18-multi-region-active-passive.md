# 18. Multi-Region ML Deployment (Active-Passive)

## Summary

**Disaster recovery and global availability architecture** using **multi-region deployment** with **active-passive failover** to ensure ML services remain available during regional outages. This architecture replicates models, data, and infrastructure across GCP regions with automated failover, achieving 99.95% availability and <5 minute RTO (Recovery Time Objective).

---

## Intent / Problem

**Problem**: Single-region ML deployments create availability risks:
*   **Regional Outages**: GCP region failures (rare but happen) take down all ML services.
*   **Data Loss**: Regional disasters can cause data loss if not replicated.
*   **Latency**: Users far from the region experience high latency (200-500ms).
*   **Compliance**: Some regulations require data residency in multiple regions.
*   **No DR Plan**: Teams have no disaster recovery plan (manual failover takes hours/days).

**Intent**: Ensure high availability by:
*   **Multi-Region Deployment**: Deploy models in 2+ regions (primary + secondary).
*   **Active-Passive Failover**: Primary region serves traffic; secondary region is standby (activates during outages).
*   **Automated Failover**: Detect outages and failover automatically (<5 minutes).
*   **Data Replication**: Replicate training data, models, and feature stores across regions.

---

## When to Use

✅ **Use this architecture when:**
*   You need **high availability** (99.95%+ uptime).
*   You have **critical ML services** (revenue-impacting, customer-facing).
*   You need **disaster recovery** (RTO < 1 hour, RPO < 1 hour).
*   You have **global users** (reduce latency for users far from primary region).
*   You need **compliance** (data residency in multiple regions).

❌ **Do NOT use this architecture when:**
*   **Availability is not critical** (internal tools, experiments).
*   You can **tolerate downtime** (hours/days).
*   **Cost is a concern** (multi-region doubles infrastructure costs).

---

## Google Cloud Architecture Framework Mapping

### Operational Excellence ✅
*   **Automation**: Automated failover, health checks.
*   **Monitoring**: Cross-region monitoring and alerting.

### Security ✅
*   **Encryption**: Data encrypted in transit between regions.
*   **IAM**: Consistent IAM policies across regions.

### Reliability ✅
*   **High Availability**: 99.95% uptime (vs 99.9% for single-region).
*   **Disaster Recovery**: RTO < 5 minutes, RPO < 1 hour.

### Cost Optimization ✅
*   **Active-Passive**: Only pay for compute in secondary region during failover (not active-active).

### Performance Efficiency ✅
*   **Low Latency**: Serve users from nearest region.

---

## Vertex AI Best Practices Mapping

✅ **Multi-Region Deployment**: Deploy models in 2+ regions.
✅ **Automated Failover**: Use Cloud Load Balancer for automatic failover.
✅ **Data Replication**: Replicate training data and models across regions.
✅ **Regular DR Drills**: Test failover quarterly.

---

## GCP Services Used

| Service | Purpose | Configuration |
| :--- | :--- | :--- |
| **Vertex AI Endpoints** | Model Serving | Deploy in us-central1 (primary) and us-east1 (secondary). |
| **Cloud Load Balancer** | Traffic Routing & Failover | Route traffic to primary; failover to secondary if unhealthy. |
| **Cloud Storage (Multi-Region)** | Model Storage | Replicate models across regions. |
| **BigQuery (Multi-Region)** | Training Data | Replicate training data across regions. |
| **Cloud Monitoring** | Health Checks | Monitor endpoint health, trigger failover. |

---

## Architecture Diagram (ASCII)

```
┌────────────────────────────────────────────────────────────────────────────────────────────────────────┐
│                                    NORMAL OPERATION (PRIMARY ACTIVE)                                   │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Users (Global)                                                                                  │  │
│  │  • North America: 50% of traffic                                                                 │  │
│  │  • Europe:        30% of traffic                                                                 │  │
│  │  • Asia:          20% of traffic                                                                 │  │
│  └──────────────────────────────────────┬───────────────────────────────────────────────────────────┘  │
│                                         │                                                             │
│                                         ▼                                                             │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Cloud Load Balancer (Global)                                                                    │  │
│  │  • URL: https://ml-api.example.com                                                               │  │
│  │  • Health Check: /health endpoint (every 10 seconds)                                             │  │
│  │  • Routing: 100% traffic → Primary Region (us-central1)                                          │  │
│  └──────────────────────────────────────┬───────────────────────────────────────────────────────────┘  │
│                                         │                                                             │
│           ┌─────────────────────────────┴─────────────────────────────┐                               │
│           │                                                           │                               │
│           ▼                                                           ▼                               │
│  ┌────────────────────────────────────────┐               ┌────────────────────────────────────────┐  │
│  │  PRIMARY REGION (us-central1)          │               │  SECONDARY REGION (us-east1)           │  │
│  │  Status: ACTIVE ✓                      │               │  Status: STANDBY (Passive)             │  │
│  │                                        │               │                                        │  │
│  │  ┌──────────────────────────────────┐  │               │  ┌──────────────────────────────────┐  │  │
│  │  │  Vertex AI Endpoint              │  │               │  │  Vertex AI Endpoint              │  │  │
│  │  │  • Model: fraud-detection-v2     │  │               │  │  • Model: fraud-detection-v2     │  │  │
│  │  │  • Nodes: 4 (autoscaling 1-10)   │  │               │  │  • Nodes: 1 (min for standby)    │  │  │
│  │  │  • Traffic: 100%                 │  │               │  │  • Traffic: 0%                   │  │  │
│  │  │  • Latency: 45ms (p99)           │  │               │  │  • Health: OK ✓                  │  │  │
│  │  └──────────────────────────────────┘  │               │  └──────────────────────────────────┘  │  │
│  │                                        │               │                                        │  │
│  │  ┌──────────────────────────────────┐  │               │  ┌──────────────────────────────────┐  │  │
│  │  │  Cloud Storage (Multi-Region)    │  │               │  │  Cloud Storage (Multi-Region)    │  │  │
│  │  │  • Bucket: gs://ml-models-us     │  │               │  │  • Bucket: gs://ml-models-us     │  │  │
│  │  │  • Replication: Automatic        │◄─┼───────────────┼─►│  • Replication: Automatic        │  │  │
│  │  │  • Model: fraud-detection-v2.pb  │  │               │  │  • Model: fraud-detection-v2.pb  │  │  │
│  │  └──────────────────────────────────┘  │               │  └──────────────────────────────────┘  │  │
│  │                                        │               │                                        │  │
│  │  ┌──────────────────────────────────┐  │               │  ┌──────────────────────────────────┐  │  │
│  │  │  BigQuery (Multi-Region US)      │  │               │  │  BigQuery (Multi-Region US)      │  │  │
│  │  │  • Dataset: ml_training_data     │  │               │  │  • Dataset: ml_training_data     │  │  │
│  │  │  • Replication: Automatic        │◄─┼───────────────┼─►│  • Replication: Automatic        │  │  │
│  │  └──────────────────────────────────┘  │               │  └──────────────────────────────────┘  │  │
│  └────────────────────────────────────────┘               └────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────────────────────────────────────────────┘
                                          │
┌─────────────────────────────────────────▼─────────────────────────────────────────────────────────────┐
│                                    FAILOVER SCENARIO (PRIMARY FAILS)                                   │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Failure Detection:                                                                              │  │
│  │  • Time: 00:00 - Primary region (us-central1) experiences outage                                │  │
│  │  • Time: 00:00:10 - Cloud Load Balancer health check fails (3 consecutive failures)             │  │
│  │  • Time: 00:00:30 - Load Balancer marks primary as UNHEALTHY                                     │  │
│  │  • Time: 00:01:00 - Load Balancer routes 100% traffic to secondary region (us-east1)            │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
│                                         │                                                             │
│                                         ▼                                                             │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Cloud Load Balancer (Global)                                                                    │  │
│  │  • Routing: 0% traffic → Primary (UNHEALTHY ✗)                                                   │  │
│  │  •          100% traffic → Secondary (HEALTHY ✓)                                                 │  │
│  └──────────────────────────────────────┬───────────────────────────────────────────────────────────┘  │
│                                         │                                                             │
│                                         ▼                                                             │
│  ┌────────────────────────────────────────┐               ┌────────────────────────────────────────┐  │
│  │  PRIMARY REGION (us-central1)          │               │  SECONDARY REGION (us-east1)           │  │
│  │  Status: UNHEALTHY ✗                   │               │  Status: ACTIVE ✓                      │  │
│  │  • Endpoint: DOWN                      │               │                                        │  │
│  │  • Traffic: 0%                         │               │  ┌──────────────────────────────────┐  │  │
│  └────────────────────────────────────────┘               │  │  Vertex AI Endpoint              │  │  │
│                                                            │  │  • Model: fraud-detection-v2     │  │  │
│                                                            │  │  • Nodes: 4 (autoscaled up)      │  │  │
│                                                            │  │  • Traffic: 100%                 │  │  │
│                                                            │  │  • Latency: 50ms (p99)           │  │  │
│                                                            │  └──────────────────────────────────┘  │  │
│                                                            └────────────────────────────────────────┘  │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Failover Metrics:                                                                               │  │
│  │  • Detection Time: 30 seconds (health checks)                                                    │  │
│  │  • Failover Time:  1 minute (DNS propagation + autoscaling)                                      │  │
│  │  • Total RTO:      1.5 minutes ✓ (target: <5 minutes)                                            │  │
│  │  • Data Loss:      0 (multi-region replication)                                                  │  │
│  │  • RPO:            0 (continuous replication)                                                     │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────────────────────────────────────────────┘
                                          │
┌─────────────────────────────────────────▼─────────────────────────────────────────────────────────────┐
│                                    RECOVERY (PRIMARY RESTORED)                                         │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Recovery Process:                                                                               │  │
│  │  • Time: 02:00 - Primary region (us-central1) is restored                                       │  │
│  │  • Time: 02:00:30 - Health checks pass (3 consecutive successes)                                 │  │
│  │  • Time: 02:01:00 - Load Balancer marks primary as HEALTHY                                       │  │
│  │  • Time: 02:05:00 - Gradual failback: 10% → 50% → 100% traffic to primary (over 5 minutes)      │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
│                                         │                                                             │
│                                         ▼                                                             │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Cloud Load Balancer (Global)                                                                    │  │
│  │  • Routing: 100% traffic → Primary (HEALTHY ✓)                                                   │  │
│  │  •          0% traffic → Secondary (standby)                                                     │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
│                                                                                                        │
│  ← Back to Normal Operation                                                                           │
└────────────────────────────────────────────────────────────────────────────────────────────────────────┘
```

---

## Detailed Flow Explanation

### Phase 1: Normal Operation (Primary Active)
1.  **Traffic Routing**: Cloud Load Balancer routes 100% of traffic to primary region (us-central1).
2.  **Health Checks**: Load Balancer sends health checks to both regions every 10 seconds.
3.  **Standby**: Secondary region (us-east1) runs with minimal nodes (1 node) to save costs.
4.  **Data Replication**: Models and training data are automatically replicated across regions (Cloud Storage multi-region, BigQuery multi-region).

### Phase 2: Failure Detection & Failover
1.  **Outage**: Primary region experiences an outage (e.g., network failure, data center issue).
2.  **Health Check Failure**: Load Balancer health checks fail (3 consecutive failures = 30 seconds).
3.  **Mark Unhealthy**: Load Balancer marks primary region as UNHEALTHY.
4.  **Failover**: Load Balancer routes 100% of traffic to secondary region (us-east1).
5.  **Autoscaling**: Secondary region autoscales from 1 node to 4 nodes to handle traffic.
6.  **RTO**: Total failover time = 1.5 minutes (detection: 30s, failover: 1m).

### Phase 3: Recovery & Failback
1.  **Primary Restored**: Primary region is restored.
2.  **Health Checks Pass**: Load Balancer health checks pass (3 consecutive successes = 30 seconds).
3.  **Mark Healthy**: Load Balancer marks primary region as HEALTHY.
4.  **Gradual Failback**: Load Balancer gradually shifts traffic back to primary (10% → 50% → 100% over 5 minutes).
5.  **Normal Operation**: Back to normal (100% traffic to primary, secondary on standby).

---

## Security Design

### Encryption
*   **In-Transit**: Data encrypted between regions (TLS).
*   **At-Rest**: Data encrypted in Cloud Storage and BigQuery (CMEK).

### IAM
*   **Consistent Policies**: Same IAM policies across regions.

---

## Data Governance & Lineage

### Data Replication
*   **Automatic**: Cloud Storage and BigQuery automatically replicate data across regions.

---

## Monitoring & Observability

### Health Checks
*   **Frequency**: Every 10 seconds.
*   **Threshold**: 3 consecutive failures = UNHEALTHY.

### Alerts
*   **Failover Alert**: Notify on-call when failover occurs.

---

## Scalability & Cost

### Cost
*   **Active-Passive**: Only pay for compute in secondary region during failover (not active-active).
*   **Standby Cost**: 1 node in secondary region (minimal cost).

---

## Compliance & Reliability

### Availability
*   **Single-Region**: 99.9% uptime.
*   **Multi-Region**: 99.95% uptime.

### DR Metrics
*   **RTO**: <5 minutes (actual: 1.5 minutes).
*   **RPO**: <1 hour (actual: 0 - continuous replication).

---

## Failure Modes & Mitigations

| Failure Mode | Impact | Probability | Mitigation |
| :--- | :--- | :--- | :--- |
| Primary Region Outage | Failover to secondary | Low | Automated failover, health checks |
| Both Regions Fail | Complete outage | Very Low | Use 3+ regions (active-active-passive) |
| Data Replication Lag | Stale data in secondary | Low | Monitor replication lag, alert if >1 hour |
| DNS Propagation Delay | Slow failover | Low | Use Cloud Load Balancer (no DNS changes needed) |

---

## Testing Strategy

### DR Drills
*   **Quarterly**: Manually fail over to secondary region to test failover process.
*   **Automated**: Use Chaos Engineering to randomly fail over (e.g., monthly).

---

## Best Practices Checklist

*   ✅ **Multi-Region Deployment**: Deploy in 2+ regions.
*   ✅ **Automated Failover**: Use Cloud Load Balancer for automatic failover.
*   ✅ **Data Replication**: Replicate models and data across regions.
*   ✅ **Regular DR Drills**: Test failover quarterly.
*   ✅ **Monitor Health**: Use health checks every 10 seconds.

---

## Alternatives & Tradeoffs

### Alternative 1: Active-Active (Multi-Region)
*   **Pros**: Lower latency for global users (serve from nearest region). No failover needed.
*   **Cons**: 2x cost (both regions active). Complex data consistency.
*   **Tradeoff**: Use active-passive for cost; use active-active for low latency.

### Alternative 2: Single-Region with Backups
*   **Pros**: Cheaper (no secondary region).
*   **Cons**: Slow recovery (hours/days). Manual failover.
*   **Tradeoff**: Use multi-region for critical services; use single-region for non-critical.

---

## Open Source Alternatives

### Kubernetes Multi-Cluster
*   **Description**: Deploy models on Kubernetes clusters in multiple regions.
*   **Pros**: Open-source, flexible.
*   **Cons**: Complex setup, you manage failover.

---

## Architecture Comparison Table

| Category | Description |
| :--- | :--- |
| **Architecture Name** | Multi-Region ML Deployment (Active-Passive) |
| **GCP Services Used** | Vertex AI Endpoints, Cloud Load Balancer, GCS Multi-Region, BigQuery Multi-Region |
| **Flow Summary** | Primary Active → Failure Detection → Failover to Secondary → Recovery → Failback |
| **ML Lifecycle Stage** | Model Serving (High Availability) |
| **Advantages** | 99.95% uptime, automated failover, RTO <5 min |
| **Disadvantages** | 2x infrastructure cost, complexity |
| **Scalability** | Same as single-region |
| **Security Controls** | Encryption, IAM |
| **Cost Strategy** | Active-passive (not active-active) to save costs |
| **Best Use Cases** | Critical ML services, global users, DR requirements |
| **Multi-region Options** | 2+ regions (primary + secondary) |
| **Open Source Alternatives** | Kubernetes Multi-Cluster |

---

<div align="center">

### 🌟 Star this repository if you find it helpful!

Made with ❤️ by [Jaydeep Gohel](https://jaydeepgohel.com)

</div>
