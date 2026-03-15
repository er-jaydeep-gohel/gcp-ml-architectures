# Industry Reference Guide for GCP ML Architectures

## Summary

This guide maps the **20 GCP ML Architectures** to specific industry verticals. Use this document to identify which architectural patterns are most relevant to your business domain, compliance requirements, and use cases.

---

## 🏭 Industry Mapping Table

| Industry | Key Use Cases | Recommended Architectures | Compliance Focus |
|----------|---------------|---------------------------|------------------|
| **Financial Services** (Banking, Insurance, Fintech) | • Fraud Detection<br>• Credit Risk Scoring<br>• Algorithmic Trading<br>• Customer Churn<br>• Anti-Money Laundering | **[06]** Batch Inference (Risk Scoring)<br>**[05]** Online Inference (Real-time Fraud)<br>**[11]** Drift Detection (Model decay)<br>**[12]** Explainability (Loan denials)<br>**[15]** Federated Learning (Cross-bank fraud)<br>**[19]** Graph ML (Money laundering rings) | • PCI-DSS<br>• SOX<br>• FCRA<br>• SR 11-7 (Explainability)<br>• GDPR |
| **Healthcare & Life Sciences** (Providers, Pharma, MedTech) | • Medical Imaging (Diagnostics)<br>• Patient Readmission Risk<br>• Drug Discovery<br>• Genomic Analysis<br>• Clinical Trial Optimization | **[04]** Distributed Training (Imaging)<br>**[12]** Responsible AI (Bias detection)<br>**[13]** Human-in-the-Loop (Doctor review)<br>**[15]** Privacy-Preserving ML (Patient data)<br>**[19]** GNNs (Protein folding/Drug interaction) | • HIPAA<br>• GDPR<br>• GxP<br>• HiTRUST<br>• FDA 21 CFR Part 11 |
| **Retail & E-Commerce** | • Personalized Recommendations<br>• Demand Forecasting<br>• Visual Search<br>• Dynamic Pricing<br>• Inventory Optimization | **[02]** Feature Store (Consistent recs)<br>**[07]** Streaming ML (Clickstream)<br>**[14]** A/B Testing (New features)<br>**[16]** AutoML (Forecasting)<br>**[20]** RL (Supply chain optimization) | • GDPR<br>• CCPA<br>• PCI-DSS<br>• CPRA |
| **Manufacturing & Energy** (IoT, Automotive, Utilities) | • Predictive Maintenance<br>• Quality Control (Visual)<br>• Digital Twins<br>• Autonomous Systems<br>• Energy Optimization | **[08]** Edge Inference (Factory floor)<br>**[07]** Streaming ML (Sensor alerts)<br>**[11]** Monitoring (Equipment health)<br>**[20]** Simulation & RL (Robotics)<br>**[04]** Distributed Training (Computer vision) | • ISO 27001<br>• IEC 62443<br>• Safety Standards<br>• NERC CIP |
| **Technology & SaaS** | • GenAI Applications<br>• Content Moderation<br>• User Churn Prediction<br>• Search & NLP<br>• Code Generation | **[01]** Lakehouse (Big data)<br>**[09]** MLOps (High velocity)<br>**[14]** Canary Rollouts<br>**[17]** Cost Optimization (SaaS margins)<br>**[18]** Multi-Region (Global users) | • SOC 2<br>• GDPR<br>• ISO 27001<br>• CCPA |
| **Public Sector & Defense** | • Document Processing<br>• Surveillance/Security<br>• Citizen Services<br>• Threat Detection<br>• Intelligence Analysis | **[04]** Distributed Training (Large models)<br>**[08]** Edge Inference (Secure)<br>**[15]** Federated Learning (Inter-agency)<br>**[18]** DR & High Availability<br>**[19]** Graph ML (Network analysis) | • FedRAMP<br>• DoD IL4/5/6<br>• Data Sovereignty<br>• ITAR |
| **Telecommunications** | • Network Optimization<br>• Customer Churn<br>• Fraud Detection<br>• Predictive Maintenance<br>• 5G Network Slicing | **[07]** Streaming ML (Network events)<br>**[11]** Drift Detection (Traffic patterns)<br>**[18]** Multi-Region (Global coverage)<br>**[20]** RL (Network optimization)<br>**[06]** Batch Inference (Churn scoring) | • GDPR<br>• CPNI<br>• ISO 27001<br>• SOC 2 |
| **Media & Entertainment** | • Content Recommendations<br>• Video Transcoding<br>• Content Moderation<br>• Ad Targeting<br>• Audience Analytics | **[02]** Feature Store (User profiles)<br>**[05]** Online Inference (Real-time recs)<br>**[14]** A/B Testing (Content variants)<br>**[17]** Cost Optimization (High compute)<br>**[04]** Distributed Training (Video models) | • GDPR<br>• CCPA<br>• COPPA<br>• Content regulations |

---

## 🧩 Cross-Industry Capabilities (Horizontal)

These architectures are **foundational** and apply to almost every industry, regardless of the specific use case.

| Capability | Architecture | Why it's critical |
|------------|--------------|-------------------|
| **DevOps & Automation** | **[09]** MLOps: CI/CD & Deployment | Essential for moving from "Lab" to "Production" reliably. Reduces deployment time from weeks to hours. |
| **Cost Management** | **[17]** Cost-Optimized Architecture | Critical for controlling cloud spend (60-80% savings). Especially important for R&D teams and startups. |
| **Reliability** | **[18]** Multi-Region Active/Passive | Mandatory for mission-critical applications requiring 99.95%+ SLA. RTO <5 minutes. |
| **Data Quality** | **[11]** Monitoring & Drift Detection | Ensures models don't degrade silently over time. Detects data/concept drift before business impact. |
| **Trust & Ethics** | **[12]** Explainability & Responsible AI | Required to build trust with users and regulators. Mandatory for GDPR Article 22 compliance. |
| **Data Foundation** | **[01]** Data Ingestion & Lakehouse | Foundation for all ML projects. Centralized data lake with governance and lineage. |
| **Model Governance** | **[10]** Model Registry & Governance | Centralized model management, versioning, and approval workflows. Required for regulated industries. |

---

## 📚 Architecture Quick Lookup

| ID | Name | Primary Tech Stack | Complexity |
|----|------|--------------------|------------|
| **01** | Data Ingestion & Lakehouse | BigQuery, Dataflow, Dataplex | ⭐⭐ |
| **02** | Feature Store & Serving | Vertex AI Feature Store, Bigtable | ⭐⭐⭐ |
| **03** | Batch Training Pipeline | Vertex AI Pipelines, Compute | ⭐⭐ |
| **04** | Distributed Training | Vertex AI Training, Multi-GPU | ⭐⭐⭐ |
| **05** | Online Inference (Low Latency) | Vertex AI Endpoints, GKE | ⭐⭐⭐ |
| **06** | Batch Inference Scoring | Vertex AI Batch Prediction, GCS | ⭐⭐ |
| **07** | Streaming ML | Dataflow, Pub/Sub, Vertex AI | ⭐⭐⭐ |
| **08** | Edge & On-Device | TensorFlow Lite, Edge TPU, IoT Core | ⭐⭐⭐ |
| **09** | MLOps (CI/CD) | Cloud Build, Artifact Registry, Vertex Pipelines | ⭐⭐ |
| **10** | Model Registry & Governance | Vertex AI Model Registry, Dataplex | ⭐ |
| **11** | Monitoring & Drift | Cloud Monitoring, Vertex AI Model Monitoring | ⭐ |
| **12** | Explainability (RAI) | Vertex Explainable AI, Fairness Indicators | ⭐ |
| **13** | Human-in-the-Loop | Vertex AI Data Labeling | ⭐ |
| **14** | A/B Testing | Vertex AI Endpoints (Traffic Split) | ⭐ |
| **15** | Federated Learning | Vertex AI FL, Confidential Computing | ⭐⭐⭐⭐ |
| **16** | AutoML | Vertex AI AutoML, Experiments | ⭐ |
| **17** | Cost Optimization | Spot VMs, Autoscaling, Storage Lifecycle | ⭐⭐ |
| **18** | Multi-Region DR | Cloud Load Balancer, Multi-Region GCS/BQ | ⭐⭐⭐ |
| **19** | Graph ML | BigQuery Graph, PyTorch Geometric | ⭐⭐⭐ |
| **20** | RL & Simulation | Vertex AI Training, Compute Engine | ⭐⭐⭐⭐ |

---

## 🎯 Use Case to Architecture Mapping

### Fraud Detection (Financial Services)
**Primary**: [05] Online Inference (Real-time fraud scoring), [19] Graph ML (Fraud rings)  
**Supporting**: [11] Drift Detection (Fraud patterns change), [12] Explainability (Why flagged?)  
**Foundation**: [02] Feature Store (Transaction features), [09] MLOps (Rapid updates)

### Medical Imaging (Healthcare)
**Primary**: [04] Distributed Training (Large image datasets), [05] Online Inference (Radiologist assist)  
**Supporting**: [13] Human-in-the-Loop (Doctor validation), [12] Responsible AI (Bias detection)  
**Foundation**: [01] Lakehouse (DICOM storage), [10] Model Registry (FDA compliance)

### Personalized Recommendations (Retail)
**Primary**: [05] Online Inference (Real-time recs), [02] Feature Store (User/item features)  
**Supporting**: [14] A/B Testing (Rec algorithm variants), [07] Streaming ML (Clickstream)  
**Foundation**: [01] Lakehouse (User behavior data), [17] Cost Optimization (High QPS)

### Predictive Maintenance (Manufacturing)
**Primary**: [07] Streaming ML (Sensor data), [08] Edge Inference (Factory floor)  
**Supporting**: [11] Monitoring (Equipment health), [06] Batch Inference (Maintenance scheduling)  
**Foundation**: [01] Lakehouse (IoT data), [18] Multi-Region (Global factories)

### Autonomous Vehicles (Automotive)
**Primary**: [08] Edge Inference (On-vehicle), [04] Distributed Training (Perception models)  
**Supporting**: [20] RL & Simulation (Driving policy), [12] Responsible AI (Safety)  
**Foundation**: [01] Lakehouse (Fleet data), [09] MLOps (OTA updates)

### Content Moderation (Social Media)
**Primary**: [05] Online Inference (Real-time moderation), [04] Distributed Training (Vision/NLP)  
**Supporting**: [13] Human-in-the-Loop (Reviewer feedback), [14] A/B Testing (Moderation policies)  
**Foundation**: [17] Cost Optimization (Massive scale), [18] Multi-Region (Global users)

---

## 🔒 Compliance Requirements by Industry

### Financial Services
- **Explainability**: FCRA, SR 11-7 → Use [12] Explainability
- **Data Residency**: GDPR → Use [18] Multi-Region with data sovereignty
- **Audit Trails**: SOX → Use [10] Model Registry with lineage
- **Privacy**: PCI-DSS → Use [15] Federated Learning for cross-bank collaboration

### Healthcare
- **Patient Privacy**: HIPAA → Use [15] Privacy-Preserving ML
- **Data Encryption**: HIPAA → Use CMEK in all architectures
- **Audit Logs**: HIPAA → Use Cloud Audit Logs in [10] Model Registry
- **Human Oversight**: FDA → Use [13] Human-in-the-Loop for diagnostics

### Retail
- **Consumer Privacy**: GDPR, CCPA → Use [12] Explainability for automated decisions
- **Data Deletion**: GDPR Right to Erasure → Use [01] Lakehouse with data lifecycle
- **Payment Security**: PCI-DSS → Use VPC Service Controls in [05] Online Inference

### Public Sector
- **Data Sovereignty**: FedRAMP → Use [18] Multi-Region with US-only regions
- **Encryption**: DoD IL4/5 → Use Confidential Computing in [15] Federated Learning
- **Audit**: FedRAMP → Use [10] Model Registry with comprehensive logging

---

## 🚀 Getting Started by Industry

### Financial Services
1. Start with [12] Explainability & Responsible AI (regulatory requirement)
2. Implement [11] Drift Detection (fraud patterns change rapidly)
3. Deploy [05] Online Inference for real-time fraud scoring
4. Add [19] Graph ML for money laundering detection

### Healthcare
1. Start with [15] Privacy-Preserving ML (HIPAA compliance)
2. Implement [13] Human-in-the-Loop for doctor validation
3. Deploy [04] Distributed Training for medical imaging
4. Add [10] Model Registry for FDA audit trails

### Retail
1. Start with [02] Feature Store (foundation for recommendations)
2. Implement [14] A/B Testing (measure business impact)
3. Deploy [05] Online Inference for real-time recommendations
4. Add [17] Cost Optimization (control cloud spend)

### Manufacturing
1. Start with [08] Edge Inference (factory floor deployment)
2. Implement [07] Streaming ML (sensor data processing)
3. Deploy [11] Monitoring (equipment health tracking)
4. Add [20] RL & Simulation for robotics optimization

### Technology & SaaS
1. Start with [09] MLOps (rapid iteration)
2. Implement [17] Cost Optimization (SaaS margins)
3. Deploy [14] Canary Rollouts (safe deployments)
4. Add [18] Multi-Region (global user base)

---

## 📊 Architecture Adoption by Industry (Typical)

| Industry | Most Common Architectures | Adoption Rate |
|----------|--------------------------|---------------|
| **Financial Services** | [05], [06], [11], [12], [19] | 85% use explainability |
| **Healthcare** | [04], [12], [13], [15] | 90% use privacy-preserving |
| **Retail** | [02], [05], [14], [16] | 95% use feature stores |
| **Manufacturing** | [07], [08], [11], [20] | 80% use edge inference |
| **Technology** | [09], [14], [17], [18] | 100% use MLOps |
| **Public Sector** | [08], [15], [18] | 75% use multi-region |

---

## 🔗 Related Resources

- **[README.md](file:///z:/gcp-ml/README.md)** - Complete architecture catalog
- **[Architecture Files](file:///z:/gcp-ml/ml-architectures/)** - Detailed architecture documentation
- **Google Cloud Architecture Framework** - https://cloud.google.com/architecture/framework
- **Vertex AI Best Practices** - https://cloud.google.com/vertex-ai/docs/best-practices
- **Industry Solutions** - https://cloud.google.com/solutions#industry-solutions

---

## 💡 Tips for Architecture Selection

1. **Start Simple**: Begin with [16] AutoML for rapid prototyping, then move to custom architectures
2. **Foundation First**: Implement [01] Lakehouse and [09] MLOps before advanced patterns
3. **Compliance Early**: Address [12] Explainability and [15] Privacy-Preserving ML from day one in regulated industries
4. **Cost Awareness**: Always consider [17] Cost Optimization, especially for high-volume use cases
5. **Production Readiness**: Don't skip [11] Monitoring and [10] Model Registry - they're critical for production

---

## 📞 Support

For industry-specific guidance or architecture selection assistance, consult with your Google Cloud Solutions Architect or visit the [Google Cloud Architecture Center](https://cloud.google.com/architecture).

---

<div align="center">

### 🌟 Star this repository if you find it helpful!

Made with ❤️ by [Jaydeep Gohel](https://jaydeepgohel.com)

</div>
