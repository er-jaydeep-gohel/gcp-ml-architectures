# Human-in-the-Loop Data Labeling Architecture

This directory contains the Terraform implementation and sample application for the **Human-in-the-Loop Data Labeling Architecture**.

## Architecture Overview

Enterprise **data labeling architecture** using **Vertex AI Data Labeling Service** with human reviewers to create high-quality training datasets through automated pre-labeling, consensus mechanisms, and active learning.

### High-Level Diagram

```
┌────────────────────────────────────────────────────────────────────────────────────────────────────────┐
│                                          DATA PREPARATION                                              │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Unlabeled Data (GCS)                                                                            │  │
│  │  • 100,000 images                                                                                │  │
│  │  • Format: JPEG, PNG                                                                             │  │
│  └──────────────────────────────────────┬───────────────────────────────────────────────────────────┘  │
│                                         │                                                             │
│                                         ▼                                                             │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Pre-labeling (Optional but Recommended)                                                         │  │
│  │                                                                                                  │  │
│  │  Step 1: Manually label 1,000 images (1% of dataset)                                            │  │
│  │  Step 2: Train Vertex AutoML Vision model on 1,000 labeled images                               │  │
│  │  Step 3: Use model to predict labels for remaining 99,000 images                                │  │
│  │  Step 4: Human labelers verify/correct predictions (faster than labeling from scratch)          │  │
│  └──────────────────────────────────────┬───────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────┼─────────────────────────────────────────────────────────────┘
                                          │
┌─────────────────────────────────────────▼─────────────────────────────────────────────────────────────┐
│                                    LABELING WORKFLOW                                                   │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Vertex AI Data Labeling Job                                                                     │  │
│  │                                                                                                  │  │
│  │  Configuration:                                                                                  │  │
│  │  • Task: Image Classification (Cat vs Dog)                                                      │  │
│  │  • Labelers: 3 per image (consensus)                                                            │  │
│  │  • Specialist Pool: No (use managed labelers)                                                   │  │
│  │  • Instructions: "Select 'Cat' if image contains a cat, 'Dog' if dog, 'Other' if neither"      │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
│                                                                                                        │
│  ┌────────────────┐         ┌────────────────┐         ┌────────────────┐                            │
│  │  Labeler 1     │         │  Labeler 2     │         │  Labeler 3     │                            │
│  │  (USA)         │         │  (India)       │         │  (Philippines) │                            │
│  │                │         │                │         │                │                            │
│  │  Image #1:     │         │  Image #1:     │         │  Image #1:     │                            │
│  │  Label: Cat    │         │  Label: Cat    │         │  Label: Dog    │  ← Disagreement!           │
│  └────────┬───────┘         └────────┬───────┘         └────────┬───────┘                            │
│           │                          │                          │                                     │
│           └──────────────────────────┼──────────────────────────┘                                     │
│                                      │                                                                │
│                                      ▼                                                                │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Consensus & Quality Control                                                                     │  │
│  │                                                                                                  │  │
│  │  Image #1: 2 votes for "Cat", 1 vote for "Dog"                                                  │  │
│  │  → Majority vote: "Cat" (confidence: 67%)                                                        │  │
│  │  → Low confidence! Send to 2 more labelers for verification                                      │  │
│  │                                                                                                  │  │
│  │  After 5 labelers: 4 votes "Cat", 1 vote "Dog"                                                  │  │
│  │  → Final label: "Cat" (confidence: 80%) ✓ ACCEPT                                                 │  │
│  └──────────────────────────────────────┬───────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────┼─────────────────────────────────────────────────────────────┘
                                          │
┌─────────────────────────────────────────▼─────────────────────────────────────────────────────────────┐
│                                    OUTPUT & TRAINING                                                   │
│                                                                                                        │
│  ┌──────────────────────────────────────────────────────────────────────────────────────────────────┐  │
│  │  Labeled Dataset (BigQuery)                                                                      │  │
│  │  ┌────────────────────────────────────────────────────────────────────────────────────────────┐  │  │
│  │  │ image_uri                        | label | confidence | labeler_count | agreement          │  │  │
│  │  ├────────────────────────────────────────────────────────────────────────────────────────────┤  │  │
│  │  │ gs://bucket/img1.jpg             | Cat   | 0.80       | 5             | 0.80               │  │  │
│  │  │ gs://bucket/img2.jpg             | Dog   | 1.00       | 3             | 1.00               │  │  │
│  │  │ gs://bucket/img3.jpg             | Cat   | 0.67       | 3             | 0.67 (flagged)     │  │  │
│  │  └────────────────────────────────────────────────────────────────────────────────────────────┘  │  │
│  └──────────────────────────────────────────────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────────────────────────────────────────────┘
```

## When to Use

✅ **Use this architecture when:**
- You need **labeled data** for supervised learning
- You have **unlabeled data** (images, text, video, audio)
- You need **quality control** (medical, legal, safety-critical domains)
- You want to **reduce labeling costs** via pre-labeling
- You need **specialist labelers** (radiologists, lawyers, domain experts)

❌ **Do NOT use this architecture when:**
- You have **sufficient labeled data** already
- You can use **self-supervised learning**
- Your task is **unsupervised** (clustering, anomaly detection)

## Implementation Details

### Terraform Resources

- **Networking**: VPC, Subnet, Private Service Access (PSA)
- **Storage**: GCS buckets for unlabeled data, labeled data, and pre-label models
- **BigQuery**: Dataset and tables for labels, quality metrics, and labeler statistics
- **Monitoring**: Alert policies for quality degradation and dashboard
- **IAM**: Least-privilege service account for data labeling

### Security Features

- **Private Networking**: All Vertex AI and BigQuery traffic uses private IP via PSA
- **Encryption**: All data at rest encrypted with CMEK
- **IAM**: Granular permissions for labeling service account
- **Audit Logs**: Track which labeler labeled which item

## How to Deploy

### Prerequisites

1. GCP Project with billing enabled
2. Required APIs enabled:
   - Vertex AI API
   - Data Labeling API
   - Cloud Storage API
   - BigQuery API
   - Cloud Monitoring API
   - Service Networking API

3. Terraform >= 1.5.0 installed

### Deployment Steps

1. **Initialize Terraform**:
   ```bash
   cd terraform/13-human-in-the-loop-labeling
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

The `app/` directory contains a Python script to verify the setup.

### Setup

1. **Install Dependencies**:
   ```bash
   cd app
   pip install -r requirements.txt
   ```

2. **Run the Test App**:
   ```bash
   python main.py \
     --project-id YOUR_PROJECT_ID \
     --unlabeled-bucket UNLABELED_BUCKET \
     --dataset-id DATASET_ID \
     --labels-table labels \
     --metrics-table quality_metrics \
     --num-items 100 \
     --consensus-count 3 \
     --confidence-threshold 0.8
   ```

### What the Test App Does

1. **Uploads Test Data**: Simulates uploading unlabeled images to GCS
2. **Simulates Labeling**: Generates consensus labels from multiple labelers
3. **Computes Quality**: Calculates inter-annotator agreement and confidence
4. **Records Results**: Stores labels and metrics in BigQuery

## Cost Estimation

### Monthly Costs (10,000 labels)

| Service | Usage | Estimated Cost |
|---------|-------|----------------|
| Vertex AI Data Labeling | 10K labels @ $0.08/label | $800/month |
| Pre-labeling (AutoML) | 1K training images | $20/month |
| BigQuery Storage | 1GB labels | $0.02/month |
| Cloud Storage | 50GB images | $1/month |
| Cloud KMS | 1 key | $1/month |
| **Total** | | **~$825/month** |

### Cost Optimization Tips

- **Pre-labeling**: Reduces human effort by 50-80% (saves $400-$640/month)
- **Active Learning**: Label only uncertain examples (reduces dataset size by 30-50%)
- **Tiered Labelers**: Use cheaper crowdsourced labelers for simple tasks

## Networking Model

### Private Service Access (PSA)

All Vertex AI and BigQuery traffic uses private IP addresses via PSA:
- VPC peering with Google services
- No public IPs for Vertex AI services
- Private connectivity for BigQuery

### Security

- **IAM**: Service account with least-privilege roles
- **CMEK**: Customer-managed encryption keys for all data
- **Audit Logs**: Track all labeling activities
- **Data Residency**: Data stays in your GCP project

## Troubleshooting

### Common Issues

1. **Low Inter-Annotator Agreement**
   - Review labeling instructions for clarity
   - Add examples of correct/incorrect labels
   - Consider specialist labelers for complex tasks

2. **Slow Labeling Throughput**
   - Increase number of labelers
   - Simplify labeling instructions
   - Use pre-labeling to reduce effort

3. **High Costs**
   - Enable pre-labeling (50-80% cost reduction)
   - Use active learning to label fewer examples
   - Consider tiered labeling (crowdsourced vs specialists)

## Architecture Comparison

| Category | Description |
|----------|-------------|
| **Architecture Name** | Human-in-the-Loop Data Labeling |
| **GCP Services Used** | Vertex AI Data Labeling, GCS, AutoML, BigQuery |
| **Flow Summary** | Unlabeled Data → Pre-label → Human Labeling → Consensus → Labeled Dataset |
| **ML Lifecycle Stage** | Data Preparation |
| **Advantages** | Managed service, quality control, pre-labeling, scalable |
| **Disadvantages** | Cost of human labelers, slower than automated labeling |
| **Scalability** | Thousands of labelers, millions of labels |
| **Security Controls** | IAM, NDAs, Data Residency |
| **Cost Strategy** | Pre-labeling, active learning, tiered labelers |
| **Best Use Cases** | Image classification, object detection, NER, sentiment analysis |

## Open Source Alternatives

### Label Studio
- **Description**: Open-source data labeling tool
- **Pros**: Free, supports images, text, audio, video
- **Cons**: You manage infrastructure and labelers

### Prodigy
- **Description**: Commercial labeling tool (by spaCy creators)
- **Pros**: Excellent for NLP tasks, active learning built-in
- **Cons**: License cost, you manage labelers

### CVAT (Computer Vision Annotation Tool)
- **Description**: Open-source tool for video/image annotation
- **Pros**: Free, supports object detection, segmentation
- **Cons**: You manage infrastructure

## Best Practices

✅ **Use Pre-labeling**: Reduces effort by 50-80%
✅ **Implement Consensus**: Require 3+ labelers per item for high-stakes tasks
✅ **Clear Instructions**: Provide examples of correct and incorrect labels
✅ **Monitor Quality**: Track inter-annotator agreement and labeler accuracy
✅ **Use Specialist Labelers**: For domain-specific tasks (medical, legal)
✅ **Active Learning**: Label most informative examples first

## Next Steps

1. Deploy the infrastructure using Terraform
2. Upload unlabeled data to GCS
3. Create a labeling job in Vertex AI Data Labeling
4. Monitor quality metrics in the dashboard
5. Export labeled dataset for model training

---

<div align="center">

### 🌟 Star this repository if you find it helpful!

Made with ❤️ by [Jaydeep Gohel](https://jaydeepgohel.com)

</div>
