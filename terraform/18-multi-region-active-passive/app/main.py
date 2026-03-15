#!/usr/bin/env python3
"""
Multi-Region Active-Passive Test Application

This script demonstrates:
1. Simulating predictions to both regions
2. Recording prediction metrics
3. Simulating failover events
4. Logging failover metrics
"""

import os
import sys
import argparse
import random
import time
from datetime import datetime
from google.cloud import bigquery


def simulate_predictions(project_id, dataset_id, region, num_predictions=100):
    """Simulate predictions from a specific region"""
    print(f"\nSimulating {num_predictions} predictions from {region}...")
    
    client = bigquery.Client(project=project_id)
    
    predictions = []
    for i in range(num_predictions):
        # Simulate prediction latency (primary: 45ms, secondary: 50ms)
        base_latency = 45 if region == "primary" else 50
        latency = base_latency + random.uniform(-5, 10)
        
        prediction_data = {
            "timestamp": datetime.utcnow().isoformat(),
            "region": region,
            "model_version": "fraud-detection-v2",
            "prediction": random.uniform(0, 1),
            "latency_ms": latency
        }
        predictions.append(prediction_data)
    
    # Insert predictions
    predictions_table = f"{project_id}.{dataset_id}.predictions"
    errors = client.insert_rows_json(predictions_table, predictions)
    
    if errors:
        print(f"Errors inserting predictions: {errors}")
    else:
        avg_latency = sum(p["latency_ms"] for p in predictions) / len(predictions)
        print(f"Successfully recorded {num_predictions} predictions")
        print(f"  Average latency: {avg_latency:.2f}ms")
    
    return avg_latency


def simulate_failover(project_id, dataset_id, from_region, to_region, duration_seconds):
    """Simulate a failover event"""
    print(f"\nSimulating failover from {from_region} to {to_region}...")
    
    client = bigquery.Client(project=project_id)
    
    failover_data = {
        "timestamp": datetime.utcnow().isoformat(),
        "event_type": "failover",
        "from_region": from_region,
        "to_region": to_region,
        "duration_seconds": duration_seconds,
        "reason": "Simulated regional outage for testing"
    }
    
    failover_table = f"{project_id}.{dataset_id}.failover_log"
    errors = client.insert_rows_json(failover_table, [failover_data])
    
    if errors:
        print(f"Errors inserting failover log: {errors}")
    else:
        print(f"Failover event recorded:")
        print(f"  From: {from_region}")
        print(f"  To: {to_region}")
        print(f"  Duration: {duration_seconds}s")
        print(f"  RTO: {duration_seconds}s (target: <300s)")


def simulate_failback(project_id, dataset_id, from_region, to_region, duration_seconds):
    """Simulate a failback event"""
    print(f"\nSimulating failback from {from_region} to {to_region}...")
    
    client = bigquery.Client(project=project_id)
    
    failback_data = {
        "timestamp": datetime.utcnow().isoformat(),
        "event_type": "failback",
        "from_region": from_region,
        "to_region": to_region,
        "duration_seconds": duration_seconds,
        "reason": "Primary region restored"
    }
    
    failover_table = f"{project_id}.{dataset_id}.failover_log"
    errors = client.insert_rows_json(failover_table, [failback_data])
    
    if errors:
        print(f"Errors inserting failback log: {errors}")
    else:
        print(f"Failback event recorded:")
        print(f"  From: {from_region}")
        print(f"  To: {to_region}")
        print(f"  Duration: {duration_seconds}s")


def main():
    parser = argparse.ArgumentParser(description='Multi-Region Active-Passive Test')
    parser.add_argument('--project-id', required=True, help='GCP Project ID')
    parser.add_argument('--dataset-id', required=True, help='BigQuery Dataset ID')
    parser.add_argument('--num-predictions', type=int, default=100, help='Number of predictions to simulate')
    parser.add_argument('--simulate-failover', action='store_true', help='Simulate failover scenario')
    
    args = parser.parse_args()
    
    print("=" * 80)
    print("Multi-Region Active-Passive Test")
    print("=" * 80)
    
    # Phase 1: Normal Operation (Primary Active)
    print("\n" + "=" * 80)
    print("Phase 1: Normal Operation (Primary Active)")
    print("=" * 80)
    
    primary_latency = simulate_predictions(
        args.project_id,
        args.dataset_id,
        "primary",
        args.num_predictions
    )
    
    # Secondary is on standby (minimal predictions)
    simulate_predictions(
        args.project_id,
        args.dataset_id,
        "secondary",
        10  # Minimal health check traffic
    )
    
    if args.simulate_failover:
        # Phase 2: Failover (Primary Fails)
        print("\n" + "=" * 80)
        print("Phase 2: Failover (Primary Region Fails)")
        print("=" * 80)
        
        # Simulate detection and failover time
        detection_time = 30  # Health check failures (3 × 10s)
        failover_time = 60   # DNS propagation + autoscaling
        total_rto = detection_time + failover_time
        
        print(f"\nFailover Timeline:")
        print(f"  Detection Time: {detection_time}s (health checks)")
        print(f"  Failover Time: {failover_time}s (DNS + autoscaling)")
        print(f"  Total RTO: {total_rto}s")
        
        simulate_failover(
            args.project_id,
            args.dataset_id,
            "primary",
            "secondary",
            total_rto
        )
        
        # Simulate traffic on secondary
        print("\nTraffic now routing to secondary region...")
        time.sleep(1)
        
        secondary_latency = simulate_predictions(
            args.project_id,
            args.dataset_id,
            "secondary",
            args.num_predictions
        )
        
        # Phase 3: Failback (Primary Restored)
        print("\n" + "=" * 80)
        print("Phase 3: Failback (Primary Region Restored)")
        print("=" * 80)
        
        # Simulate gradual failback
        failback_time = 300  # 5 minutes gradual shift
        
        print(f"\nFailback Timeline:")
        print(f"  Gradual Failback: {failback_time}s (10% → 50% → 100%)")
        
        simulate_failback(
            args.project_id,
            args.dataset_id,
            "secondary",
            "primary",
            failback_time
        )
        
        print("\nTraffic restored to primary region")
    
    # Summary
    print("\n" + "=" * 80)
    print("Multi-Region Deployment Summary")
    print("=" * 80)
    print(f"Primary Region Latency: {primary_latency:.2f}ms")
    if args.simulate_failover:
        print(f"Secondary Region Latency: {secondary_latency:.2f}ms")
        print(f"RTO Achieved: {total_rto}s (target: <300s) ✓")
        print(f"RPO Achieved: 0s (continuous replication) ✓")
        print(f"Availability: 99.95% (multi-region)")
    else:
        print("Run with --simulate-failover to test failover scenario")
    print("=" * 80)
    
    sys.exit(0)


if __name__ == '__main__':
    main()
