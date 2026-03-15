#!/usr/bin/env python3
"""
Edge ML Test Application

This script tests the edge ML architecture by:
1. Simulating edge device registration
2. Uploading a test TFLite model
3. Running simulated inference
4. Validating logs in BigQuery
"""

import os
import sys
import time
import json
import argparse
import uuid
from datetime import datetime
from google.cloud import storage
from google.cloud import bigquery
from google.cloud import pubsub_v1


def register_test_device(project_id, region, registry_id, device_id):
    """Register a test device (placeholder - implement custom registry)"""
    print(f"Device registration: {device_id}")
    print("Note: Implement custom device registry using Cloud Run + Firestore")
    print(f"Device {device_id} would be registered in custom registry")
    return True


def upload_test_model(bucket_name, model_path, model_version):
    """Upload test TFLite model to GCS"""
    print(f"Uploading model to gs://{bucket_name}/models/{model_version}.tflite")
    
    storage_client = storage.Client()
    bucket = storage_client.bucket(bucket_name)
    blob = bucket.blob(f"models/{model_version}.tflite")
    
    blob.upload_from_filename(model_path)
    
    print(f"Model uploaded successfully")
    return f"gs://{bucket_name}/models/{model_version}.tflite"


def simulate_inference(device_id, model_version, num_inferences=10):
    """Simulate inference logs"""
    print(f"Simulating {num_inferences} inferences...")
    
    logs = []
    for i in range(num_inferences):
        log = {
            'device_id': device_id,
            'inference_id': str(uuid.uuid4()),
            'model_version': model_version,
            'input_type': 'image',
            'prediction': 0.85 + (i % 10) * 0.01,
            'confidence': 0.90 + (i % 10) * 0.005,
            'latency_ms': 8 + (i % 5),
            'inference_timestamp': datetime.utcnow().isoformat(),
            'uploaded_timestamp': datetime.utcnow().isoformat()
        }
        logs.append(log)
    
    print(f"Generated {len(logs)} inference logs")
    return logs


def upload_logs_to_bigquery(project_id, dataset_id, table_id, logs):
    """Upload logs to BigQuery"""
    print(f"Uploading logs to {project_id}.{dataset_id}.{table_id}")
    
    client = bigquery.Client(project=project_id)
    table_ref = f"{project_id}.{dataset_id}.{table_id}"
    
    errors = client.insert_rows_json(table_ref, logs)
    
    if errors:
        print(f"Errors inserting rows: {errors}")
        return False
    else:
        print(f"Successfully uploaded {len(logs)} logs")
        return True


def send_test_telemetry(project_id, topic_name, device_id, model_version):
    """Send test telemetry to Pub/Sub"""
    print(f"Sending telemetry to {topic_name}")
    
    publisher = pubsub_v1.PublisherClient()
    topic_path = publisher.topic_path(project_id, topic_name)
    
    metrics = {
        'device_id': device_id,
        'model_version': model_version,
        'cpu_usage_percent': 45.2,
        'memory_usage_mb': 512,
        'disk_usage_percent': 35.8,
        'temperature_celsius': 42.5,
        'uptime_seconds': 3600,
        'metric_timestamp': datetime.utcnow().isoformat()
    }
    
    message_data = json.dumps(metrics).encode('utf-8')
    future = publisher.publish(topic_path, message_data)
    future.result()
    
    print("Telemetry sent successfully")


def validate_logs(project_id, dataset_id, table_id, device_id):
    """Validate logs in BigQuery"""
    print(f"Validating logs for device {device_id}")
    
    client = bigquery.Client(project=project_id)
    
    query = f"""
    SELECT 
        COUNT(*) as total_inferences,
        AVG(latency_ms) as avg_latency_ms,
        MIN(latency_ms) as min_latency_ms,
        MAX(latency_ms) as max_latency_ms,
        AVG(prediction) as avg_prediction,
        COUNT(DISTINCT model_version) as model_versions
    FROM `{project_id}.{dataset_id}.{table_id}`
    WHERE device_id = '{device_id}'
    AND inference_timestamp >= TIMESTAMP_SUB(CURRENT_TIMESTAMP(), INTERVAL 1 HOUR)
    """
    
    results = client.query(query).result()
    
    for row in results:
        print("\nValidation Results:")
        print(f"  Total Inferences: {row.total_inferences}")
        print(f"  Avg Latency: {row.avg_latency_ms:.2f} ms")
        print(f"  Min Latency: {row.min_latency_ms} ms")
        print(f"  Max Latency: {row.max_latency_ms} ms")
        print(f"  Avg Prediction: {row.avg_prediction:.4f}")
        print(f"  Model Versions: {row.model_versions}")
        
        return row.total_inferences > 0
    
    return False


def main():
    parser = argparse.ArgumentParser(description='Edge ML Test Application')
    parser.add_argument('--project-id', required=True, help='GCP Project ID')
    parser.add_argument('--region', default='us-central1', help='GCP Region')
    parser.add_argument('--registry-id', required=True, help='IoT Core registry ID')
    parser.add_argument('--device-id', default='test-device-001', help='Device ID')
    parser.add_argument('--tflite-bucket', required=True, help='TFLite models bucket')
    parser.add_argument('--model-path', required=True, help='Path to test TFLite model')
    parser.add_argument('--bq-dataset', required=True, help='BigQuery dataset')
    parser.add_argument('--bq-table', default='inference_logs', help='BigQuery table')
    parser.add_argument('--telemetry-topic', required=True, help='Telemetry Pub/Sub topic')
    parser.add_argument('--num-inferences', type=int, default=10, help='Number of test inferences')
    
    args = parser.parse_args()
    
    print("=" * 80)
    print("Edge ML Test Application")
    print("=" * 80)
    
    model_version = f"v{int(time.time())}"
    
    # Step 1: Register device
    if not register_test_device(args.project_id, args.region, args.registry_id, args.device_id):
        print("Failed to register device")
        sys.exit(1)
    
    # Step 2: Upload test model
    model_uri = upload_test_model(args.tflite_bucket, args.model_path, model_version)
    
    # Step 3: Simulate inference
    logs = simulate_inference(args.device_id, model_version, args.num_inferences)
    
    # Step 4: Upload logs
    if not upload_logs_to_bigquery(args.project_id, args.bq_dataset, args.bq_table, logs):
        print("Failed to upload logs")
        sys.exit(1)
    
    # Step 5: Send telemetry
    send_test_telemetry(args.project_id, args.telemetry_topic, args.device_id, model_version)
    
    # Step 6: Validate
    print("\nWaiting for logs to be available...")
    time.sleep(10)
    
    if validate_logs(args.project_id, args.bq_dataset, args.bq_table, args.device_id):
        print("\n" + "=" * 80)
        print("✓ Test completed successfully!")
        print("=" * 80)
    else:
        print("\n" + "=" * 80)
        print("✗ Test failed: No logs found")
        print("=" * 80)
        sys.exit(1)


if __name__ == '__main__':
    main()
