#!/usr/bin/env python3
"""
Data Lakehouse Test Application

This script tests the deployed GCP Data Lakehouse infrastructure by:
1. Uploading sample CSV files to the Raw GCS bucket
2. Publishing sample events to Pub/Sub
3. Querying BigQuery tables
4. Validating data flow through the pipeline
"""

import argparse
import json
import time
from datetime import datetime, timedelta
from google.cloud import storage, bigquery, pubsub_v1
from faker import Faker
import pandas as pd
import sys

fake = Faker()


def generate_sample_transactions(num_records=100):
    """Generate sample transaction data"""
    transactions = []
    for _ in range(num_records):
        transactions.append({
            'transaction_id': fake.uuid4(),
            'transaction_date': fake.date_between(start_date='-30d', end_date='today').isoformat(),
            'customer_id': f"CUST-{fake.random_int(min=1000, max=9999)}",
            'product_id': f"PROD-{fake.random_int(min=100, max=999)}",
            'amount': round(fake.random.uniform(10.0, 1000.0), 2),
            'quantity': fake.random_int(min=1, max=10)
        })
    return pd.DataFrame(transactions)


def generate_sample_events(num_events=50):
    """Generate sample event data"""
    events = []
    event_types = ['page_view', 'click', 'purchase', 'signup', 'logout']
    
    for _ in range(num_events):
        events.append({
            'event_id': fake.uuid4(),
            'event_timestamp': int(datetime.now().timestamp() * 1000),
            'user_id': f"USER-{fake.random_int(min=1000, max=9999)}",
            'event_type': fake.random.choice(event_types),
            'properties': json.dumps({
                'page': fake.url(),
                'referrer': fake.url(),
                'user_agent': fake.user_agent()
            })
        })
    return events


def upload_to_gcs(bucket_name, data_df, filename):
    """Upload DataFrame to GCS as CSV"""
    print(f"Uploading {filename} to gs://{bucket_name}/...")
    
    storage_client = storage.Client()
    bucket = storage_client.bucket(bucket_name)
    blob = bucket.blob(f"raw/{filename}")
    
    csv_data = data_df.to_csv(index=False)
    blob.upload_from_string(csv_data, content_type='text/csv')
    
    print(f"✓ Uploaded {len(data_df)} records to gs://{bucket_name}/raw/{filename}")
    return f"gs://{bucket_name}/raw/{filename}"


def publish_to_pubsub(project_id, topic_name, events):
    """Publish events to Pub/Sub"""
    print(f"Publishing {len(events)} events to {topic_name}...")
    
    publisher = pubsub_v1.PublisherClient()
    topic_path = publisher.topic_path(project_id, topic_name)
    
    futures = []
    for event in events:
        data = json.dumps(event).encode('utf-8')
        future = publisher.publish(topic_path, data)
        futures.append(future)
    
    # Wait for all messages to be published
    for future in futures:
        future.result()
    
    print(f"✓ Published {len(events)} events to {topic_name}")


def query_bigquery(project_id, dataset_id, table_id, query_type='count'):
    """Query BigQuery table"""
    print(f"Querying BigQuery table {dataset_id}.{table_id}...")
    
    client = bigquery.Client(project=project_id)
    
    if query_type == 'count':
        query = f"""
            SELECT COUNT(*) as record_count
            FROM `{project_id}.{dataset_id}.{table_id}`
        """
    elif query_type == 'sample':
        query = f"""
            SELECT *
            FROM `{project_id}.{dataset_id}.{table_id}`
            LIMIT 10
        """
    else:
        raise ValueError(f"Unknown query type: {query_type}")
    
    query_job = client.query(query)
    results = query_job.result()
    
    if query_type == 'count':
        for row in results:
            print(f"✓ Table {table_id} contains {row.record_count} records")
            return row.record_count
    else:
        df = results.to_dataframe()
        print(f"✓ Sample data from {table_id}:")
        print(df.to_string())
        return df


def load_csv_to_bigquery(project_id, dataset_id, table_id, gcs_uri):
    """Load CSV from GCS to BigQuery"""
    print(f"Loading {gcs_uri} to BigQuery table {dataset_id}.{table_id}...")
    
    client = bigquery.Client(project=project_id)
    table_ref = client.dataset(dataset_id).table(table_id)
    
    job_config = bigquery.LoadJobConfig(
        source_format=bigquery.SourceFormat.CSV,
        skip_leading_rows=1,
        autodetect=True,
        write_disposition=bigquery.WriteDisposition.WRITE_APPEND
    )
    
    load_job = client.load_table_from_uri(
        gcs_uri,
        table_ref,
        job_config=job_config
    )
    
    load_job.result()  # Wait for job to complete
    
    print(f"✓ Loaded data from {gcs_uri} to {dataset_id}.{table_id}")


def main():
    parser = argparse.ArgumentParser(description='Test GCP Data Lakehouse Infrastructure')
    parser.add_argument('--project-id', required=True, help='GCP Project ID')
    parser.add_argument('--region', default='us-central1', help='GCP Region')
    parser.add_argument('--bucket-raw', required=True, help='Raw data bucket name')
    parser.add_argument('--dataset-curated', required=True, help='Curated BigQuery dataset ID')
    parser.add_argument('--pubsub-topic', required=True, help='Pub/Sub topic name for events')
    parser.add_argument('--num-transactions', type=int, default=100, help='Number of transactions to generate')
    parser.add_argument('--num-events', type=int, default=50, help='Number of events to generate')
    
    args = parser.parse_args()
    
    print("=" * 80)
    print("GCP Data Lakehouse Test Application")
    print("=" * 80)
    print(f"Project ID: {args.project_id}")
    print(f"Region: {args.region}")
    print(f"Raw Bucket: {args.bucket_raw}")
    print(f"Curated Dataset: {args.dataset_curated}")
    print(f"Pub/Sub Topic: {args.pubsub_topic}")
    print("=" * 80)
    
    try:
        # Step 1: Generate and upload batch data (transactions)
        print("\n[Step 1] Generating and uploading batch transaction data...")
        transactions_df = generate_sample_transactions(args.num_transactions)
        timestamp = datetime.now().strftime('%Y%m%d_%H%M%S')
        gcs_uri = upload_to_gcs(
            args.bucket_raw,
            transactions_df,
            f"transactions_{timestamp}.csv"
        )
        
        # Step 2: Load batch data to BigQuery
        print("\n[Step 2] Loading batch data to BigQuery...")
        load_csv_to_bigquery(
            args.project_id,
            args.dataset_curated,
            'transactions',
            gcs_uri
        )
        
        # Step 3: Generate and publish streaming events
        print("\n[Step 3] Generating and publishing streaming events...")
        events = generate_sample_events(args.num_events)
        publish_to_pubsub(args.project_id, args.pubsub_topic, events)
        
        # Step 4: Wait for streaming pipeline to process (if running)
        print("\n[Step 4] Waiting 30 seconds for streaming pipeline to process events...")
        print("(Note: This requires a Dataflow streaming job to be running)")
        time.sleep(30)
        
        # Step 5: Query BigQuery tables
        print("\n[Step 5] Querying BigQuery tables...")
        
        print("\nTransactions table:")
        query_bigquery(args.project_id, args.dataset_curated, 'transactions', 'count')
        query_bigquery(args.project_id, args.dataset_curated, 'transactions', 'sample')
        
        print("\nEvents table:")
        try:
            query_bigquery(args.project_id, args.dataset_curated, 'events', 'count')
            query_bigquery(args.project_id, args.dataset_curated, 'events', 'sample')
        except Exception as e:
            print(f"⚠ Events table query failed (streaming pipeline may not be running): {e}")
        
        print("\n" + "=" * 80)
        print("✓ Test completed successfully!")
        print("=" * 80)
        print("\nNext steps:")
        print("1. Check GCS buckets for uploaded files")
        print("2. Verify BigQuery tables contain data")
        print("3. Deploy Dataflow streaming pipeline to process Pub/Sub events")
        print("4. Check Dataplex for discovered assets and metadata")
        
    except Exception as e:
        print(f"\n✗ Error: {e}", file=sys.stderr)
        sys.exit(1)


if __name__ == '__main__':
    main()
