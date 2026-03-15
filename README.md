# GCP ML Architecture Library

A comprehensive collection of 20 production-ready Machine Learning architectures for Google Cloud Platform (GCP). Each architecture is designed to follow Google Cloud's Architecture Framework and Vertex AI best practices, ensuring scalability, security, and operational excellence.

## 📋 Overview

This library provides end-to-end reference architectures covering the complete ML lifecycle—from data ingestion and feature engineering to model training, deployment, monitoring, and governance. Each architecture includes:

- **Detailed Documentation**: Comprehensive technical specifications with implementation guidance
- **Architecture Diagrams**: Visual representations (PNG and ASCII) for easy understanding
- **Terraform Code**: Production-ready Infrastructure as Code for rapid deployment
- **Industry Mapping**: Use case recommendations across 8 major industry verticals
- **Compliance Guidance**: Security and regulatory considerations for regulated industries

## 🎯 Who is this for?

*   **ML Engineers**: To implement robust training and serving pipelines with production-grade infrastructure
*   **Cloud Architects**: To design secure, compliant, and scalable ML infrastructure following best practices
*   **Data Scientists**: To understand the engineering context of their models and production requirements
*   **DevOps/MLOps Engineers**: To set up CI/CD pipelines, monitoring, and governance frameworks
*   **Technical Leaders**: To make informed decisions about ML platform architecture and technology choices
*   **Compliance Officers**: To understand security controls and regulatory compliance in ML systems

## 📚 Table of Contents

| ID | Architecture Name | Description | Industry Use Cases | Terraform |
| :--- | :--- | :--- | :--- | :--- |
| 01 | [Data Lakehouse Ingestion](ml-architectures/01-data-ingestion-lakehouse.md) | Ingest and manage data using GCS, Dataflow, BigQuery, and Dataplex with automated data pipelines and governance | All industries - Foundation for data-driven ML | [terraform/01-data-ingestion-lakehouse/](terraform/01-data-ingestion-lakehouse/) |
| 02 | [Feature Store & Serving](ml-architectures/02-feature-store-and-serving.md) | Centralized feature management with Vertex AI Feature Store for consistent feature serving across training and inference | Retail, Fintech, Healthcare - Recommendations & Risk Scoring | [terraform/02-feature-store-and-serving/](terraform/02-feature-store-and-serving/) |
| 03 | [Batch Training Pipeline](ml-architectures/03-batch-training-pipeline.md) | Scalable model training using Vertex AI Pipelines with automated orchestration and reproducibility | All industries - Periodic model retraining | [terraform/03-batch-training-pipeline/](terraform/03-batch-training-pipeline/) |
| 04 | [Distributed Training](ml-architectures/04-distributed-and-hyperparam-training.md) | Multi-node training and hyperparameter tuning with GPU acceleration and distributed computing | Healthcare, Media - Large-scale training (Imaging, Video) | [terraform/04-distributed-and-hyperparam-training/](terraform/04-distributed-and-hyperparam-training/) |
| 05 | [Online Inference](ml-architectures/05-online-inference-low-latency.md) | Low-latency serving with Vertex AI Prediction and GKE for real-time ML predictions | Fintech, Retail, Gaming - Fraud detection, Recommendations | [terraform/05-online-inference-low-latency/](terraform/05-online-inference-low-latency/) |
| 06 | [Batch Inference](ml-architectures/06-batch-inference-scoring.md) | High-throughput offline scoring with Vertex AI Batch Prediction for large-scale data processing | Fintech, Insurance - Risk scoring, Claims processing | [terraform/06-batch-inference-scoring/](terraform/06-batch-inference-scoring/) |
| 07 | [Streaming ML](ml-architectures/07-streaming-ml-real-time-predictions.md) | Real-time processing with Pub/Sub and Dataflow for low-latency ML predictions on streaming data | Telco, Manufacturing - Sensor monitoring, Network optimization | [terraform/07-streaming-ml-real-time-predictions/](terraform/07-streaming-ml-real-time-predictions/) |
| 08 | [Edge Inference](ml-architectures/08-edge-and-on-device-inference.md) | Deploying models to edge devices with Vertex AI Edge for offline and low-latency inference | Manufacturing, Automotive, IoT - Predictive maintenance, Autonomous systems | [terraform/08-edge-and-on-device-inference/](terraform/08-edge-and-on-device-inference/) |
| 09 | [MLOps CI/CD](ml-architectures/09-mlops-ci-cd-deployment.md) | Automated deployment pipelines with Cloud Build and Vertex Pipelines for continuous ML model delivery | All industries - Production ML workflows | [terraform/09-mlops-ci-cd-deployment/](terraform/09-mlops-ci-cd-deployment/) |
| 10 | [Model Registry & Governance](ml-architectures/10-model-registry-governance.md) | Managing model versions, lineage, and approval workflows for regulatory compliance | Healthcare, Fintech, Public Sector - Regulated ML | [terraform/10-model-registry-governance/](terraform/10-model-registry-governance/) |
| 11 | [Monitoring & Drift Detection](ml-architectures/11-monitoring-drift-detection.md) | Detecting training-serving skew, data drift, and model performance degradation in production | All industries - Production ML reliability | [terraform/11-monitoring-drift-detection/](terraform/11-monitoring-drift-detection/) |
| 12 | [Explainability & Responsible AI](ml-architectures/12-model-explainability-responsible-ai.md) | Model interpretation, fairness checks, and bias detection for ethical and compliant ML | Fintech, Healthcare, Public Sector - Regulatory compliance | [terraform/12-model-explainability-responsible-ai/](terraform/12-model-explainability-responsible-ai/) |
| 13 | [Human-in-the-loop Labeling](ml-architectures/13-human-in-the-loop-labeling.md) | Data labeling workflows with Vertex AI for active learning and expert validation | Healthcare, Media - Medical imaging, Content moderation | [terraform/13-human-in-the-loop-labeling/](terraform/13-human-in-the-loop-labeling/) |
| 14 | [A/B Testing & Canary](ml-architectures/14-ab-testing-canary-rollouts.md) | Safe deployment strategies for model updates with traffic splitting and gradual rollouts | Retail, Technology - Feature testing, Safe rollouts | [terraform/14-ab-testing-canary-rollouts/](terraform/14-ab-testing-canary-rollouts/) |
| 15 | [Federated Learning](ml-architectures/15-federated-and-privacy-preserving-ml.md) | Privacy-preserving ML with Confidential Space for collaborative model training without sharing raw data | Healthcare, Fintech, Public Sector - Privacy-critical ML | [terraform/15-federated-privacy-preserving-ml/](terraform/15-federated-privacy-preserving-ml/) |
| 16 | [AutoML & Experimentation](ml-architectures/16-automl-and-experimentation.md) | Rapid prototyping and experiment tracking with Vertex AI AutoML and MLflow for fast iteration | All industries - Rapid ML development | [terraform/16-automl-experimentation/](terraform/16-automl-experimentation/) |
| 17 | [Cost Optimized ML](ml-architectures/17-cost-optimized-ml-architecture.md) | Strategies for reducing TCO on GCP with spot VMs, autoscaling, and resource optimization | All industries - Cost-conscious ML deployments | [terraform/17-cost-optimized-ml/](terraform/17-cost-optimized-ml/) |
| 18 | [Multi-region Deployment](ml-architectures/18-multi-region-active-passive.md) | High availability and disaster recovery patterns with multi-region deployment for 99.95%+ SLA | All industries - Mission-critical ML systems | [terraform/18-multi-region-active-passive/](terraform/18-multi-region-active-passive/) |
| 19 | [Graph ML](ml-architectures/19-graph-ml-gnns.md) | Processing graph data with BigQuery and custom models using Graph Neural Networks | Fintech, Healthcare, Public Sector - Fraud detection, Drug discovery | [terraform/19-graph-ml-gnns/](terraform/19-graph-ml-gnns/) |
| 20 | [RL & Simulation](ml-architectures/20-reinforcement-learning-and-simulation.md) | Reinforcement learning pipelines with simulation environments for complex decision-making | Manufacturing, Robotics, Gaming - Optimization, Control systems | [terraform/20-reinforcement-learning-and-simulation/](terraform/20-reinforcement-learning-and-simulation/) |

## 📊 Diagram Index

All architecture diagrams are available in the `diagrams/` directory as high-resolution PNG images for presentations and documentation.

| ID | Diagram | Description |
|:---|:---|:---|
| 01 | [01-data-ingestion-lakehouse.png](diagrams/01-data-ingestion-lakehouse.png) | End-to-end data ingestion pipeline with streaming and batch processing |
| 02 | [02-feature-store-and-serving.png](diagrams/02-feature-store-and-serving.png) | Feature store architecture with online and offline serving |
| 03 | [03-batch-training-pipeline.png](diagrams/03-batch-training-pipeline.png) | Automated batch training pipeline with orchestration |
| 04 | [04-distributed-and-hyperparam-training.png](diagrams/04-distributed-and-hyperparam-training.png) | Distributed training with hyperparameter tuning |
| 05 | [05-online-inference-low-latency.png](diagrams/05-online-inference-low-latency.png) | Low-latency online inference with autoscaling |
| 06 | [06-batch-inference-scoring.png](diagrams/06-batch-inference-scoring.png) | Batch inference pipeline for high-throughput scoring |
| 07 | [07-streaming-ml-real-time-predictions.png](diagrams/07-streaming-ml-real-time-predictions.png) | Real-time streaming ML with event-driven architecture |
| 08 | [08-edge-and-on-device-inference.png](diagrams/08_edge_and_on_device_inference.png) | Edge deployment with IoT integration and device management |
| 09 | [09-mlops-ci-cd-deployment.png](diagrams/09_mlops_ci_cd_deployment.png) | CI/CD pipeline for automated ML model deployment |
| 10 | [10-model-registry-governance.png](diagrams/10-model-registry-governance.png) | Model registry with governance and approval workflows |
| 11 | [11-monitoring-drift-detection.png](diagrams/11-monitoring-drift-detection.png) | Monitoring and drift detection architecture |
| 12 | [12-model-explainability-responsible-ai.png](diagrams/12-model-explainability-responsible-ai.png) | Explainability and responsible AI implementation |
| 13 | [13-human-in-the-loop-labeling.png](diagrams/13-human-in-the-loop-labeling.png) | Human-in-the-loop labeling workflow |
| 14 | [14-ab-testing-canary-rollouts.png](diagrams/14-ab-testing-canary-rollouts.png) | A/B testing and canary deployment strategy |
| 15 | [15-federated-and-privacy-preserving-ml.png](diagrams/15-federated-and-privacy-preserving-ml.png) | Federated learning with privacy-preserving techniques |
| 16 | [16-automl-and-experimentation.png](diagrams/16-automl-and-experimentation.png) | AutoML and experimentation platform |
| 17 | [17-cost-optimized-ml-architecture.png](diagrams/17-cost-optimized-ml-architecture.png) | Cost optimization strategies for ML workloads |
| 18 | [18-multi-region-active-passive.png](diagrams/18-multi-region-active-passive.png) | Multi-region deployment with disaster recovery |
| 19 | [19-graph-ml-gnns.png](diagrams/19-graph-ml-gnns.png) | Graph ML architecture with GNNs |
| 20 | [20-reinforcement-learning-and-simulation.png](diagrams/20-reinforcement-learning-and-simulation.png) | Reinforcement learning with simulation environment |

## 🔄 GCP ML Lifecycle Mapping

This library covers the complete ML lifecycle, mapping each architecture to specific stages:

| Stage | Description | Key Services | Related Architectures |
| :--- | :--- | :--- | :--- |
| **Data** | Ingestion, storage, and processing | GCS, BigQuery, Dataflow, Dataplex | [01] Data Ingestion, [07] Streaming ML |
| **Prep** | Feature engineering and management | Vertex AI Feature Store, Dataform | [02] Feature Store, [16] AutoML |
| **Training** | Model training and tuning | Vertex AI Training, Vizier | [03] Batch Training, [04] Distributed Training |
| **Deployment** | Serving and inference | Vertex AI Prediction, Cloud Run, GKE | [05] Online Inference, [06] Batch Inference, [08] Edge |
| **Monitoring** | Observability and drift detection | Vertex AI Model Monitoring, Cloud Monitoring | [11] Monitoring & Drift |
| **Governance** | Security, lineage, and registry | Vertex AI Model Registry, IAM, VPC-SC | [10] Model Registry, [12] Explainability, [15] Federated Learning |

## 🚀 Usage & Customization

### Quick Start

1. **Choose Your Architecture**: Browse the table above or use [industries.md](industries.md) to find architectures relevant to your industry
2. **Review Documentation**: Read the detailed architecture documentation in `ml-architectures/` directory
3. **Deploy with Terraform**: Each architecture includes production-ready Terraform code in the `terraform/` directory
4. **Customize**: Adapt the architecture to your specific requirements

### Industry-Specific Guidance

For industry-specific architecture recommendations, compliance requirements, and use case mappings, refer to the comprehensive [Industry Reference Guide](industries.md). This guide covers:

- **8 Major Industries**: Financial Services, Healthcare, Retail, Manufacturing, Technology, Public Sector, Telecommunications, and Media
- **Compliance Mapping**: GDPR, HIPAA, PCI-DSS, FedRAMP, SOX, and more
- **Use Case Recommendations**: Specific architecture combinations for common business problems
- **Getting Started Guides**: Step-by-step implementation paths for each industry

### Reusing Diagrams

The diagrams are provided as high-resolution PNG images. You can:
- Embed them in your own internal documentation or presentation decks
- Use them for architecture reviews and stakeholder presentations
- Reference them in technical design documents

### Integration

Link to the markdown files directly from your internal wikis or developer portals to provide standard reference architectures for your teams. Each architecture file follows a consistent 23-point structure for easy navigation and comparison.

### Terraform Deployment

Each architecture includes a complete Terraform implementation in the `terraform/` directory:

- **Modular Structure**: Organized by service (network, storage, compute, etc.)
- **Production-Ready**: Includes security, monitoring, and best practices
- **Customizable**: Variables allow easy adaptation to your environment
- **Sample Applications**: Each module includes sample Python applications demonstrating usage

To deploy an architecture:

```bash
cd terraform/[architecture-name]
terraform init
terraform plan -var="project_id=your-project"
terraform apply
```

### Customization

These architectures represent best practices but can be adapted to your specific needs. Common customizations include:

- **Compute Layer**: Swap Cloud Run for GKE for specific compute needs or use custom machine types
- **Data Processing**: Adjust the data processing layer (e.g., using Dataproc instead of Dataflow)
- **Security Controls**: Modify security controls based on specific organizational policies (VPC-SC, CMEK, IAM constraints)
- **Storage**: Choose between regional, multi-regional, or nearline storage based on access patterns
- **Monitoring**: Integrate with your existing monitoring and alerting systems
- **CI/CD**: Adapt the MLOps pipeline to integrate with your existing toolchain

## 🤝 Contribution Guide

We welcome contributions to improve and expand this library. To contribute:

1.  **Fork the repository** and create a new branch for your proposed architecture or improvement
2.  **Follow the standard format**: Every architecture must follow the same 23-point structure including:
    - Title and Intent
    - Architecture Framework Mapping
    - Technical Components
    - Security and Compliance considerations
    - Implementation guidance
3.  **Include Terraform code**: Provide production-ready Infrastructure as Code following the existing modular structure
4.  **Add diagrams**: Include both ASCII and PNG diagrams for visual representation
5.  **Test your changes**: Ensure Terraform code is valid and follows best practices
6.  **Submit a Pull Request** with a clear description of your changes

## 📐 Output Rules

This library adheres to strict formatting and quality rules to ensure consistency and usability:

- **Standardized Structure**: Every architecture file follows the same 23-point structure for easy comparison and navigation
- **Visuals**: Every architecture includes a corresponding ASCII and PNG diagram for different use cases
- **Naming**: Strict naming conventions for files and directories to ensure easy navigation (kebab-case for files, numbered prefixes for ordering)
- **No Placeholders**: All content is fully generated and specific to the use case—no "TODO" or placeholder content
- **Terraform Best Practices**: All Terraform code follows Google Cloud best practices including:
  - Modular design with clear separation of concerns
  - Proper variable and output definitions
  - Security by default (least privilege IAM, encryption at rest)
  - Resource tagging for cost management and governance
  - Documentation in code comments and README files

## 🔗 Additional Resources

### Documentation
- **[Industry Reference Guide](industries.md)** - Industry-specific architecture recommendations and compliance mappings
- **[Architecture Documentation](ml-architectures/)** - Detailed technical documentation for each architecture
- **[Terraform Modules](terraform/)** - Production-ready Infrastructure as Code for each architecture

### External References
- **[Google Cloud Architecture Framework](https://cloud.google.com/architecture/framework)** - Comprehensive framework for designing GCP solutions
- **[Vertex AI Best Practices](https://cloud.google.com/vertex-ai/docs/best-practices)** - Official best practices for Vertex AI
- **[Google Cloud ML Solutions](https://cloud.google.com/solutions#machine-learning)** - Industry-specific ML solutions
- **[Terraform Google Provider](https://registry.terraform.io/providers/hashicorp/google/latest/docs)** - Official Terraform provider documentation

### Getting Help
- Consult with your Google Cloud Solutions Architect for architecture design assistance
- Visit the [Google Cloud Architecture Center](https://cloud.google.com/architecture) for additional reference architectures
- Join the Google Cloud community forums for peer support and discussions

---

<div align="center">

### 🌟 Star this repository if you find it helpful!

Made with ❤️ by [Jaydeep Gohel](https://jaydeepgohel.com)

</div>
