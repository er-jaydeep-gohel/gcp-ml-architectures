#!/usr/bin/env python3
"""
Batch Inference Test Application

This script demonstrates the batch inference architecture by:
1. Generating synthetic transaction data
2. Loading data into BigQuery
3. Triggering a batch prediction job
4. Monitoring job status
5. Validating results
"""

import os
import sys
import time
import argparse
from datetime import datetime, timedelta
import random
from google.cloud import bigquery
from google.cloud import storage
from google.cloud import aiplatform
from google.api_core import exceptions
import pandas as pd


def generate_synthetic_data(num_records=1000):
    """Generate synthetic transaction data"""
    print(f"Generating {num_records} synthetic transaction records...")
    
    data = []
    for i in range(num_records):
        record = {
            'user_id': f'user_{random.randint(1, 10000)}',
            'transaction_amount': round(random.uniform(1.0, 5000.0), 2),
            'merchant_category': random.choice(['retail', 'food', 'travel', 'entertainment', 'utilities']),
            'transaction_time': (datetime.now() - timedelta(days=random.randint(0, 30))).isoformat(),
            'created_at': datetime.now().isoformat()
        }
        data.append(record)
    
    df = pd.DataFrame(data)
    print(f"Generated {len(df)} records")
    return df


def load_data_to_bigquery(project_id, dataset_id, table_id, dataframe):
    """Load data into BigQuery table"""
    print(f"Loading data to BigQuery: {project_id}.{dataset_id}.{table_id}")
    
    client = bigquery.Client(project=project_id)
    table_ref = f"{project_id}.{dataset_id}.{table_id}"
    
    job_config = bigquery.LoadJobConfig(
        write_disposition=bigquery.WriteDisposition.WRITE_TRUNCATE,
        schema=[
            bigquery.SchemaField("user_id", "STRING", mode="REQUIRED"),
            bigquery.SchemaField("transaction_amount", "FLOAT64", mode="REQUIRED"),
            bigquery.SchemaField("merchant_category", "STRING", mode="NULLABLE"),
            bigquery.SchemaField("transaction_time", "TIMESTAMP", mode="REQUIRED"),
            bigquery.SchemaField("created_at", "TIMESTAMP", mode="REQUIRED"),
        ]
    )
    
    job = client.load_table_from_dataframe(dataframe, table_ref, job_config=job_config)
    job.result()
    
    print(f"Loaded {job.output_rows} rows to {table_ref}")
    return table_ref


def trigger_batch_job(function_url, model_resource_name):
    """Trigger batch prediction job via Cloud Function"""
    import requests
    
    print(f"Triggering batch job via Cloud Function: {function_url}")
    
    payload = {
        'model_resource_name': model_resource_name,
        'job_display_name': f'test-batch-job-{datetime.now().strftime("%Y%m%d-%H%M%S")}'
    }
    
    response = requests.post(function_url, json=payload)
    
    if response.status_code == 200:
        result = response.json()
        print(f"Batch job submitted successfully:")
        print(f"  Job ID: {result['job_id']}")
        print(f"  Job Name: {result['job_display_name']}")
        return result['job_id']
    else:
        print(f"Failed to submit batch job: {response.status_code}")
        print(response.text)
        return None


def monitor_batch_job(project_id, region, job_id, timeout_minutes=60):
    """Monitor batch prediction job status"""
    print(f"Monitoring batch job: {job_id}")
    
    aiplatform.init(project=project_id, location=region)
    
    start_time = time.time()
    timeout_seconds = timeout_minutes * 60
    
    while True:
        try:
            job = aiplatform.BatchPredictionJob.get(job_id)
            state = job.state.name
            
            print(f"Job state: {state}")
            
            if state == 'JOB_STATE_SUCCEEDED':
                print("Batch job completed successfully!")
                return True
            elif state in ['JOB_STATE_FAILED', 'JOB_STATE_CANCELLED']:
                print(f"Batch job failed with state: {state}")
                print(f"Error: {job.error}")
                return False
            
            if time.time() - start_time > timeout_seconds:
                print(f"Timeout: Job did not complete within {timeout_minutes} minutes")
                return False
            
            time.sleep(30)
            
        except Exception as e:
            print(f"Error monitoring job: {e}")
            return False


def validate_results(project_id, output_dataset, output_table):
    """Validate batch prediction results"""
    print(f"Validating results in {project_id}.{output_dataset}.{output_table}")
    
    client = bigquery.Client(project=project_id)
    
    query = f"""
    SELECT 
        COUNT(*) as total_predictions,
        AVG(fraud_probability) as avg_fraud_prob,
        MIN(fraud_probability) as min_fraud_prob,
        MAX(fraud_probability) as max_fraud_prob,
        COUNT(DISTINCT model_version) as model_versions
    FROM `{project_id}.{output_dataset}.{output_table}`
    """
    
    try:
        results = client.query(query).result()
        
        for row in results:
            print("\nResults Summary:")
            print(f"  Total Predictions: {row.total_predictions}")
            print(f"  Avg Fraud Probability: {row.avg_fraud_prob:.4f}")
            print(f"  Min Fraud Probability: {row.min_fraud_prob:.4f}")
            print(f"  Max Fraud Probability: {row.max_fraud_prob:.4f}")
            print(f"  Model Versions: {row.model_versions}")
        
        return True
    except Exception as e:
        print(f"Error validating results: {e}")
        return False


def main():
    parser = argparse.ArgumentParser(description='Batch Inference Test Application')
    parser.add_argument('--project-id', required=True, help='GCP Project ID')
    parser.add_argument('--region', default='us-central1', help='GCP Region')
    parser.add_argument('--input-dataset', required=True, help='BigQuery input dataset')
    parser.add_argument('--input-table', required=True, help='BigQuery input table')
    parser.add_argument('--output-dataset', required=True, help='BigQuery output dataset')
    parser.add_argument('--output-table', required=True, help='BigQuery output table')
    parser.add_argument('--function-url', required=True, help='Cloud Function URL')
    parser.add_argument('--model-resource-name', required=True, help='Vertex AI Model resource name')
    parser.add_argument('--num-records', type=int, default=1000, help='Number of synthetic records')
    
    args = parser.parse_args()
    
    print("=" * 80)
    print("Batch Inference Test Application")
    print("=" * 80)
    
    # Step 1: Generate synthetic data
    df = generate_synthetic_data(args.num_records)
    
    # Step 2: Load data to BigQuery
    load_data_to_bigquery(args.project_id, args.input_dataset, args.input_table, df)
    
    # Step 3: Trigger batch job
    job_id = trigger_batch_job(args.function_url, args.model_resource_name)
    
    if not job_id:
        print("Failed to trigger batch job")
        sys.exit(1)
    
    # Step 4: Monitor job
    success = monitor_batch_job(args.project_id, args.region, job_id)
    
    if not success:
        print("Batch job did not complete successfully")
        sys.exit(1)
    
    # Step 5: Validate results
    validate_results(args.project_id, args.output_dataset, args.output_table)
    
    print("\n" + "=" * 80)
    print("Test completed successfully!")
    print("=" * 80)


if __name__ == '__main__':
    main()
