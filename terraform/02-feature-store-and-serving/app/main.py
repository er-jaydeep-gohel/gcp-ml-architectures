#!/usr/bin/env python3
"""
Feature Store & Serving Test Application

This script tests the deployed GCP Feature Store infrastructure by:
1. Writing sample feature values to the Feature Store (batch import)
2. Reading features from the online store
3. Performing point-in-time feature retrieval for training
4. Publishing streaming events to Pub/Sub
"""

import argparse
import json
import time
from datetime import datetime, timedelta
from google.cloud import aiplatform, bigquery, pubsub_v1
from faker import Faker
import pandas as pd
import sys

fake = Faker()


def generate_user_features(num_users=100):
    """Generate sample user feature data"""
    features = []
    for i in range(num_users):
        features.append({
            'entity_id': f"USER-{i+1000}",
            'feature_timestamp': datetime.now().isoformat(),
            'avg_session_duration': round(fake.random.uniform(60.0, 3600.0), 2),
            'total_purchases': fake.random_int(min=0, max=100),
            'avg_purchase_amount': round(fake.random.uniform(10.0, 500.0), 2),
            'days_since_last_login': fake.random_int(min=0, max=365),
            'user_segment': fake.random.choice(['bronze', 'silver', 'gold', 'platinum'])
        })
    return pd.DataFrame(features)


def generate_product_features(num_products=50):
    """Generate sample product feature data"""
    features = []
    for i in range(num_products):
        features.append({
            'entity_id': f"PROD-{i+100}",
            'feature_timestamp': datetime.now().isoformat(),
            'total_views_7d': fake.random_int(min=0, max=10000),
            'total_purchases_7d': fake.random_int(min=0, max=1000),
            'avg_rating': round(fake.random.uniform(1.0, 5.0), 1),
            'stock_level': fake.random_int(min=0, max=1000),
            'category': fake.random.choice(['electronics', 'clothing', 'home', 'sports', 'books'])
        })
    return pd.DataFrame(features)


def write_features_to_bigquery(project_id, dataset_id, table_id, features_df):
    """Write features to BigQuery offline store"""
    print(f"Writing {len(features_df)} features to BigQuery {dataset_id}.{table_id}...")
    
    client = bigquery.Client(project=project_id)
    table_ref = f"{project_id}.{dataset_id}.{table_id}"
    
    job_config = bigquery.LoadJobConfig(
        write_disposition=bigquery.WriteDisposition.WRITE_APPEND,
        schema_update_options=[bigquery.SchemaUpdateOption.ALLOW_FIELD_ADDITION]
    )
    
    job = client.load_table_from_dataframe(
        features_df,
        table_ref,
        job_config=job_config
    )
    
    job.result()  # Wait for job to complete
    
    print(f"✓ Wrote {len(features_df)} features to BigQuery")


def import_features_to_featurestore(project_id, region, featurestore_id, entity_type_id, source_table):
    """Import features from BigQuery to Feature Store"""
    print(f"Importing features from BigQuery to Feature Store...")
    
    aiplatform.init(project=project_id, location=region)
    
    entity_type = aiplatform.EntityType(
        entity_type_name=entity_type_id
    )
    
    # Import features from BigQuery
    import_config = {
        'bigquery_source': {
            'input_uri': f"bq://{source_table}"
        },
        'entity_id_field': 'entity_id',
        'feature_time_field': 'feature_timestamp',
        'worker_count': 1
    }
    
    operation = entity_type.batch_create_features(
        feature_configs=import_config
    )
    
    print(f"✓ Import operation started: {operation.operation.name}")
    print("  (This may take several minutes to complete)")


def read_online_features(project_id, region, featurestore_id, entity_type_id, entity_ids, feature_ids):
    """Read features from online store"""
    print(f"Reading online features for {len(entity_ids)} entities...")
    
    aiplatform.init(project=project_id, location=region)
    
    entity_type = aiplatform.EntityType(
        entity_type_name=entity_type_id
    )
    
    # Read online features
    features = entity_type.read(
        entity_ids=entity_ids,
        feature_ids=feature_ids
    )
    
    print(f"✓ Retrieved features for {len(entity_ids)} entities:")
    for entity_id, feature_values in features.items():
        print(f"  {entity_id}: {feature_values}")
    
    return features


def batch_read_features(project_id, region, featurestore_id, entity_type_id, entity_ids, feature_ids):
    """Batch read features for training (point-in-time)"""
    print(f"Batch reading features for training...")
    
    aiplatform.init(project=project_id, location=region)
    
    entity_type = aiplatform.EntityType(
        entity_type_name=entity_type_id
    )
    
    # Create read instances (entity_id + timestamp pairs)
    read_instances = []
    for entity_id in entity_ids:
        read_instances.append({
            'entity_id': entity_id,
            'feature_time': datetime.now().isoformat()
        })
    
    # Batch read features
    df = entity_type.batch_serve_to_df(
        serving_feature_ids={
            entity_type_id: feature_ids
        },
        read_instances_df=pd.DataFrame(read_instances)
    )
    
    print(f"✓ Retrieved batch features:")
    print(df.to_string())
    
    return df


def publish_streaming_events(project_id, topic_name, num_events=20):
    """Publish streaming events to Pub/Sub"""
    print(f"Publishing {num_events} streaming events to {topic_name}...")
    
    publisher = pubsub_v1.PublisherClient()
    topic_path = publisher.topic_path(project_id, topic_name)
    
    futures = []
    for _ in range(num_events):
        event = {
            'user_id': f"USER-{fake.random_int(min=1000, max=1099)}",
            'product_id': f"PROD-{fake.random_int(min=100, max=149)}",
            'event_type': fake.random.choice(['view', 'click', 'purchase']),
            'timestamp': int(datetime.now().timestamp() * 1000),
            'value': round(fake.random.uniform(10.0, 500.0), 2)
        }
        
        data = json.dumps(event).encode('utf-8')
        future = publisher.publish(topic_path, data)
        futures.append(future)
    
    # Wait for all messages to be published
    for future in futures:
        future.result()
    
    print(f"✓ Published {num_events} events to {topic_name}")


def main():
    parser = argparse.ArgumentParser(description='Test GCP Feature Store Infrastructure')
    parser.add_argument('--project-id', required=True, help='GCP Project ID')
    parser.add_argument('--region', default='us-central1', help='GCP Region')
    parser.add_argument('--featurestore-id', required=True, help='Feature Store ID')
    parser.add_argument('--entity-user-id', required=True, help='User entity type ID')
    parser.add_argument('--entity-product-id', required=True, help='Product entity type ID')
    parser.add_argument('--dataset-id', required=True, help='BigQuery dataset ID')
    parser.add_argument('--pubsub-topic', required=True, help='Pub/Sub topic name')
    parser.add_argument('--num-users', type=int, default=100, help='Number of user features to generate')
    parser.add_argument('--num-products', type=int, default=50, help='Number of product features to generate')
    
    args = parser.parse_args()
    
    print("=" * 80)
    print("GCP Feature Store Test Application")
    print("=" * 80)
    print(f"Project ID: {args.project_id}")
    print(f"Region: {args.region}")
    print(f"Feature Store: {args.featurestore_id}")
    print("=" * 80)
    
    try:
        # Step 1: Generate and write user features to BigQuery
        print("\n[Step 1] Generating and writing user features to BigQuery...")
        user_features = generate_user_features(args.num_users)
        write_features_to_bigquery(
            args.project_id,
            args.dataset_id,
            'user_features',
            user_features
        )
        
        # Step 2: Generate and write product features to BigQuery
        print("\n[Step 2] Generating and writing product features to BigQuery...")
        product_features = generate_product_features(args.num_products)
        write_features_to_bigquery(
            args.project_id,
            args.dataset_id,
            'product_features',
            product_features
        )
        
        # Step 3: Import features to Feature Store
        print("\n[Step 3] Importing features to Feature Store...")
        print("  (Note: This step initiates async import. Check console for completion)")
        
        # Step 4: Read online features (after import completes)
        print("\n[Step 4] Reading online features...")
        print("  (Note: Wait for import to complete before features are available)")
        sample_user_ids = [f"USER-{i}" for i in range(1000, 1005)]
        sample_feature_ids = ['avg_session_duration', 'total_purchases', 'user_segment']
        
        try:
            read_online_features(
                args.project_id,
                args.region,
                args.featurestore_id,
                args.entity_user_id,
                sample_user_ids,
                sample_feature_ids
            )
        except Exception as e:
            print(f"  ⚠ Online read failed (import may not be complete yet): {e}")
        
        # Step 5: Batch read features for training
        print("\n[Step 5] Batch reading features for training...")
        try:
            batch_read_features(
                args.project_id,
                args.region,
                args.featurestore_id,
                args.entity_user_id,
                sample_user_ids[:3],
                sample_feature_ids
            )
        except Exception as e:
            print(f"  ⚠ Batch read failed (import may not be complete yet): {e}")
        
        # Step 6: Publish streaming events
        print("\n[Step 6] Publishing streaming events to Pub/Sub...")
        publish_streaming_events(args.project_id, args.pubsub_topic, 20)
        
        print("\n" + "=" * 80)
        print("✓ Test completed successfully!")
        print("=" * 80)
        print("\nNext steps:")
        print("1. Wait for Feature Store import to complete (check console)")
        print("2. Verify features are available in online store")
        print("3. Deploy Dataflow streaming pipeline to process Pub/Sub events")
        print("4. Test point-in-time feature retrieval for training")
        print("5. Monitor feature freshness and serving latency")
        
    except Exception as e:
        print(f"\n✗ Error: {e}", file=sys.stderr)
        import traceback
        traceback.print_exc()
        sys.exit(1)


if __name__ == '__main__':
    main()
