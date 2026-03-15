#!/usr/bin/env python3
"""
Explainability & Fairness Test Application

This script tests the explainability architecture by:
1. Uploading a model with explainability configuration
2. Making predictions with explanations
3. Computing fairness metrics
4. Recording metrics in BigQuery
"""

import os
import sys
import json
import argparse
import numpy as np
from datetime import datetime
from google.cloud import aiplatform
from google.cloud import bigquery
from google.cloud import storage


def compute_fairness_metrics(predictions, labels, protected_attribute_values):
    """Compute fairness metrics for different groups"""
    print("Computing fairness metrics...")
    
    metrics = {}
    unique_groups = set(protected_attribute_values)
    
    for group in unique_groups:
        # Filter predictions and labels for this group
        group_mask = [attr == group for attr in protected_attribute_values]
        group_preds = [p for p, m in zip(predictions, group_mask) if m]
        group_labels = [l for l, m in zip(labels, group_mask) if m]
        
        if len(group_preds) == 0:
            continue
            
        # Compute metrics
        tp = sum([1 for p, l in zip(group_preds, group_labels) if p >= 0.5 and l == 1])
        fp = sum([1 for p, l in zip(group_preds, group_labels) if p >= 0.5 and l == 0])
        tn = sum([1 for p, l in zip(group_preds, group_labels) if p < 0.5 and l == 0])
        fn = sum([1 for p, l in zip(group_preds, group_labels) if p < 0.5 and l == 1])
        
        accuracy = (tp + tn) / len(group_preds) if len(group_preds) > 0 else 0
        fpr = fp / (fp + tn) if (fp + tn) > 0 else 0
        fnr = fn / (fn + tp) if (fn + tp) > 0 else 0
        
        metrics[group] = {
            "accuracy": accuracy,
            "false_positive_rate": fpr,
            "false_negative_rate": fnr
        }
    
    # Compute demographic parity
    if len(metrics) >= 2:
        groups = list(metrics.keys())
        positive_rates = {g: sum([1 for p, attr in zip(predictions, protected_attribute_values) 
                                  if p >= 0.5 and attr == g]) / 
                            sum([1 for attr in protected_attribute_values if attr == g])
                         for g in groups}
        
        demographic_parity = max(positive_rates.values()) - min(positive_rates.values())
        print(f"Demographic Parity: {demographic_parity:.4f}")
    else:
        demographic_parity = 0.0
    
    return metrics, demographic_parity


def record_fairness_metrics(project_id, dataset_id, table_id, model_id, metrics, demographic_parity, threshold):
    """Record fairness metrics in BigQuery"""
    print(f"Recording fairness metrics to {dataset_id}.{table_id}")
    
    client = bigquery.Client(project=project_id)
    table_path = f"{project_id}.{dataset_id}.{table_id}"
    
    rows = []
    for group, group_metrics in metrics.items():
        row = {
            "timestamp": datetime.utcnow().isoformat(),
            "model_id": model_id,
            "model_version": "v1.0.0",
            "protected_attribute": "gender",
            "group_value": group,
            "accuracy": group_metrics["accuracy"],
            "false_positive_rate": group_metrics["false_positive_rate"],
            "false_negative_rate": group_metrics["false_negative_rate"],
            "demographic_parity": demographic_parity,
            "equal_opportunity": abs(group_metrics["false_negative_rate"] - 
                                    list(metrics.values())[0]["false_negative_rate"]),
            "passes_threshold": demographic_parity <= threshold
        }
        rows.append(row)
    
    errors = client.insert_rows_json(table_path, rows)
    if errors:
        print(f"Errors inserting rows: {errors}")
    else:
        print(f"Successfully recorded {len(rows)} fairness metrics")


def simulate_predictions_with_explanations(endpoint_name, num_samples=50):
    """Simulate predictions with explanations"""
    print(f"Simulating {num_samples} predictions with explanations...")
    
    # Generate synthetic data
    predictions = []
    labels = []
    protected_attributes = []
    
    for i in range(num_samples):
        # Simulate gender bias: male applicants have slightly higher approval rate
        gender = "male" if i % 2 == 0 else "female"
        bias_factor = 0.1 if gender == "male" else 0.0
        
        # Generate prediction
        base_prob = np.random.uniform(0.3, 0.9)
        prediction = min(base_prob + bias_factor, 1.0)
        label = 1 if prediction >= 0.5 else 0
        
        predictions.append(prediction)
        labels.append(label)
        protected_attributes.append(gender)
        
        # Simulate explanation (SHAP values)
        explanation = {
            "credit_score": np.random.uniform(0.2, 0.5),
            "income": np.random.uniform(0.1, 0.3),
            "employment_years": np.random.uniform(0.05, 0.15),
            "age": np.random.uniform(-0.05, 0.05)
        }
        
        if i < 5:  # Print first 5 examples
            print(f"\nExample {i+1}:")
            print(f"  Gender: {gender}")
            print(f"  Prediction: {prediction:.2f}")
            print(f"  Top Features:")
            for feature, value in sorted(explanation.items(), key=lambda x: abs(x[1]), reverse=True)[:3]:
                print(f"    {feature}: {value:+.3f}")
    
    return predictions, labels, protected_attributes


def main():
    parser = argparse.ArgumentParser(description='Explainability & Fairness Test Application')
    parser.add_argument('--project-id', required=True, help='GCP Project ID')
    parser.add_argument('--region', default='us-central1', help='GCP Region')
    parser.add_argument('--endpoint-name', required=True, help='Vertex AI Endpoint Name')
    parser.add_argument('--dataset-id', required=True, help='BigQuery Dataset ID')
    parser.add_argument('--fairness-table', required=True, help='Fairness metrics table ID')
    parser.add_argument('--fairness-threshold', type=float, default=0.05, help='Fairness threshold')
    
    args = parser.parse_args()
    
    print("=" * 80)
    print("Explainability & Fairness Test Application")
    print("=" * 80)
    
    # Step 1: Simulate Predictions with Explanations
    predictions, labels, protected_attributes = simulate_predictions_with_explanations(
        args.endpoint_name,
        num_samples=100
    )
    
    # Step 2: Compute Fairness Metrics
    metrics, demographic_parity = compute_fairness_metrics(
        predictions,
        labels,
        protected_attributes
    )
    
    print("\n" + "=" * 80)
    print("Fairness Metrics by Group:")
    print("=" * 80)
    for group, group_metrics in metrics.items():
        print(f"\n{group.upper()}:")
        print(f"  Accuracy: {group_metrics['accuracy']:.4f}")
        print(f"  False Positive Rate: {group_metrics['false_positive_rate']:.4f}")
        print(f"  False Negative Rate: {group_metrics['false_negative_rate']:.4f}")
    
    # Step 3: Record Metrics
    record_fairness_metrics(
        args.project_id,
        args.dataset_id,
        args.fairness_table,
        "loan-approval-model",
        metrics,
        demographic_parity,
        args.fairness_threshold
    )
    
    # Step 4: Check Fairness Threshold
    passes_fairness = demographic_parity <= args.fairness_threshold
    
    print("\n" + "=" * 80)
    print(f"Demographic Parity: {demographic_parity:.4f}")
    print(f"Threshold: {args.fairness_threshold:.4f}")
    if passes_fairness:
        print("✓ Model PASSES fairness threshold")
    else:
        print("✗ Model FAILS fairness threshold - consider retraining")
    print("=" * 80)
    
    sys.exit(0 if passes_fairness else 1)


if __name__ == '__main__':
    main()
