#!/usr/bin/env python3
"""
MLOps CI/CD Test Application

This script demonstrates the MLOps workflow by:
1. Creating a simple Vertex AI Pipeline
2. Submitting the pipeline for training
3. Registering the trained model
4. Deploying the model to an endpoint
"""

import argparse
import sys
from google.cloud import aiplatform, storage
from kfp import dsl
from kfp.v2 import compiler


@dsl.component(base_image='python:3.9')
def train_model(
    dataset_path: str,
    model_output_path: dsl.OutputPath(str)
):
    """Simple training component"""
    import json
    
    # Simulate training
    model_metadata = {
        'accuracy': 0.95,
        'precision': 0.93,
        'recall': 0.94,
        'model_type': 'sklearn_classifier'
    }
    
    with open(model_output_path, 'w') as f:
        json.dump(model_metadata, f)
    
    print(f"Model trained with accuracy: {model_metadata['accuracy']}")


@dsl.component(base_image='python:3.9')
def evaluate_model(
    model_path: str,
    metrics_output_path: dsl.OutputPath(dict)
):
    """Simple evaluation component"""
    import json
    
    # Load model metadata
    with open(model_path, 'r') as f:
        model_data = json.load(f)
    
    # Simulate evaluation
    metrics = {
        'test_accuracy': model_data['accuracy'] - 0.02,
        'test_precision': model_data['precision'] - 0.01,
        'test_recall': model_data['recall'] - 0.01,
        'passed': True
    }
    
    with open(metrics_output_path, 'w') as f:
        json.dump(metrics, f)
    
    print(f"Model evaluated. Test accuracy: {metrics['test_accuracy']}")


@dsl.pipeline(
    name='mlops-training-pipeline',
    description='Simple MLOps training pipeline'
)
def training_pipeline(dataset_path: str = 'gs://bucket/data'):
    """Training pipeline definition"""
    
    # Step 1: Train model
    train_task = train_model(dataset_path=dataset_path)
    
    # Step 2: Evaluate model
    evaluate_task = evaluate_model(
        model_path=train_task.outputs['model_output_path']
    )


def compile_pipeline(output_file='pipeline.json'):
    """Compile the pipeline to JSON"""
    print(f"Compiling pipeline to {output_file}...")
    compiler.Compiler().compile(
        pipeline_func=training_pipeline,
        package_path=output_file
    )
    print(f"✓ Pipeline compiled successfully")


def submit_pipeline(
    project_id,
    region,
    pipeline_root,
    service_account,
    display_name='mlops-pipeline-run'
):
    """Submit pipeline to Vertex AI"""
    print(f"Submitting pipeline to Vertex AI...")
    
    aiplatform.init(
        project=project_id,
        location=region
    )
    
    # Compile pipeline
    pipeline_file = 'pipeline.json'
    compile_pipeline(pipeline_file)
    
    # Submit pipeline job
    job = aiplatform.PipelineJob(
        display_name=display_name,
        template_path=pipeline_file,
        pipeline_root=pipeline_root,
        parameter_values={
            'dataset_path': f'{pipeline_root}/data'
        },
        enable_caching=False
    )
    
    job.submit(service_account=service_account)
    
    print(f"✓ Pipeline submitted: {job.resource_name}")
    print(f"  Job ID: {job.name}")
    print(f"  Console URL: https://console.cloud.google.com/vertex-ai/locations/{region}/pipelines/runs/{job.name}?project={project_id}")
    
    return job


def upload_model_to_registry(
    project_id,
    region,
    display_name,
    artifact_uri,
    serving_container_image_uri='us-docker.pkg.dev/vertex-ai/prediction/sklearn-cpu.1-0:latest'
):
    """Upload model to Vertex AI Model Registry"""
    print(f"Uploading model to Model Registry...")
    
    aiplatform.init(project=project_id, location=region)
    
    model = aiplatform.Model.upload(
        display_name=display_name,
        artifact_uri=artifact_uri,
        serving_container_image_uri=serving_container_image_uri,
        sync=True
    )
    
    print(f"✓ Model uploaded: {model.resource_name}")
    print(f"  Model ID: {model.name}")
    
    return model


def main():
    parser = argparse.ArgumentParser(description='Test MLOps CI/CD Infrastructure')
    parser.add_argument('--project-id', required=True, help='GCP Project ID')
    parser.add_argument('--region', default='us-central1', help='GCP Region')
    parser.add_argument('--pipeline-root', required=True, help='GCS path for pipeline root')
    parser.add_argument('--service-account', required=True, help='Service account email for pipeline')
    parser.add_argument('--compile-only', action='store_true', help='Only compile pipeline, do not submit')
    parser.add_argument('--register-model', action='store_true', help='Register a sample model')
    parser.add_argument('--model-artifact-uri', help='GCS URI for model artifacts')
    
    args = parser.parse_args()
    
    print("=" * 80)
    print("MLOps CI/CD Test Application")
    print("=" * 80)
    print(f"Project ID: {args.project_id}")
    print(f"Region: {args.region}")
    print(f"Pipeline Root: {args.pipeline_root}")
    print("=" * 80)
    
    try:
        if args.compile_only:
            # Just compile the pipeline
            print("\n[Step 1] Compiling pipeline...")
            compile_pipeline()
            
        elif args.register_model:
            # Register a model
            if not args.model_artifact_uri:
                print("Error: --model-artifact-uri required for model registration", file=sys.stderr)
                sys.exit(1)
            
            print("\n[Step 1] Registering model...")
            model = upload_model_to_registry(
                args.project_id,
                args.region,
                'mlops-test-model',
                args.model_artifact_uri
            )
            
        else:
            # Submit full pipeline
            print("\n[Step 1] Submitting training pipeline...")
            job = submit_pipeline(
                args.project_id,
                args.region,
                args.pipeline_root,
                args.service_account
            )
            
            print("\n  ⚠ Pipeline is running asynchronously.")
            print("  Monitor progress in the Vertex AI console.")
        
        print("\n" + "=" * 80)
        print("✓ Test completed successfully!")
        print("=" * 80)
        print("\nNext steps:")
        print("1. Monitor pipeline execution in Vertex AI console")
        print("2. Review pipeline artifacts in GCS")
        print("3. Check model registry for new model versions")
        print("4. Set up Cloud Build triggers for automated CI/CD")
        print("5. Configure GitHub Actions with Workload Identity")
        
    except Exception as e:
        print(f"\n✗ Error: {e}", file=sys.stderr)
        import traceback
        traceback.print_exc()
        sys.exit(1)


if __name__ == '__main__':
    main()
