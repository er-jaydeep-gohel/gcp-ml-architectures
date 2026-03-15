#!/usr/bin/env python3
"""
Human-in-the-Loop Labeling Test Application

This script tests the labeling architecture by:
1. Uploading unlabeled data to GCS
2. Simulating labeling job results
3. Computing quality metrics
4. Recording results in BigQuery
"""

import os
import sys
import json
import argparse
import random
import numpy as np
from datetime import datetime
from google.cloud import storage
from google.cloud import bigquery


def upload_test_data(bucket_name, num_items=100):
    """Upload test data to GCS"""
    print(f"Uploading {num_items} test items to {bucket_name}")
    
    client = storage.Client()
    bucket = client.bucket(bucket_name)
    
    # Simulate uploading image URIs
    item_uris = []
    for i in range(num_items):
        uri = f"gs://{bucket_name}/test_images/img_{i:05d}.jpg"
        item_uris.append(uri)
        
        # In a real scenario, you would upload actual images
        # For testing, we just track the URIs
        if i < 5:
            print(f"  Item {i+1}: {uri}")
    
    print(f"Uploaded {len(item_uris)} items")
    return item_uris


def simulate_labeling(item_uris, consensus_count=3):
    """Simulate human labeling with consensus"""
    print(f"\nSimulating labeling with {consensus_count} labelers per item...")
    
    labels_data = []
    
    for item_uri in item_uris:
        # Simulate labels from multiple labelers
        labeler_votes = []
        for labeler_id in range(consensus_count):
            # Simulate label (Cat, Dog, Other)
            # Introduce some disagreement (20% chance of different label)
            if random.random() < 0.2:
                label = random.choice(["Cat", "Dog", "Other"])
            else:
                label = "Cat"  # Majority will vote Cat
            
            labeler_votes.append(label)
        
        # Compute consensus
        from collections import Counter
        vote_counts = Counter(labeler_votes)
        majority_label = vote_counts.most_common(1)[0][0]
        majority_count = vote_counts.most_common(1)[0][1]
        
        confidence = majority_count / len(labeler_votes)
        agreement = confidence  # Simplified: agreement = confidence
        
        labels_data.append({
            "timestamp": datetime.utcnow().isoformat(),
            "job_id": "test-job-001",
            "item_id": item_uri,
            "label": majority_label,
            "confidence": confidence,
            "labeler_count": len(labeler_votes),
            "agreement": agreement,
            "labeler_ids": [f"labeler_{i}" for i in range(len(labeler_votes))],
            "is_prelabeled": False
        })
    
    return labels_data


def compute_quality_metrics(labels_data, confidence_threshold):
    """Compute quality metrics"""
    print("\nComputing quality metrics...")
    
    total_labels = len(labels_data)
    avg_confidence = np.mean([l["confidence"] for l in labels_data])
    avg_agreement = np.mean([l["agreement"] for l in labels_data])
    low_confidence_count = sum(1 for l in labels_data if l["confidence"] < confidence_threshold)
    
    metrics = {
        "timestamp": datetime.utcnow().isoformat(),
        "job_id": "test-job-001",
        "inter_annotator_agreement": avg_agreement,
        "labels_per_day": total_labels,
        "avg_confidence": avg_confidence,
        "low_confidence_count": low_confidence_count
    }
    
    print(f"  Inter-Annotator Agreement: {avg_agreement:.2%}")
    print(f"  Average Confidence: {avg_confidence:.2%}")
    print(f"  Low Confidence Count: {low_confidence_count}/{total_labels}")
    
    return metrics


def record_results(project_id, dataset_id, labels_table, metrics_table, labels_data, metrics):
    """Record results in BigQuery"""
    print(f"\nRecording results to BigQuery...")
    
    client = bigquery.Client(project=project_id)
    
    # Insert labels
    labels_table_path = f"{project_id}.{dataset_id}.{labels_table}"
    errors = client.insert_rows_json(labels_table_path, labels_data)
    if errors:
        print(f"Errors inserting labels: {errors}")
    else:
        print(f"Successfully recorded {len(labels_data)} labels")
    
    # Insert metrics
    metrics_table_path = f"{project_id}.{dataset_id}.{metrics_table}"
    errors = client.insert_rows_json(metrics_table_path, [metrics])
    if errors:
        print(f"Errors inserting metrics: {errors}")
    else:
        print(f"Successfully recorded quality metrics")


def main():
    parser = argparse.ArgumentParser(description='Human-in-the-Loop Labeling Test Application')
    parser.add_argument('--project-id', required=True, help='GCP Project ID')
    parser.add_argument('--unlabeled-bucket', required=True, help='Unlabeled data bucket name')
    parser.add_argument('--dataset-id', required=True, help='BigQuery Dataset ID')
    parser.add_argument('--labels-table', default='labels', help='Labels table ID')
    parser.add_argument('--metrics-table', default='quality_metrics', help='Metrics table ID')
    parser.add_argument('--num-items', type=int, default=100, help='Number of items to label')
    parser.add_argument('--consensus-count', type=int, default=3, help='Labelers per item')
    parser.add_argument('--confidence-threshold', type=float, default=0.8, help='Confidence threshold')
    
    args = parser.parse_args()
    
    print("=" * 80)
    print("Human-in-the-Loop Labeling Test Application")
    print("=" * 80)
    
    # Step 1: Upload Test Data
    item_uris = upload_test_data(args.unlabeled_bucket, args.num_items)
    
    # Step 2: Simulate Labeling
    labels_data = simulate_labeling(item_uris, args.consensus_count)
    
    # Step 3: Compute Quality Metrics
    metrics = compute_quality_metrics(labels_data, args.confidence_threshold)
    
    # Step 4: Record Results
    record_results(
        args.project_id,
        args.dataset_id,
        args.labels_table,
        args.metrics_table,
        labels_data,
        metrics
    )
    
    # Step 5: Check Quality
    passes_quality = metrics["inter_annotator_agreement"] >= args.confidence_threshold
    
    print("\n" + "=" * 80)
    print(f"Inter-Annotator Agreement: {metrics['inter_annotator_agreement']:.2%}")
    print(f"Threshold: {args.confidence_threshold:.2%}")
    if passes_quality:
        print("✓ Labeling quality PASSES threshold")
    else:
        print("✗ Labeling quality FAILS threshold - review instructions and labelers")
    print("=" * 80)
    
    sys.exit(0 if passes_quality else 1)


if __name__ == '__main__':
    main()
