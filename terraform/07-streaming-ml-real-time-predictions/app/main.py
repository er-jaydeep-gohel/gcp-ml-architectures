#!/usr/bin/env python3
"""
Streaming ML Test Application

This script tests the streaming ML architecture by:
1. Publishing synthetic events to Pub/Sub
2. Monitoring the Dataflow pipeline
3. Validating predictions in BigQuery
4. Checking for errors in DLQ
"""

import os
import sys
import time
import json
import argparse
import uuid
from datetime import datetime
from google.cloud import pubsub_v1
from google.cloud import bigquery
from google.api_core import exceptions


def generate_synthetic_events(num_events=100):
    """Generate synthetic event data"""
    print(f"Generating {num_events} synthetic events...")
    
    events = []
    event_types = ['click', 'purchase', 'view', 'search', 'add_to_cart']
    
    for i in range(num_events):
        event = {
            'event_id': str(uuid.uuid4()),
            'user_id': f'user_{i % 100}',
            'event_type': event_types[i % len(event_types)],
            'timestamp': datetime.utcnow().isoformat(),
            'data': {
                'value1': float(i % 10),
                'value2': float((i * 2) % 10),
                'session_id': str(uuid.uuid4())
            }
        }
        events.append(event)
    
    print(f"Generated {len(events)} events")
    return events


def publish_events(project_id, topic_name, events, batch_size=10):
    """Publish events to Pub/Sub"""
    print(f"Publishing events to {topic_name}...")
    
    publisher = pubsub_v1.PublisherClient()
    topic_path = publisher.topic_path(project_id, topic_name)
    
    published_count = 0
    futures = []
    
    for event in events:
        message_data = json.dumps(event).encode('utf-8')
        future = publisher.publish(topic_path, message_data)
        futures.append(future)
        published_count += 1
        
        if published_count % batch_size == 0:
            # Wait for batch to complete
            for f in futures:
                f.result()
            futures = []
            print(f"Published {published_count}/{len(events)} events")
            time.sleep(0.5)
    
    # Wait for remaining
    for f in futures:
        f.result()
    
    print(f"Successfully published {published_count} events")
    return published_count


def monitor_subscription(project_id, subscription_name, timeout_seconds=60):
    """Monitor Pub/Sub subscription for backlog"""
    print(f"Monitoring subscription: {subscription_name}")
    
    subscriber = pubsub_v1.SubscriberClient()
    subscription_path = subscriber.subscription_path(project_id, subscription_name)
    
    start_time = time.time()
    
    while time.time() - start_time < timeout_seconds:
        try:
            response = subscriber.get_subscription(request={"subscription": subscription_path})
            print(f"Subscription state: {response.state}")
            time.sleep(5)
        except Exception as e:
            print(f"Error monitoring subscription: {e}")
            break
    
    print("Monitoring complete")


def validate_predictions(project_id, dataset_id, table_id, expected_count, timeout_minutes=10):
    """Validate predictions in BigQuery"""
    print(f"Validating predictions in {project_id}.{dataset_id}.{table_id}")
    
    client = bigquery.Client(project=project_id)
    
    query = f"""
    SELECT 
        COUNT(*) as total_predictions,
        AVG(prediction) as avg_prediction,
        MIN(prediction) as min_prediction,
        MAX(prediction) as max_prediction,
        AVG(processing_time_ms) as avg_processing_time_ms,
        COUNT(DISTINCT model_version) as model_versions
    FROM `{project_id}.{dataset_id}.{table_id}`
    WHERE prediction_timestamp >= TIMESTAMP_SUB(CURRENT_TIMESTAMP(), INTERVAL 1 HOUR)
    """
    
    start_time = time.time()
    timeout_seconds = timeout_minutes * 60
    
    while time.time() - start_time < timeout_seconds:
        try:
            results = client.query(query).result()
            
            for row in results:
                print("\nPredictions Summary:")
                print(f"  Total Predictions: {row.total_predictions}")
                print(f"  Avg Prediction: {row.avg_prediction:.4f}")
                print(f"  Min Prediction: {row.min_prediction:.4f}")
                print(f"  Max Prediction: {row.max_prediction:.4f}")
                print(f"  Avg Processing Time: {row.avg_processing_time_ms:.2f} ms")
                print(f"  Model Versions: {row.model_versions}")
                
                if row.total_predictions >= expected_count * 0.9:
                    print(f"\n✓ Validation successful! Found {row.total_predictions}/{expected_count} predictions")
                    return True
                else:
                    print(f"\nWaiting for more predictions... ({row.total_predictions}/{expected_count})")
            
            time.sleep(10)
            
        except Exception as e:
            print(f"Error querying BigQuery: {e}")
            time.sleep(10)
    
    print(f"\n✗ Validation timeout: Not enough predictions found")
    return False


def check_dlq(project_id, dataset_id, table_id):
    """Check Dead Letter Queue for errors"""
    print(f"Checking DLQ: {project_id}.{dataset_id}.{table_id}")
    
    client = bigquery.Client(project=project_id)
    
    query = f"""
    SELECT 
        COUNT(*) as error_count,
        error_message,
        COUNT(*) as occurrences
    FROM `{project_id}.{dataset_id}.{table_id}`
    WHERE error_timestamp >= TIMESTAMP_SUB(CURRENT_TIMESTAMP(), INTERVAL 1 HOUR)
    GROUP BY error_message
    ORDER BY occurrences DESC
    LIMIT 10
    """
    
    try:
        results = client.query(query).result()
        
        error_count = 0
        for row in results:
            error_count += row.occurrences
            print(f"\nError: {row.error_message}")
            print(f"  Occurrences: {row.occurrences}")
        
        if error_count == 0:
            print("\n✓ No errors found in DLQ")
        else:
            print(f"\n⚠ Found {error_count} errors in DLQ")
        
        return error_count
        
    except Exception as e:
        print(f"Error querying DLQ: {e}")
        return -1


def main():
    parser = argparse.ArgumentParser(description='Streaming ML Test Application')
    parser.add_argument('--project-id', required=True, help='GCP Project ID')
    parser.add_argument('--input-topic', required=True, help='Input Pub/Sub topic name')
    parser.add_argument('--input-subscription', required=True, help='Input subscription name')
    parser.add_argument('--predictions-dataset', required=True, help='BigQuery predictions dataset')
    parser.add_argument('--predictions-table', required=True, help='BigQuery predictions table')
    parser.add_argument('--dlq-table', required=True, help='BigQuery DLQ table')
    parser.add_argument('--num-events', type=int, default=100, help='Number of events to generate')
    
    args = parser.parse_args()
    
    print("=" * 80)
    print("Streaming ML Test Application")
    print("=" * 80)
    
    # Step 1: Generate synthetic events
    events = generate_synthetic_events(args.num_events)
    
    # Step 2: Publish events to Pub/Sub
    published_count = publish_events(args.project_id, args.input_topic, events)
    
    # Step 3: Monitor subscription
    print("\nWaiting for pipeline to process events...")
    time.sleep(30)
    
    # Step 4: Validate predictions
    success = validate_predictions(
        args.project_id,
        args.predictions_dataset,
        args.predictions_table,
        published_count
    )
    
    # Step 5: Check DLQ
    error_count = check_dlq(
        args.project_id,
        args.predictions_dataset,
        args.dlq_table
    )
    
    print("\n" + "=" * 80)
    if success and error_count == 0:
        print("✓ Test completed successfully!")
    elif success and error_count > 0:
        print("⚠ Test completed with some errors in DLQ")
    else:
        print("✗ Test failed")
    print("=" * 80)
    
    sys.exit(0 if success else 1)


if __name__ == '__main__':
    main()
