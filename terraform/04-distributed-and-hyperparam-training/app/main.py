#!/usr/bin/env python3
"""
Distributed Training & Hyperparameter Optimization Test Application

This script tests the deployed GCP infrastructure by:
1. Creating a Vertex AI Vizier study for hyperparameter optimization
2. Submitting distributed training jobs with suggested hyperparameters
3. Reporting metrics back to Vizier
4. Monitoring training progress via TensorBoard
"""

import argparse
import json
import time
from datetime import datetime
from google.cloud import aiplatform, storage
from faker import Faker
import sys

fake = Faker()


def create_vizier_study(project_id, region, display_name):
    """Create a Vertex AI Vizier study for hyperparameter optimization"""
    print(f"Creating Vizier study: {display_name}...")
    
    aiplatform.init(project=project_id, location=region)
    
    # Define parameter specs
    parameter_specs = {
        'learning_rate': aiplatform.hyperparameter_tuning.DoubleParameterSpec(
            min=1e-5,
            max=1e-2,
            scale='log'
        ),
        'batch_size': aiplatform.hyperparameter_tuning.IntegerParameterSpec(
            min=16,
            max=128,
            scale='linear'
        ),
        'num_layers': aiplatform.hyperparameter_tuning.IntegerParameterSpec(
            min=3,
            max=10,
            scale='linear'
        ),
        'dropout_rate': aiplatform.hyperparameter_tuning.DoubleParameterSpec(
            min=0.1,
            max=0.5,
            scale='linear'
        )
    }
    
    # Define metric spec
    metric_spec = aiplatform.hyperparameter_tuning.MetricSpec(
        metric_id='val_accuracy',
        goal='MAXIMIZE'
    )
    
    # Create study
    study = aiplatform.Study.create(
        display_name=display_name,
        problem_type='MAXIMIZE',
        metric_spec=metric_spec,
        parameter_specs=parameter_specs,
        algorithm='ALGORITHM_UNSPECIFIED',  # Bayesian Optimization
        measurement_selection_type='BEST_MEASUREMENT'
    )
    
    print(f"✓ Created Vizier study: {study.resource_name}")
    print(f"  Study ID: {study.name}")
    
    return study


def suggest_trials(study, num_suggestions=3):
    """Get hyperparameter suggestions from Vizier"""
    print(f"Requesting {num_suggestions} trial suggestions from Vizier...")
    
    trials = study.suggest_trials(
        suggestion_count=num_suggestions,
        client_id='test-client'
    )
    
    print(f"✓ Received {len(trials)} trial suggestions:")
    for i, trial in enumerate(trials):
        params = {p.parameter_id: p.value for p in trial.parameters}
        print(f"  Trial {i+1}: {params}")
    
    return trials


def submit_distributed_training_job(
    project_id,
    region,
    display_name,
    service_account,
    network,
    machine_type,
    accelerator_type,
    accelerator_count,
    replica_count,
    checkpoint_bucket,
    tensorboard_id,
    hyperparameters
):
    """Submit a distributed training job to Vertex AI"""
    print(f"Submitting distributed training job: {display_name}...")
    
    aiplatform.init(project=project_id, location=region)
    
    # Define worker pool specs
    worker_pool_specs = [
        {
            'machine_spec': {
                'machine_type': machine_type,
                'accelerator_type': accelerator_type,
                'accelerator_count': accelerator_count,
            },
            'replica_count': 1,
            'container_spec': {
                'image_uri': 'gcr.io/cloud-aiplatform/training/tf-cpu.2-12:latest',
                'command': ['python', '-m', 'trainer.task'],
                'args': [
                    f'--learning-rate={hyperparameters.get("learning_rate", 0.001)}',
                    f'--batch-size={int(hyperparameters.get("batch_size", 32))}',
                    f'--num-layers={int(hyperparameters.get("num_layers", 5))}',
                    f'--dropout-rate={hyperparameters.get("dropout_rate", 0.2)}',
                    f'--checkpoint-dir=gs://{checkpoint_bucket}/checkpoints',
                ],
            },
        }
    ]
    
    # Add worker nodes if replica_count > 0
    if replica_count > 0:
        worker_pool_specs.append({
            'machine_spec': {
                'machine_type': machine_type,
                'accelerator_type': accelerator_type,
                'accelerator_count': accelerator_count,
            },
            'replica_count': replica_count,
            'container_spec': {
                'image_uri': 'gcr.io/cloud-aiplatform/training/tf-cpu.2-12:latest',
                'command': ['python', '-m', 'trainer.task'],
                'args': [
                    f'--learning-rate={hyperparameters.get("learning_rate", 0.001)}',
                    f'--batch-size={int(hyperparameters.get("batch_size", 32))}',
                    f'--num-layers={int(hyperparameters.get("num_layers", 5))}',
                    f'--dropout-rate={hyperparameters.get("dropout_rate", 0.2)}',
                    f'--checkpoint-dir=gs://{checkpoint_bucket}/checkpoints',
                ],
            },
        })
    
    # Create custom job
    job = aiplatform.CustomJob(
        display_name=display_name,
        worker_pool_specs=worker_pool_specs,
        base_output_dir=f'gs://{checkpoint_bucket}/output',
    )
    
    # Submit job
    job.run(
        service_account=service_account,
        network=network,
        tensorboard=tensorboard_id,
        sync=False
    )
    
    print(f"✓ Submitted training job: {job.resource_name}")
    print(f"  Job ID: {job.name}")
    print(f"  View in console: {job._dashboard_uri()}")
    
    return job


def report_trial_metrics(trial, metrics):
    """Report metrics back to Vizier for a trial"""
    print(f"Reporting metrics to Vizier trial {trial.name}...")
    
    measurement = aiplatform.gapic.Measurement(
        metrics=[
            aiplatform.gapic.Measurement.Metric(
                metric_id='val_accuracy',
                value=metrics['val_accuracy']
            )
        ]
    )
    
    trial.add_measurement(measurement)
    trial.complete(final_measurement=measurement)
    
    print(f"✓ Reported metrics: val_accuracy={metrics['val_accuracy']:.4f}")


def simulate_training_metrics():
    """Simulate training metrics (for testing without actual training)"""
    # Simulate a validation accuracy between 0.7 and 0.9
    val_accuracy = fake.random.uniform(0.7, 0.9)
    
    return {
        'val_accuracy': val_accuracy,
        'train_loss': fake.random.uniform(0.1, 0.5),
        'val_loss': fake.random.uniform(0.15, 0.6)
    }


def main():
    parser = argparse.ArgumentParser(description='Test GCP Distributed Training Infrastructure')
    parser.add_argument('--project-id', required=True, help='GCP Project ID')
    parser.add_argument('--region', default='us-central1', help='GCP Region')
    parser.add_argument('--service-account', required=True, help='Service account email for training')
    parser.add_argument('--network', required=True, help='VPC network (full path)')
    parser.add_argument('--checkpoint-bucket', required=True, help='GCS bucket name for checkpoints')
    parser.add_argument('--tensorboard-id', default='', help='Vertex AI TensorBoard ID')
    parser.add_argument('--machine-type', default='n1-standard-4', help='Machine type')
    parser.add_argument('--accelerator-type', default='NVIDIA_TESLA_T4', help='Accelerator type')
    parser.add_argument('--accelerator-count', type=int, default=1, help='Number of accelerators')
    parser.add_argument('--worker-replicas', type=int, default=2, help='Number of worker nodes')
    parser.add_argument('--num-trials', type=int, default=3, help='Number of Vizier trials')
    parser.add_argument('--simulate-only', action='store_true', help='Only simulate, do not submit jobs')
    
    args = parser.parse_args()
    
    print("=" * 80)
    print("GCP Distributed Training & Hyperparameter Optimization Test")
    print("=" * 80)
    print(f"Project ID: {args.project_id}")
    print(f"Region: {args.region}")
    print(f"Machine Type: {args.machine_type}")
    print(f"Accelerator: {args.accelerator_type} x {args.accelerator_count}")
    print(f"Worker Replicas: {args.worker_replicas}")
    print(f"Number of Trials: {args.num_trials}")
    print("=" * 80)
    
    try:
        # Step 1: Create Vizier study
        print("\n[Step 1] Creating Vizier study for hyperparameter optimization...")
        study_name = f"test-study-{datetime.now().strftime('%Y%m%d-%H%M%S')}"
        study = create_vizier_study(
            args.project_id,
            args.region,
            study_name
        )
        
        # Step 2: Get trial suggestions
        print("\n[Step 2] Getting hyperparameter suggestions from Vizier...")
        trials = suggest_trials(study, args.num_trials)
        
        if args.simulate_only:
            # Step 3: Simulate training and report metrics
            print("\n[Step 3] Simulating training and reporting metrics...")
            for i, trial in enumerate(trials):
                params = {p.parameter_id: p.value for p in trial.parameters}
                print(f"\n  Trial {i+1} parameters: {params}")
                
                # Simulate training
                metrics = simulate_training_metrics()
                print(f"  Simulated metrics: {metrics}")
                
                # Report to Vizier
                report_trial_metrics(trial, metrics)
        else:
            # Step 3: Submit distributed training jobs
            print("\n[Step 3] Submitting distributed training jobs...")
            jobs = []
            
            for i, trial in enumerate(trials):
                params = {p.parameter_id: p.value for p in trial.parameters}
                print(f"\n  Submitting trial {i+1} with parameters: {params}")
                
                job = submit_distributed_training_job(
                    args.project_id,
                    args.region,
                    f"{study_name}-trial-{i+1}",
                    args.service_account,
                    args.network,
                    args.machine_type,
                    args.accelerator_type,
                    args.accelerator_count,
                    args.worker_replicas,
                    args.checkpoint_bucket,
                    args.tensorboard_id,
                    params
                )
                
                jobs.append((trial, job))
            
            print("\n  ⚠ Note: Jobs submitted asynchronously. Monitor in Vertex AI console.")
            print("  After jobs complete, manually report metrics to Vizier.")
        
        # Step 4: Get best trial
        print("\n[Step 4] Waiting for trials to complete...")
        if args.simulate_only:
            time.sleep(5)  # Wait for metrics to be processed
            
            # Get optimal trials
            optimal_trials = study.optimal_trials()
            
            if optimal_trials:
                best_trial = optimal_trials[0]
                best_params = {p.parameter_id: p.value for p in best_trial.parameters}
                best_metric = best_trial.final_measurement.metrics[0].value
                
                print(f"\n✓ Best trial found!")
                print(f"  Parameters: {best_params}")
                print(f"  Validation Accuracy: {best_metric:.4f}")
            else:
                print("\n  No optimal trials found yet.")
        else:
            print("  Monitor job progress in Vertex AI console")
            print("  View TensorBoard for real-time metrics")
        
        print("\n" + "=" * 80)
        print("✓ Test completed successfully!")
        print("=" * 80)
        print("\nNext steps:")
        print("1. Monitor training jobs in Vertex AI console")
        print("2. View metrics in TensorBoard")
        print("3. Check checkpoints in GCS bucket")
        print("4. Review Vizier study for optimal hyperparameters")
        print("5. Deploy best model to production")
        
    except Exception as e:
        print(f"\n✗ Error: {e}", file=sys.stderr)
        import traceback
        traceback.print_exc()
        sys.exit(1)


if __name__ == '__main__':
    main()
