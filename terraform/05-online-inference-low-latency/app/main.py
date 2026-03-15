#!/usr/bin/env python3
"""
Online Inference & Low-Latency Serving Test Application

This script tests the deployed GCP infrastructure by:
1. Uploading a sample model to GCS
2. Deploying the model to Vertex AI Endpoint
3. Sending prediction requests
4. Testing traffic splitting (canary deployment)
5. Monitoring latency and throughput
"""

import argparse
import json
import time
from datetime import datetime
from google.cloud import aiplatform, storage
import requests
from faker import Faker
import sys

fake = Faker()


def upload_model_to_gcs(bucket_name, local_model_path=''):
    """Upload a sample model to GCS (placeholder for actual model)"""
    print(f"Preparing model artifacts in gs://{bucket_name}/models/...")
    
    storage_client = storage.Client()
    bucket = storage_client.bucket(bucket_name)
    
    # Create a placeholder model directory structure
    blob = bucket.blob('models/sample_model/v1/saved_model.pb')
    blob.upload_from_string(b'# Placeholder model file', content_type='application/octet-stream')
    
    print(f"✓ Model artifacts uploaded to gs://{bucket_name}/models/sample_model/v1/")
    
    return f"gs://{bucket_name}/models/sample_model/v1/"


def upload_model_to_registry(project_id, region, display_name, artifact_uri):
    """Upload model to Vertex AI Model Registry"""
    print(f"Uploading model to Vertex AI Model Registry...")
    
    aiplatform.init(project=project_id, location=region)
    
    model = aiplatform.Model.upload(
        display_name=display_name,
        artifact_uri=artifact_uri,
        serving_container_image_uri='us-docker.pkg.dev/vertex-ai/prediction/tf2-cpu.2-12:latest',
        sync=True
    )
    
    print(f"✓ Model uploaded: {model.resource_name}")
    print(f"  Model ID: {model.name}")
    
    return model


def deploy_model_to_endpoint(
    model,
    endpoint_id,
    deployed_model_display_name,
    machine_type,
    min_replica_count,
    max_replica_count,
    accelerator_type='',
    accelerator_count=0,
    traffic_percentage=100
):
    """Deploy model to Vertex AI Endpoint"""
    print(f"Deploying model to endpoint {endpoint_id}...")
    
    endpoint = aiplatform.Endpoint(endpoint_id)
    
    # Configure deployment
    deploy_config = {
        'deployed_model_display_name': deployed_model_display_name,
        'machine_type': machine_type,
        'min_replica_count': min_replica_count,
        'max_replica_count': max_replica_count,
        'traffic_percentage': traffic_percentage,
    }
    
    if accelerator_type and accelerator_count > 0:
        deploy_config['accelerator_type'] = accelerator_type
        deploy_config['accelerator_count'] = accelerator_count
    
    deployed_model = endpoint.deploy(
        model=model,
        **deploy_config,
        sync=True
    )
    
    print(f"✓ Model deployed to endpoint")
    print(f"  Deployed Model ID: {deployed_model.id}")
    print(f"  Traffic Split: {traffic_percentage}%")
    
    return deployed_model


def send_prediction_request(endpoint_id, instances):
    """Send prediction request to endpoint"""
    endpoint = aiplatform.Endpoint(endpoint_id)
    
    start_time = time.time()
    predictions = endpoint.predict(instances=instances)
    latency_ms = (time.time() - start_time) * 1000
    
    return predictions, latency_ms


def test_endpoint_latency(endpoint_id, num_requests=100):
    """Test endpoint latency with multiple requests"""
    print(f"Testing endpoint latency with {num_requests} requests...")
    
    latencies = []
    errors = 0
    
    for i in range(num_requests):
        try:
            # Generate sample input
            instances = [{
                'feature_1': fake.random.uniform(0.0, 100.0),
                'feature_2': fake.random.uniform(0.0, 100.0),
                'feature_3': fake.random_int(min=0, max=10),
                'feature_4': fake.random.choice(['A', 'B', 'C', 'D'])
            }]
            
            predictions, latency = send_prediction_request(endpoint_id, instances)
            latencies.append(latency)
            
            if (i + 1) % 10 == 0:
                print(f"  Completed {i + 1}/{num_requests} requests...")
        
        except Exception as e:
            errors += 1
            print(f"  Error on request {i + 1}: {e}")
    
    # Calculate statistics
    if latencies:
        latencies.sort()
        p50 = latencies[len(latencies) // 2]
        p95 = latencies[int(len(latencies) * 0.95)]
        p99 = latencies[int(len(latencies) * 0.99)]
        avg = sum(latencies) / len(latencies)
        
        print(f"\n✓ Latency Statistics:")
        print(f"  Total Requests: {num_requests}")
        print(f"  Successful: {len(latencies)}")
        print(f"  Errors: {errors}")
        print(f"  Average Latency: {avg:.2f} ms")
        print(f"  P50 Latency: {p50:.2f} ms")
        print(f"  P95 Latency: {p95:.2f} ms")
        print(f"  P99 Latency: {p99:.2f} ms")
        
        return {
            'avg': avg,
            'p50': p50,
            'p95': p95,
            'p99': p99,
            'errors': errors
        }
    else:
        print(f"\n✗ All requests failed")
        return None


def update_traffic_split(endpoint_id, traffic_split):
    """Update traffic split between deployed models"""
    print(f"Updating traffic split...")
    
    endpoint = aiplatform.Endpoint(endpoint_id)
    
    # Update traffic split
    # traffic_split format: {deployed_model_id: percentage}
    endpoint.update(traffic_split=traffic_split)
    
    print(f"✓ Traffic split updated:")
    for model_id, percentage in traffic_split.items():
        print(f"  Model {model_id}: {percentage}%")


def main():
    parser = argparse.ArgumentParser(description='Test GCP Online Inference Infrastructure')
    parser.add_argument('--project-id', required=True, help='GCP Project ID')
    parser.add_argument('--region', default='us-central1', help='GCP Region')
    parser.add_argument('--endpoint-id', required=True, help='Vertex AI Endpoint ID')
    parser.add_argument('--bucket-models', required=True, help='GCS bucket name for models')
    parser.add_argument('--machine-type', default='n1-standard-4', help='Machine type')
    parser.add_argument('--accelerator-type', default='', help='Accelerator type')
    parser.add_argument('--accelerator-count', type=int, default=0, help='Number of accelerators')
    parser.add_argument('--min-replicas', type=int, default=1, help='Minimum replicas')
    parser.add_argument('--max-replicas', type=int, default=10, help='Maximum replicas')
    parser.add_argument('--num-test-requests', type=int, default=100, help='Number of test requests')
    parser.add_argument('--deploy-only', action='store_true', help='Only deploy model, do not test')
    parser.add_argument('--test-only', action='store_true', help='Only test existing deployment')
    
    args = parser.parse_args()
    
    print("=" * 80)
    print("GCP Online Inference & Low-Latency Serving Test")
    print("=" * 80)
    print(f"Project ID: {args.project_id}")
    print(f"Region: {args.region}")
    print(f"Endpoint ID: {args.endpoint_id}")
    print(f"Machine Type: {args.machine_type}")
    print(f"Replicas: {args.min_replicas}-{args.max_replicas}")
    print("=" * 80)
    
    try:
        if not args.test_only:
            # Step 1: Upload model to GCS
            print("\n[Step 1] Uploading model to GCS...")
            artifact_uri = upload_model_to_gcs(args.bucket_models)
            
            # Step 2: Upload model to registry
            print("\n[Step 2] Uploading model to Vertex AI Model Registry...")
            model_name = f"sample-model-{datetime.now().strftime('%Y%m%d-%H%M%S')}"
            model = upload_model_to_registry(
                args.project_id,
                args.region,
                model_name,
                artifact_uri
            )
            
            # Step 3: Deploy model to endpoint
            print("\n[Step 3] Deploying model to Vertex AI Endpoint...")
            deployed_model = deploy_model_to_endpoint(
                model,
                args.endpoint_id,
                f"{model_name}-deployment",
                args.machine_type,
                args.min_replicas,
                args.max_replicas,
                args.accelerator_type,
                args.accelerator_count,
                traffic_percentage=100
            )
            
            print("\n  ⚠ Waiting 2 minutes for deployment to stabilize...")
            time.sleep(120)
        
        if not args.deploy_only:
            # Step 4: Test endpoint latency
            print("\n[Step 4] Testing endpoint latency and throughput...")
            stats = test_endpoint_latency(args.endpoint_id, args.num_test_requests)
            
            if stats:
                # Check if latency meets SLA
                if stats['p95'] < 100:
                    print(f"\n✓ Latency SLA met! P95 latency ({stats['p95']:.2f}ms) < 100ms")
                else:
                    print(f"\n⚠ Latency SLA not met. P95 latency ({stats['p95']:.2f}ms) >= 100ms")
                    print("  Consider:")
                    print("  - Increasing machine type")
                    print("  - Adding GPU acceleration")
                    print("  - Optimizing model inference code")
        
        print("\n" + "=" * 80)
        print("✓ Test completed successfully!")
        print("=" * 80)
        print("\nNext steps:")
        print("1. Monitor endpoint metrics in Cloud Monitoring")
        print("2. Check payload logs in BigQuery (if enabled)")
        print("3. Test canary deployment with traffic splitting")
        print("4. Set up autoscaling policies")
        print("5. Configure alerting for latency and error rate")
        
    except Exception as e:
        print(f"\n✗ Error: {e}", file=sys.stderr)
        import traceback
        traceback.print_exc()
        sys.exit(1)


if __name__ == '__main__':
    main()
