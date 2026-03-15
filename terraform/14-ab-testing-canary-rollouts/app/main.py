#!/usr/bin/env python3
"""
A/B Testing & Canary Rollout Test Application

This script tests the A/B testing architecture by:
1. Simulating predictions to multiple model versions
2. Computing metrics for each version
3. Performing statistical significance testing
4. Recording results in BigQuery
"""

import os
import sys
import argparse
import random
import numpy as np
from datetime import datetime
from scipy import stats
from google.cloud import bigquery


def simulate_predictions(model_version, num_requests, base_ctr=0.032, latency_mean=45):
    """Simulate predictions for a model version"""
    print(f"\nSimulating {num_requests} predictions for {model_version}...")
    
    predictions = []
    
    # Model B has slightly better CTR and similar latency
    if model_version == "v2.0":
        ctr = base_ctr * 1.094  # +9.4% improvement
        latency_mean = latency_mean + 3  # Slightly higher latency
    else:
        ctr = base_ctr
    
    for i in range(num_requests):
        # Simulate click (1) or no click (0)
        clicked = 1 if random.random() < ctr else 0
        
        # Simulate latency
        latency = max(10, np.random.normal(latency_mean, 10))
        
        # Simulate error (rare)
        error = random.random() < 0.001
        
        prediction = {
            "timestamp": datetime.utcnow().isoformat(),
            "model_version": model_version,
            "user_id": f"user_{i}",
            "prediction": clicked,
            "latency_ms": latency,
            "error": error
        }
        predictions.append(prediction)
    
    return predictions


def compute_metrics(predictions):
    """Compute metrics from predictions"""
    total = len(predictions)
    clicks = sum(p["prediction"] for p in predictions)
    errors = sum(p["error"] for p in predictions)
    latencies = [p["latency_ms"] for p in predictions]
    
    ctr = clicks / total if total > 0 else 0
    error_rate = errors / total if total > 0 else 0
    latency_p99 = np.percentile(latencies, 99)
    
    return {
        "ctr": ctr,
        "error_rate": error_rate,
        "latency_p99": latency_p99,
        "total_requests": total
    }


def statistical_test(control_predictions, treatment_predictions):
    """Perform statistical significance test"""
    print("\nPerforming statistical significance test...")
    
    # Extract clicks
    control_clicks = [p["prediction"] for p in control_predictions]
    treatment_clicks = [p["prediction"] for p in treatment_predictions]
    
    # Compute CTR
    control_ctr = np.mean(control_clicks)
    treatment_ctr = np.mean(treatment_clicks)
    
    # Two-sample Z-test for proportions
    n1 = len(control_clicks)
    n2 = len(treatment_clicks)
    p1 = control_ctr
    p2 = treatment_ctr
    
    # Pooled proportion
    p_pool = (sum(control_clicks) + sum(treatment_clicks)) / (n1 + n2)
    
    # Standard error
    se = np.sqrt(p_pool * (1 - p_pool) * (1/n1 + 1/n2))
    
    # Z-statistic
    z = (p2 - p1) / se if se > 0 else 0
    
    # P-value (one-tailed test: H1: p2 > p1)
    p_value = 1 - stats.norm.cdf(z)
    
    # Effect size (relative improvement)
    effect_size = ((p2 - p1) / p1 * 100) if p1 > 0 else 0
    
    print(f"  Control CTR: {control_ctr:.4f} (n={n1})")
    print(f"  Treatment CTR: {treatment_ctr:.4f} (n={n2})")
    print(f"  Z-statistic: {z:.4f}")
    print(f"  P-value: {p_value:.4f}")
    print(f"  Effect size: {effect_size:+.2f}%")
    
    # Decision
    if p_value < 0.05:
        decision = "rollout" if effect_size > 0 else "rollback"
        print(f"  Decision: {decision.upper()} (statistically significant)")
    else:
        decision = "continue"
        print(f"  Decision: CONTINUE (not statistically significant)")
    
    return {
        "control_mean": control_ctr,
        "treatment_mean": treatment_ctr,
        "p_value": p_value,
        "effect_size": effect_size,
        "decision": decision
    }


def record_results(project_id, dataset_id, predictions_table, ab_results_table, 
                   predictions, ab_result):
    """Record results in BigQuery"""
    print(f"\nRecording results to BigQuery...")
    
    client = bigquery.Client(project=project_id)
    
    # Insert predictions
    predictions_table_path = f"{project_id}.{dataset_id}.{predictions_table}"
    errors = client.insert_rows_json(predictions_table_path, predictions)
    if errors:
        print(f"Errors inserting predictions: {errors}")
    else:
        print(f"Successfully recorded {len(predictions)} predictions")
    
    # Insert A/B test result
    ab_results_table_path = f"{project_id}.{dataset_id}.{ab_results_table}"
    errors = client.insert_rows_json(ab_results_table_path, [ab_result])
    if errors:
        print(f"Errors inserting A/B result: {errors}")
    else:
        print(f"Successfully recorded A/B test result")


def main():
    parser = argparse.ArgumentParser(description='A/B Testing Test Application')
    parser.add_argument('--project-id', required=True, help='GCP Project ID')
    parser.add_argument('--dataset-id', required=True, help='BigQuery Dataset ID')
    parser.add_argument('--predictions-table', default='predictions', help='Predictions table ID')
    parser.add_argument('--ab-results-table', default='ab_test_results', help='A/B results table ID')
    parser.add_argument('--num-requests', type=int, default=10000, help='Requests per model version')
    
    args = parser.parse_args()
    
    print("=" * 80)
    print("A/B Testing Test Application")
    print("=" * 80)
    
    # Step 1: Simulate Predictions for Control (Model A)
    control_predictions = simulate_predictions("v1.0", args.num_requests)
    control_metrics = compute_metrics(control_predictions)
    print(f"\nControl (v1.0) Metrics:")
    print(f"  CTR: {control_metrics['ctr']:.4f}")
    print(f"  Error Rate: {control_metrics['error_rate']:.4f}")
    print(f"  Latency P99: {control_metrics['latency_p99']:.2f}ms")
    
    # Step 2: Simulate Predictions for Treatment (Model B)
    treatment_predictions = simulate_predictions("v2.0", args.num_requests)
    treatment_metrics = compute_metrics(treatment_predictions)
    print(f"\nTreatment (v2.0) Metrics:")
    print(f"  CTR: {treatment_metrics['ctr']:.4f}")
    print(f"  Error Rate: {treatment_metrics['error_rate']:.4f}")
    print(f"  Latency P99: {treatment_metrics['latency_p99']:.2f}ms")
    
    # Step 3: Statistical Test
    test_result = statistical_test(control_predictions, treatment_predictions)
    
    # Step 4: Record Results
    all_predictions = control_predictions + treatment_predictions
    ab_result = {
        "test_id": f"test_{datetime.utcnow().strftime('%Y%m%d_%H%M%S')}",
        "start_time": datetime.utcnow().isoformat(),
        "end_time": datetime.utcnow().isoformat(),
        "control_version": "v1.0",
        "treatment_version": "v2.0",
        "metric_name": "ctr",
        "control_mean": test_result["control_mean"],
        "treatment_mean": test_result["treatment_mean"],
        "p_value": test_result["p_value"],
        "effect_size": test_result["effect_size"],
        "decision": test_result["decision"]
    }
    
    record_results(
        args.project_id,
        args.dataset_id,
        args.predictions_table,
        args.ab_results_table,
        all_predictions,
        ab_result
    )
    
    print("\n" + "=" * 80)
    print(f"Decision: {test_result['decision'].upper()}")
    print("=" * 80)
    
    sys.exit(0 if test_result["decision"] == "rollout" else 1)


if __name__ == '__main__':
    main()
