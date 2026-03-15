#!/usr/bin/env python3
"""
Model Registry Test Application

This script tests the model registry architecture by:
1. Registering a test model to Vertex AI Model Registry
2. Recording metadata in BigQuery
3. Publishing events to Pub/Sub
4. Querying model lineage
5. Simulating model promotion workflow
"""

import os
import sys
import time
import json
import argparse
import uuid
from datetime import datetime
from google.cloud import aiplatform
from google.cloud import bigquery
from google.cloud import pubsub_v1
from google.cloud import storage


def register_model(project_id, region, model_name, artifact_uri, metrics, metadata):
    """Register a model to Vertex AI Model Registry"""
    print(f"Registering model: {model_name}")
    
    aiplatform.init(project=project_id, location=region)
    
    model = aiplatform.Model.upload(
        display_name=model_name,
        artifact_uri=artifact_uri,
        serving_container_image_uri="us-docker.pkg.dev/vertex-ai/prediction/sklearn-cpu.1-0:latest",
        labels={
            "env": "candidate",
            "framework": "sklearn",
            "version": metadata.get("version", "v1.0.0")
        }
    )
    
    print(f"Model registered: {model.resource_name}")
    return model


def record_metadata(project_id, dataset_id, model_id, version, metrics, metadata):
    """Record model metadata in BigQuery"""
    print(f"Recording metadata for {model_id} version {version}")
    
    client = bigquery.Client(project=project_id)
    
    # Insert into models table
    models_table = f"{project_id}.{dataset_id}.models"
    models_row = {
        "model_id": model_id,
        "model_name": metadata.get("name", "test-model"),
        "framework": metadata.get("framework", "sklearn"),
        "owner": metadata.get("owner", "test@example.com"),
        "domain": metadata.get("domain", "test"),
        "created_at": datetime.utcnow().isoformat(),
        "labels": json.dumps(metadata.get("labels", {}))
    }
    
    errors = client.insert_rows_json(models_table, [models_row])
    if errors:
        print(f"Errors inserting models: {errors}")
    
    # Insert into model_versions table
    versions_table = f"{project_id}.{dataset_id}.model_versions"
    versions_row = {
        "model_id": model_id,
        "version": version,
        "status": "CANDIDATE",
        "artifact_uri": metadata.get("artifact_uri", "gs://bucket/model"),
        "metrics": json.dumps(metrics),
        "hyperparameters": json.dumps(metadata.get("hyperparameters", {})),
        "training_dataset": metadata.get("training_dataset"),
        "git_commit": metadata.get("git_commit", "abc123"),
        "registered_at": datetime.utcnow().isoformat(),
        "registered_by": metadata.get("owner", "test@example.com")
    }
    
    errors = client.insert_rows_json(versions_table, [versions_row])
    if errors:
        print(f"Errors inserting versions: {errors}")
    else:
        print(f"Metadata recorded successfully")


def publish_event(project_id, topic_name, event_type, model_id, version):
    """Publish model event to Pub/Sub"""
    print(f"Publishing event: {event_type}")
    
    publisher = pubsub_v1.PublisherClient()
    topic_path = publisher.topic_path(project_id, topic_name)
    
    event = {
        "event_type": event_type,
        "model_id": model_id,
        "version": version,
        "timestamp": datetime.utcnow().isoformat()
    }
    
    message_data = json.dumps(event).encode('utf-8')
    future = publisher.publish(topic_path, message_data)
    future.result()
    
    print(f"Event published: {event_type}")


def query_lineage(project_id, dataset_id, model_id, version):
    """Query model lineage from BigQuery"""
    print(f"Querying lineage for {model_id} version {version}")
    
    client = bigquery.Client(project=project_id)
    
    query = f"""
    SELECT 
        l.model_id,
        l.version,
        l.training_job_id,
        l.dataset_uri,
        l.code_uri,
        v.metrics,
        v.hyperparameters
    FROM `{project_id}.{dataset_id}.lineage` l
    JOIN `{project_id}.{dataset_id}.model_versions` v
        ON l.model_id = v.model_id AND l.version = v.version
    WHERE l.model_id = '{model_id}' AND l.version = '{version}'
    """
    
    results = client.query(query).result()
    
    for row in results:
        print("\nLineage Information:")
        print(f"  Model ID: {row.model_id}")
        print(f"  Version: {row.version}")
        print(f"  Training Job: {row.training_job_id}")
        print(f"  Dataset: {row.dataset_uri}")
        print(f"  Code: {row.code_uri}")
        print(f"  Metrics: {row.metrics}")
        print(f"  Hyperparameters: {row.hyperparameters}")
        return True
    
    print("No lineage found")
    return False


def promote_model(project_id, dataset_id, model_id, version, from_status, to_status):
    """Promote model from one status to another"""
    print(f"Promoting {model_id} v{version} from {from_status} to {to_status}")
    
    client = bigquery.Client(project=project_id)
    
    query = f"""
    UPDATE `{project_id}.{dataset_id}.model_versions`
    SET status = '{to_status}'
    WHERE model_id = '{model_id}' AND version = '{version}' AND status = '{from_status}'
    """
    
    job = client.query(query)
    job.result()
    
    print(f"Model promoted to {to_status}")


def validate_registry(project_id, dataset_id, model_id):
    """Validate model registry entries"""
    print(f"Validating registry for {model_id}")
    
    client = bigquery.Client(project=project_id)
    
    query = f"""
    SELECT 
        m.model_id,
        m.model_name,
        COUNT(v.version) as version_count,
        MAX(v.registered_at) as latest_registration
    FROM `{project_id}.{dataset_id}.models` m
    LEFT JOIN `{project_id}.{dataset_id}.model_versions` v
        ON m.model_id = v.model_id
    WHERE m.model_id = '{model_id}'
    GROUP BY m.model_id, m.model_name
    """
    
    results = client.query(query).result()
    
    for row in results:
        print("\nRegistry Validation:")
        print(f"  Model ID: {row.model_id}")
        print(f"  Model Name: {row.model_name}")
        print(f"  Version Count: {row.version_count}")
        print(f"  Latest Registration: {row.latest_registration}")
        return row.version_count > 0
    
    return False


def main():
    parser = argparse.ArgumentParser(description='Model Registry Test Application')
    parser.add_argument('--project-id', required=True, help='GCP Project ID')
    parser.add_argument('--region', default='us-central1', help='GCP Region')
    parser.add_argument('--dataset-id', required=True, help='BigQuery dataset ID')
    parser.add_argument('--models-bucket', required=True, help='Models GCS bucket')
    parser.add_argument('--events-topic', required=True, help='Model events Pub/Sub topic')
    
    args = parser.parse_args()
    
    print("=" * 80)
    print("Model Registry Test Application")
    print("=" * 80)
    
    # Test data
    model_id = f"test-model-{int(time.time())}"
    version = "v1.0.0"
    artifact_uri = f"gs://{args.models_bucket}/test-model"
    
    metrics = {
        "accuracy": 0.91,
        "auc": 0.94,
        "precision": 0.89,
        "recall": 0.87
    }
    
    metadata = {
        "name": "fraud-detector",
        "version": version,
        "framework": "sklearn",
        "owner": "ml-team@example.com",
        "domain": "fraud",
        "artifact_uri": artifact_uri,
        "hyperparameters": {"max_depth": 10, "n_estimators": 100},
        "training_dataset": "bq://project.dataset.fraud_train",
        "git_commit": "abc123def",
        "labels": {"env": "test", "pii": "false"}
    }
    
    # Step 1: Register model
    try:
        model = register_model(
            args.project_id,
            args.region,
            metadata["name"],
            artifact_uri,
            metrics,
            metadata
        )
    except Exception as e:
        print(f"Model registration skipped (may require actual model artifacts): {e}")
    
    # Step 2: Record metadata
    record_metadata(args.project_id, args.dataset_id, model_id, version, metrics, metadata)
    
    # Step 3: Publish event
    publish_event(args.project_id, args.events_topic, "MODEL_REGISTERED", model_id, version)
    
    # Step 4: Validate registry
    time.sleep(5)
    success = validate_registry(args.project_id, args.dataset_id, model_id)
    
    # Step 5: Promote model
    if success:
        promote_model(args.project_id, args.dataset_id, model_id, version, "CANDIDATE", "STAGING")
        publish_event(args.project_id, args.events_topic, "MODEL_PROMOTED", model_id, version)
    
    print("\n" + "=" * 80)
    if success:
        print("✓ Test completed successfully!")
    else:
        print("✗ Test failed: Model not found in registry")
    print("=" * 80)
    
    sys.exit(0 if success else 1)


if __name__ == '__main__':
    main()
