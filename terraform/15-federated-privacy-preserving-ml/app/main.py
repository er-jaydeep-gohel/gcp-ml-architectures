#!/usr/bin/env python3
"""
Federated Learning Simulation Test Application

This script simulates federated learning by:
1. Initializing a global model
2. Simulating local training on multiple devices
3. Aggregating gradients with differential privacy
4. Recording metrics in BigQuery
"""

import os
import sys
import argparse
import numpy as np
from datetime import datetime
from google.cloud import storage
from google.cloud import bigquery


def initialize_global_model(bucket_name, model_size=1000):
    """Initialize and upload global model"""
    print(f"Initializing global model (size: {model_size})...")
    
    # Simulate model weights
    global_model = np.random.randn(model_size)
    
    # Upload to GCS
    client = storage.Client()
    bucket = client.bucket(bucket_name)
    blob = bucket.blob("global_model_round_0.npy")
    
    # In production, you would save the actual model
    # For simulation, we just track the model URI
    model_uri = f"gs://{bucket_name}/global_model_round_0.npy"
    
    print(f"Global model initialized: {model_uri}")
    return global_model, model_uri


def simulate_device_training(device_id, global_model, num_samples=1000):
    """Simulate local training on a device"""
    # Simulate local data
    local_data = np.random.randn(num_samples, len(global_model))
    local_labels = np.random.randint(0, 2, num_samples)
    
    # Simulate training (compute gradient)
    # In reality, this would be actual model training
    gradient = np.random.randn(len(global_model)) * 0.01
    
    # Compute local metrics
    local_loss = np.random.uniform(0.3, 0.7)
    local_accuracy = np.random.uniform(0.6, 0.9)
    training_time = np.random.uniform(10, 30)
    
    return {
        "device_id": device_id,
        "gradient": gradient,
        "local_loss": local_loss,
        "local_accuracy": local_accuracy,
        "training_time_seconds": training_time,
        "num_samples": num_samples
    }


def aggregate_gradients_with_dp(gradients, epsilon=1.0):
    """Aggregate gradients with differential privacy"""
    print(f"\nAggregating {len(gradients)} gradients with DP (epsilon={epsilon})...")
    
    # Compute average gradient
    avg_gradient = np.mean(gradients, axis=0)
    
    # Add Gaussian noise for differential privacy
    # Noise scale: sensitivity / epsilon
    sensitivity = 1.0  # Simplified
    noise_scale = sensitivity / epsilon
    noise = np.random.normal(0, noise_scale, len(avg_gradient))
    
    noisy_gradient = avg_gradient + noise
    
    print(f"  Average gradient norm: {np.linalg.norm(avg_gradient):.4f}")
    print(f"  Noise norm: {np.linalg.norm(noise):.4f}")
    print(f"  Noisy gradient norm: {np.linalg.norm(noisy_gradient):.4f}")
    
    return noisy_gradient


def record_metrics(project_id, dataset_id, round_id, device_results, global_loss, global_accuracy, epsilon):
    """Record training metrics in BigQuery"""
    print(f"\nRecording metrics to BigQuery...")
    
    client = bigquery.Client(project=project_id)
    
    # Record training round
    round_data = {
        "round_id": round_id,
        "start_time": datetime.utcnow().isoformat(),
        "end_time": datetime.utcnow().isoformat(),
        "devices_selected": len(device_results),
        "devices_completed": len(device_results),
        "global_loss": global_loss,
        "global_accuracy": global_accuracy,
        "privacy_epsilon": epsilon
    }
    
    rounds_table = f"{project_id}.{dataset_id}.training_rounds"
    errors = client.insert_rows_json(rounds_table, [round_data])
    if errors:
        print(f"Errors inserting round data: {errors}")
    else:
        print(f"Successfully recorded round {round_id}")
    
    # Record device metrics
    device_metrics = []
    for result in device_results:
        metric = {
            "timestamp": datetime.utcnow().isoformat(),
            "round_id": round_id,
            "device_id": result["device_id"],
            "local_loss": result["local_loss"],
            "local_accuracy": result["local_accuracy"],
            "training_time_seconds": result["training_time_seconds"],
            "num_samples": result["num_samples"]
        }
        device_metrics.append(metric)
    
    metrics_table = f"{project_id}.{dataset_id}.device_metrics"
    errors = client.insert_rows_json(metrics_table, device_metrics)
    if errors:
        print(f"Errors inserting device metrics: {errors}")
    else:
        print(f"Successfully recorded {len(device_metrics)} device metrics")


def main():
    parser = argparse.ArgumentParser(description='Federated Learning Simulation')
    parser.add_argument('--project-id', required=True, help='GCP Project ID')
    parser.add_argument('--models-bucket', required=True, help='Global models bucket name')
    parser.add_argument('--dataset-id', required=True, help='BigQuery Dataset ID')
    parser.add_argument('--num-devices', type=int, default=100, help='Number of devices per round')
    parser.add_argument('--num-rounds', type=int, default=5, help='Number of training rounds')
    parser.add_argument('--epsilon', type=float, default=1.0, help='Differential privacy epsilon')
    
    args = parser.parse_args()
    
    print("=" * 80)
    print("Federated Learning Simulation")
    print("=" * 80)
    
    # Step 1: Initialize Global Model
    global_model, model_uri = initialize_global_model(args.models_bucket)
    
    # Step 2: Federated Training Rounds
    for round_id in range(args.num_rounds):
        print(f"\n{'=' * 80}")
        print(f"Training Round {round_id + 1}/{args.num_rounds}")
        print(f"{'=' * 80}")
        
        # Simulate device selection and training
        device_results = []
        gradients = []
        
        for device_id in range(args.num_devices):
            result = simulate_device_training(f"device_{device_id}", global_model)
            device_results.append(result)
            gradients.append(result["gradient"])
            
            if device_id < 3:  # Print first 3 devices
                print(f"  Device {device_id}: loss={result['local_loss']:.4f}, "
                      f"accuracy={result['local_accuracy']:.4f}")
        
        # Step 3: Aggregate with Differential Privacy
        aggregated_gradient = aggregate_gradients_with_dp(gradients, args.epsilon)
        
        # Step 4: Update Global Model
        learning_rate = 0.01
        global_model = global_model - learning_rate * aggregated_gradient
        
        # Compute global metrics (simulated)
        global_loss = np.mean([r["local_loss"] for r in device_results])
        global_accuracy = np.mean([r["local_accuracy"] for r in device_results])
        
        print(f"\n  Global Loss: {global_loss:.4f}")
        print(f"  Global Accuracy: {global_accuracy:.4f}")
        
        # Step 5: Record Metrics
        record_metrics(
            args.project_id,
            args.dataset_id,
            round_id + 1,
            device_results,
            global_loss,
            global_accuracy,
            args.epsilon
        )
    
    print("\n" + "=" * 80)
    print(f"Federated Learning Complete ({args.num_rounds} rounds)")
    print(f"Final Global Loss: {global_loss:.4f}")
    print(f"Final Global Accuracy: {global_accuracy:.4f}")
    print(f"Privacy Budget Used: ε = {args.epsilon * args.num_rounds:.2f}")
    print("=" * 80)
    
    sys.exit(0)


if __name__ == '__main__':
    main()
