#!/usr/bin/env python3
"""
Cost-Optimized ML Test Application

This script demonstrates:
1. Training with Spot VMs and checkpointing
2. Recording cost metrics
3. Model compression simulation
"""

import os
import sys
import argparse
import random
import time
from datetime import datetime
from google.cloud import bigquery


def simulate_spot_training(project_id, dataset_id, model_name, use_spot=True):
    """Simulate training with Spot VMs"""
    print(f"\nSimulating training for {model_name}...")
    print(f"  VM Type: {'Spot' if use_spot else 'On-Demand'}")
    
    client = bigquery.Client(project=project_id)
    
    # Simulate training for 10 epochs
    epochs = 10
    on_demand_cost_per_hour = 0.50
    spot_cost_per_hour = 0.15
    hours_per_epoch = 1
    
    for epoch in range(epochs):
        # Simulate preemption (20% chance per epoch for spot VMs)
        if use_spot and random.random() < 0.2:
            print(f"  Epoch {epoch + 1}: PREEMPTED! Resuming from checkpoint...")
            time.sleep(0.1)  # Simulate checkpoint restore
        
        # Simulate training metrics
        train_loss = 1.0 / (epoch + 1) + random.uniform(-0.1, 0.1)
        val_loss = 1.0 / (epoch + 1) + random.uniform(-0.05, 0.15)
        train_accuracy = min(0.95, 0.5 + (epoch * 0.05) + random.uniform(-0.02, 0.02))
        val_accuracy = min(0.93, 0.5 + (epoch * 0.045) + random.uniform(-0.02, 0.02))
        
        # Record metrics
        metric_data = {
            "timestamp": datetime.utcnow().isoformat(),
            "model_name": model_name,
            "experiment_id": f"exp_{datetime.utcnow().strftime('%Y%m%d_%H%M%S')}",
            "epoch": epoch + 1,
            "train_loss": train_loss,
            "val_loss": val_loss,
            "train_accuracy": train_accuracy,
            "val_accuracy": val_accuracy,
            "vm_type": "spot" if use_spot else "on-demand"
        }
        
        metrics_table = f"{project_id}.{dataset_id}.training_metrics"
        errors = client.insert_rows_json(metrics_table, [metric_data])
        if errors:
            print(f"Errors inserting metrics: {errors}")
        
        print(f"  Epoch {epoch + 1}: train_loss={train_loss:.4f}, val_loss={val_loss:.4f}, "
              f"train_acc={train_accuracy:.4f}, val_acc={val_accuracy:.4f}")
    
    # Calculate total cost
    total_hours = epochs * hours_per_epoch
    if use_spot:
        cost = total_hours * spot_cost_per_hour
        savings = total_hours * (on_demand_cost_per_hour - spot_cost_per_hour)
    else:
        cost = total_hours * on_demand_cost_per_hour
        savings = 0
    
    print(f"\n  Training Complete:")
    print(f"    Total Hours: {total_hours}")
    print(f"    Cost: ${cost:.2f}")
    if use_spot:
        print(f"    Savings vs On-Demand: ${savings:.2f} ({savings / (total_hours * on_demand_cost_per_hour) * 100:.0f}%)")
    
    return cost, savings


def record_cost_metrics(project_id, dataset_id, model_name, cost, vm_type):
    """Record cost metrics to BigQuery"""
    print(f"\nRecording cost metrics...")
    
    client = bigquery.Client(project=project_id)
    
    cost_data = {
        "timestamp": datetime.utcnow().isoformat(),
        "resource_type": "training",
        "resource_name": f"training_job_{model_name}",
        "team": "ml-platform",
        "model_name": model_name,
        "cost_usd": cost,
        "vm_type": vm_type
    }
    
    costs_table = f"{project_id}.{dataset_id}.resource_costs"
    errors = client.insert_rows_json(costs_table, [cost_data])
    if errors:
        print(f"Errors inserting costs: {errors}")
    else:
        print(f"Successfully recorded cost: ${cost:.2f}")


def simulate_model_compression(original_size_mb=1000):
    """Simulate model compression"""
    print(f"\nSimulating Model Compression...")
    print(f"  Original Model Size: {original_size_mb} MB")
    
    # Quantization: FP32 -> INT8 (4x smaller)
    quantized_size = original_size_mb / 4
    print(f"  After Quantization (FP32 -> INT8): {quantized_size} MB (4x smaller)")
    
    # Pruning: Remove 50% of weights (2x smaller)
    pruned_size = quantized_size / 2
    print(f"  After Pruning (50% weights): {pruned_size} MB (2x smaller)")
    
    # Knowledge Distillation: 10x smaller
    distilled_size = original_size_mb / 10
    print(f"  After Knowledge Distillation: {distilled_size} MB (10x smaller)")
    
    # Cost impact
    original_serving_cost = 500  # $500/month for 4 nodes
    compressed_serving_cost = 50  # $50/month for 1 node
    savings = original_serving_cost - compressed_serving_cost
    
    print(f"\n  Serving Cost Impact:")
    print(f"    Original Model: ${original_serving_cost}/month")
    print(f"    Compressed Model: ${compressed_serving_cost}/month")
    print(f"    Savings: ${savings}/month ({savings / original_serving_cost * 100:.0f}%)")
    
    return compressed_serving_cost


def main():
    parser = argparse.ArgumentParser(description='Cost-Optimized ML Test')
    parser.add_argument('--project-id', required=True, help='GCP Project ID')
    parser.add_argument('--dataset-id', required=True, help='BigQuery Dataset ID')
    parser.add_argument('--model-name', default='test_model', help='Model name')
    parser.add_argument('--use-spot', action='store_true', default=True, help='Use Spot VMs')
    
    args = parser.parse_args()
    
    print("=" * 80)
    print("Cost-Optimized ML Test")
    print("=" * 80)
    
    # Step 1: Simulate Spot VM Training
    training_cost, spot_savings = simulate_spot_training(
        args.project_id,
        args.dataset_id,
        args.model_name,
        args.use_spot
    )
    
    # Step 2: Record Cost Metrics
    record_cost_metrics(
        args.project_id,
        args.dataset_id,
        args.model_name,
        training_cost,
        "spot" if args.use_spot else "on-demand"
    )
    
    # Step 3: Simulate Model Compression
    serving_cost = simulate_model_compression()
    
    # Step 4: Calculate Total Savings
    total_monthly_cost = training_cost + serving_cost
    total_savings = spot_savings + (500 - serving_cost)
    
    print("\n" + "=" * 80)
    print("Cost Optimization Summary")
    print("=" * 80)
    print(f"Training Cost: ${training_cost:.2f}")
    print(f"Serving Cost: ${serving_cost:.2f}/month")
    print(f"Total Monthly Cost: ${total_monthly_cost:.2f}")
    print(f"\nTotal Savings: ${total_savings:.2f}/month")
    print(f"Savings Percentage: {total_savings / (training_cost + 500) * 100:.0f}%")
    print("=" * 80)
    
    sys.exit(0)


if __name__ == '__main__':
    main()
