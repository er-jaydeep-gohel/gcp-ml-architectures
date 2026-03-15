# Multi-Region ML Deployment (Active-Passive) Architecture

This directory contains the Terraform implementation and sample application for the **Multi-Region Active-Passive ML Deployment Architecture**.

## Architecture Overview

**Disaster recovery and global availability architecture** using **multi-region deployment** with **active-passive failover** to ensure ML services remain available during regional outages, achieving 99.95% availability and <5 minute RTO.

### High-Level Diagram

```
┌────────────────────────────────────────────────────────────────────────────────────────────────────────┐
│                                    NORMAL OPERATION (PRIMARY ACTIVE)                                   │
│                                                                                                        │
│  Users (Global) → Cloud Load Balancer (Global)                                                        │
│  • URL: https://ml-api.example.com                                                                    │
│  • Health Check: /health endpoint (every 10 seconds)                                                  │
│  • Routing: 100% traffic → Primary Region (us-central1)                                               │
│                                                                                                        │
│  ┌────────────────────────────────────────┐               ┌────────────────────────────────────────┐  │
│  │  PRIMARY REGION (us-central1)          │               │  SECONDARY REGION (us-east1)           │  │
│  │  Status: ACTIVE ✓                      │               │  Status: STANDBY (Passive)             │  │
│  │                                        │               │                                        │  │
│  │  • Vertex AI Endpoint                 │               │  • Vertex AI Endpoint                  │  │
│  │  • Nodes: 4 (autoscaling 1-10)        │               │  • Nodes: 1 (min for standby)          │  │
│  │  • Traffic: 100%                      │               │  • Traffic: 0%                         │  │
│  │  • Latency: 45ms (p99)                │               │  • Health: OK ✓                        │  │
│  │                                        │               │                                        │  │
│  │  Cloud Storage (Multi-Region US)      │◄──────────────►│  Cloud Storage (Multi-Region US)       │  │
│  │  BigQuery (Multi-Region US)           │◄──────────────►│  BigQuery (Multi-Region US)            │  │
│  └────────────────────────────────────────┘               └────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────────────────────────────────────────────┘
                                          │
┌─────────────────────────────────────────▼─────────────────────────────────────────────────────────────┐
│                                    FAILOVER SCENARIO (PRIMARY FAILS)                                   │
│                                                                                                        │
│  Failure Detection:                                                                                   │
│  • Time: 00:00 - Primary region (us-central1) experiences outage                                     │
│  • Time: 00:00:10 - Cloud Load Balancer health check fails (3 consecutive failures)                  │
│  • Time: 00:00:30 - Load Balancer marks primary as UNHEALTHY                                         │
│  • Time: 00:01:00 - Load Balancer routes 100% traffic to secondary region (us-east1)                 │
│                                                                                                        │
│  Cloud Load Balancer (Global)                                                                         │
│  • Routing: 0% traffic → Primary (UNHEALTHY ✗)                                                        │
│  •          100% traffic → Secondary (HEALTHY ✓)                                                      │
│                                                                                                        │
│  SECONDARY REGION (us-east1) - Status: ACTIVE ✓                                                       │
│  • Nodes: 4 (autoscaled up)                                                                           │
│  • Traffic: 100%                                                                                      │
│  • Latency: 50ms (p99)                                                                                │
│                                                                                                        │
│  Failover Metrics:                                                                                    │
│  • Detection Time: 30 seconds (health checks)                                                         │
│  • Failover Time: 1 minute (DNS propagation + autoscaling)                                           │
│  • Total RTO: 1.5 minutes ✓ (target: <5 minutes)                                                     │
│  • Data Loss: 0 (multi-region replication)                                                            │
│  • RPO: 0 (continuous replication)                                                                    │
└────────────────────────────────────────────────────────────────────────────────────────────────────────┘
```

## When to Use

✅ **Use this architecture when:**
- You need **high availability** (99.95%+ uptime)
- You have **critical ML services** (revenue-impacting, customer-facing)
- You need **disaster recovery** (RTO <1 hour, RPO <1 hour)
- You have **global users** (reduce latency)
- You need **compliance** (data residency in multiple regions)

❌ **Do NOT use this architecture when:**
- **Availability is not critical** (internal tools, experiments)
- You can **tolerate downtime** (hours/days)
- **Cost is a concern** (multi-region doubles infrastructure costs)

## Implementation Details

### Terraform Resources

**Primary Region (us-central1)**:
- VPC Network with Private Service Access (PSA)
- Vertex AI Endpoint (active)
- Regional KMS keys

**Secondary Region (us-east1)**:
- VPC Network with Private Service Access (PSA)
- Vertex AI Endpoint (standby)
- Regional KMS keys

**Multi-Region Resources**:
- Cloud Storage (US multi-region) for model replication
- BigQuery (US multi-region) for data replication
- Global Load Balancer with health checks
- Cloud Monitoring for failover alerts

### High Availability Features

- **Automated Failover**: Health checks every 10 seconds, automatic traffic routing
- **Data Replication**: Continuous replication across regions (RPO = 0)
- **Fast Recovery**: RTO <5 minutes (actual: 1.5 minutes)
- **Standby Mode**: Secondary region runs with minimal nodes to save costs
- **Gradual Failback**: 5-minute gradual shift when primary recovers

## How to Deploy

### Prerequisites

1. GCP Project with billing enabled
2. Required APIs enabled:
   - Vertex AI API
   - Cloud Storage API
   - BigQuery API
   - Cloud Monitoring API
   - Service Networking API
   - Compute Engine API

3. Terraform >= 1.5.0 installed

### Deployment Steps

1. **Initialize Terraform**:
   ```bash
   cd terraform/18-multi-region-active-passive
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

## Testing with Sample App

The `app/` directory contains a Python script to test multi-region failover.

### Setup

1. **Install Dependencies**:
   ```bash
   cd app
   pip install -r requirements.txt
   ```

2. **Run the Test App**:
   ```bash
   # Normal operation
   python main.py \
     --project-id YOUR_PROJECT_ID \
     --dataset-id DATASET_ID \
     --num-predictions 100

   # Simulate failover
   python main.py \
     --project-id YOUR_PROJECT_ID \
     --dataset-id DATASET_ID \
     --num-predictions 100 \
     --simulate-failover
   ```

### What the Test App Does

1. **Normal Operation**: Simulates predictions to primary region
2. **Failover**: Simulates regional outage and traffic shift to secondary
3. **Failback**: Simulates gradual return to primary region
4. **Metrics**: Records prediction latency and failover events in BigQuery

## Workflow

1. **Normal Operation**: 100% traffic to primary region (us-central1)
2. **Health Checks**: Load balancer checks both regions every 10 seconds
3. **Failure Detection**: 3 consecutive failures (30s) marks region unhealthy
4. **Automated Failover**: Traffic shifts to secondary region (us-east1) in 1 minute
5. **Autoscaling**: Secondary region scales from 1 to 4+ nodes
6. **Recovery**: Primary region restored, gradual failback over 5 minutes

## Cost Estimation

### Monthly Costs (Multi-Region Deployment)

| Component | Primary Region | Secondary Region | Total |
|-----------|---------------|------------------|-------|
| Vertex AI Endpoint | $500 (4 nodes) | $125 (1 node standby) | $625 |
| Cloud Storage (Multi-Region) | $20 | - | $20 |
| BigQuery (Multi-Region) | $10 | - | $10 |
| Load Balancer | - | - | $20 |
| **Total** | | | **$675/month** |

**Cost Optimization**:
- Active-Passive saves 50% vs Active-Active (secondary runs minimal nodes)
- Multi-region storage/BigQuery shared across regions

## Networking Model

### Private Service Access (PSA)

Both regions use PSA for private connectivity:
- VPC peering with Google services
- No public IPs for Vertex AI endpoints
- Private connectivity for BigQuery

### Global Load Balancer

- **Health Checks**: HTTPS health checks every 10 seconds
- **Failover**: Automatic traffic routing based on health
- **No DNS Changes**: Load balancer handles routing (fast failover)

### Security

- **IAM**: Service accounts with least-privilege roles in both regions
- **CMEK**: Regional KMS keys for data encryption
- **Encryption in Transit**: TLS between regions
- **Audit Logs**: Track all failover events

## GCP Services Used

| Service | Purpose |
|---------|---------|
| **Vertex AI Endpoints** | Model serving in both regions |
| **Cloud Load Balancer** | Global traffic routing and automated failover |
| **Cloud Storage (Multi-Region)** | Model replication across regions |
| **BigQuery (Multi-Region)** | Training data replication |
| **Cloud KMS** | Regional encryption keys |
| **Cloud Monitoring** | Health checks and failover alerts |

## Troubleshooting

### Common Issues

1. **Slow Failover**
   - Verify health check interval (10s recommended)
   - Check unhealthy threshold (3 failures = 30s)
   - Ensure autoscaling is configured

2. **Data Replication Lag**
   - Monitor replication lag in BigQuery
   - Alert if lag >1 hour
   - Use multi-region storage classes

3. **Both Regions Fail**
   - Implement 3+ region deployment
   - Use active-active-passive pattern

## Architecture Comparison

| Category | Description |
|----------|-------------|
| **Architecture Name** | Multi-Region ML Deployment (Active-Passive) |
| **GCP Services Used** | Vertex AI Endpoints, Cloud Load Balancer, GCS Multi-Region, BigQuery Multi-Region |
| **Flow Summary** | Primary Active → Failure Detection → Failover to Secondary → Recovery → Failback |
| **ML Lifecycle Stage** | Model Serving (High Availability) |
| **Advantages** | 99.95% uptime, automated failover, RTO <5 min |
| **Disadvantages** | 2x infrastructure cost, complexity |
| **Scalability** | Same as single-region |
| **Security Controls** | Encryption, IAM, Private Networking |
| **Cost Strategy** | Active-passive (not active-active) to save costs |
| **Best Use Cases** | Critical ML services, global users, DR requirements |

## Open Source Alternatives

### Kubernetes Multi-Cluster
- **Description**: Deploy models on Kubernetes clusters in multiple regions
- **Pros**: Open-source, flexible
- **Cons**: Complex setup, you manage failover

## Best Practices

✅ **Multi-Region Deployment**: Deploy in 2+ regions
✅ **Automated Failover**: Use Cloud Load Balancer for automatic failover
✅ **Data Replication**: Replicate models and data across regions
✅ **Regular DR Drills**: Test failover quarterly
✅ **Monitor Health**: Use health checks every 10 seconds
✅ **Gradual Failback**: Shift traffic gradually (10% → 50% → 100%)
✅ **Cost Optimization**: Use active-passive (not active-active)

## Next Steps

1. Deploy the infrastructure using Terraform
2. Upload models to multi-region Cloud Storage
3. Deploy models to both Vertex AI endpoints
4. Configure health checks and test failover
5. Run DR drill quarterly
6. Monitor dashboard for failover events

---

<div align="center">

### 🌟 Star this repository if you find it helpful!

Made with ❤️ by [Jaydeep Gohel](https://jaydeepgohel.com)

</div>
