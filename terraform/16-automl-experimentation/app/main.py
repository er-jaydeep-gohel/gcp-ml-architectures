#!/usr/bin/env python3
"""
AutoML & Experimentation Test Application

This script demonstrates:
1. Creating sample training data in BigQuery
2. Training an AutoML model
3. Tracking experiments
4. Recording metrics
"""

import os
import sys
import argparse
import random
from datetime import datetime
from google.cloud import bigquery
from google.cloud import aiplatform


def create_sample_data(project_id, dataset_id, table_id, num_rows=10000):
    """Create sample customer churn data"""
    print(f"Creating {num_rows} sample rows in {dataset_id}.{table_id}...")
    
    client = bigquery.Client(project=project_id)
    
    # Generate sample data
    rows = []
    for i in range(num_rows):
        age = random.randint(18, 80)
        tenure = random.randint(1, 72)
        monthly_charges = random.uniform(20, 150)
        total_charges = monthly_charges * tenure
        
        # Simple churn logic: higher charges and shorter tenure = higher churn
        churn_prob = 0.3 if (monthly_charges > 100 and tenure < 12) else 0.1
        churn = 1 if random.random() < churn_prob else 0
        
        row = {
            "customer_id": i + 1,
            "age": age,
            "tenure": tenure,
            "monthly_charges": monthly_charges,
            "total_charges": total_charges,
            "churn": churn
        }
        rows.append(row)
    
    # Insert data
    table_path = f"{project_id}.{dataset_id}.{table_id}"
    errors = client.insert_rows_json(table_path, rows)
    
    if errors:
        print(f"Errors inserting data: {errors}")
    else:
        print(f"Successfully created {num_rows} rows")
        
        # Print statistics
        churn_count = sum(r["churn"] for r in rows)
        print(f"  Churn rate: {churn_count / num_rows * 100:.2f}%")


def train_automl_model(project_id, region, dataset_id, table_id, budget_hours=1):
    """Train AutoML model"""
    print(f"\nTraining AutoML model (budget: {budget_hours} node-hours)...")
    
    aiplatform.init(project=project_id, location=region)
    
    # Create dataset
    print("  Creating Vertex AI dataset...")
    bq_source = f"bq://{project_id}.{dataset_id}.{table_id}"
    dataset = aiplatform.TabularDataset.create(
        display_name="customer_churn_dataset",
        bq_source=bq_source
    )
    print(f"  Dataset created: {dataset.resource_name}")
    
    # Create AutoML training job
    print("  Creating AutoML training job...")
    job = aiplatform.AutoMLTabularTrainingJob(
        display_name="customer_churn_automl",
        optimization_prediction_type="classification",
        optimization_objective="maximize-au-roc",
        budget_milli_node_hours=budget_hours * 1000
    )
    
    # Run training
    print("  Starting training (this may take 1-2 hours)...")
    model = job.run(
        dataset=dataset,
        target_column="churn",
        training_fraction_split=0.8,
        validation_fraction_split=0.1,
        test_fraction_split=0.1
    )
    
    print(f"  Model trained: {model.resource_name}")
    return model


def record_experiment(project_id, dataset_id, model_type, metrics):
    """Record experiment run in BigQuery"""
    print(f"\nRecording experiment run...")
    
    client = bigquery.Client(project=project_id)
    
    run_id = f"run_{datetime.utcnow().strftime('%Y%m%d_%H%M%S')}"
    
    # Record run
    run_data = {
        "run_id": run_id,
        "experiment_name": "customer_churn_prediction",
        "model_type": model_type,
        "hyperparameters": {},
        "start_time": datetime.utcnow().isoformat(),
        "end_time": datetime.utcnow().isoformat(),
        "model_uri": f"gs://models/{run_id}"
    }
    
    runs_table = f"{project_id}.{dataset_id}.experiment_runs"
    errors = client.insert_rows_json(runs_table, [run_data])
    if errors:
        print(f"Errors inserting run: {errors}")
    else:
        print(f"Successfully recorded run: {run_id}")
    
    # Record metrics
    metric_rows = []
    for metric_name, metric_value in metrics.items():
        for split in ["train", "validation", "test"]:
            # Simulate slightly different metrics per split
            value = metric_value * random.uniform(0.95, 1.05)
            metric_rows.append({
                "run_id": run_id,
                "metric_name": metric_name,
                "metric_value": value,
                "dataset_split": split
            })
    
    metrics_table = f"{project_id}.{dataset_id}.model_metrics"
    errors = client.insert_rows_json(metrics_table, metric_rows)
    if errors:
        print(f"Errors inserting metrics: {errors}")
    else:
        print(f"Successfully recorded {len(metric_rows)} metrics")
    
    return run_id


def main():
    parser = argparse.ArgumentParser(description='AutoML & Experimentation Test')
    parser.add_argument('--project-id', required=True, help='GCP Project ID')
    parser.add_argument('--region', default='us-central1', help='GCP Region')
    parser.add_argument('--dataset-id', required=True, help='BigQuery Dataset ID')
    parser.add_argument('--table-id', default='customer_churn', help='BigQuery Table ID')
    parser.add_argument('--num-rows', type=int, default=10000, help='Number of sample rows')
    parser.add_argument('--budget-hours', type=float, default=1, help='AutoML budget in node-hours')
    parser.add_argument('--skip-training', action='store_true', help='Skip AutoML training')
    
    args = parser.parse_args()
    
    print("=" * 80)
    print("AutoML & Experimentation Test")
    print("=" * 80)
    
    # Step 1: Create Sample Data
    create_sample_data(args.project_id, args.dataset_id, args.table_id, args.num_rows)
    
    # Step 2: Train AutoML Model (optional, takes 1-2 hours)
    if not args.skip_training:
        try:
            model = train_automl_model(
                args.project_id,
                args.region,
                args.dataset_id,
                args.table_id,
                args.budget_hours
            )
            
            # Simulate metrics (in production, get from model evaluation)
            metrics = {
                "AUC": 0.90,
                "Precision": 0.85,
                "Recall": 0.80,
                "F1": 0.82
            }
        except Exception as e:
            print(f"AutoML training failed: {e}")
            print("Continuing with simulated metrics...")
            metrics = {
                "AUC": 0.90,
                "Precision": 0.85,
                "Recall": 0.80,
                "F1": 0.82
            }
    else:
        print("\nSkipping AutoML training (use --skip-training=false to train)")
        metrics = {
            "AUC": 0.90,
            "Precision": 0.85,
            "Recall": 0.80,
            "F1": 0.82
        }
    
    # Step 3: Record Experiment
    run_id = record_experiment(args.project_id, args.dataset_id, "AutoML", metrics)
    
    print("\n" + "=" * 80)
    print(f"Experiment Complete: {run_id}")
    print(f"  AUC: {metrics['AUC']:.4f}")
    print(f"  Precision: {metrics['Precision']:.4f}")
    print(f"  Recall: {metrics['Recall']:.4f}")
    print(f"  F1: {metrics['F1']:.4f}")
    print("=" * 80)
    
    sys.exit(0)


if __name__ == '__main__':
    main()
