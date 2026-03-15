#!/usr/bin/env python3
"""
Batch Training Pipeline Test Application

This script tests the deployed GCP Batch Training Pipeline infrastructure by:
1. Generating sample training data and uploading to BigQuery
2. Creating a simple Vertex AI Pipeline
3. Submitting the pipeline for execution
4. Monitoring pipeline execution
"""

import argparse
import json
from datetime import datetime
from google.cloud import aiplatform, bigquery, storage
from kfp import dsl, compiler
from kfp.dsl import component, Output, Model, Metrics, Dataset
import pandas as pd
from faker import Faker
import sys

fake = Faker()


def generate_training_data(num_samples=1000):
    """Generate sample training data"""
    data = []
    for _ in range(num_samples):
        features = {
            'feature_1': fake.random.uniform(0.0, 100.0),
            'feature_2': fake.random.uniform(0.0, 100.0),
            'feature_3': fake.random_int(min=0, max=10),
            'feature_4': fake.random.choice(['A', 'B', 'C', 'D'])
        }
        
        # Simple synthetic label
        label = 'positive' if features['feature_1'] + features['feature_2'] > 100 else 'negative'
        
        data.append({
            'id': fake.uuid4(),
            'timestamp': datetime.now().isoformat(),
            'features': json.dumps(features),
            'label': label
        })
    
    return pd.DataFrame(data)


def upload_to_bigquery(project_id, dataset_id, table_id, data_df):
    """Upload data to BigQuery"""
    print(f"Uploading {len(data_df)} records to BigQuery {dataset_id}.{table_id}...")
    
    client = bigquery.Client(project=project_id)
    table_ref = f"{project_id}.{dataset_id}.{table_id}"
    
    job_config = bigquery.LoadJobConfig(
        write_disposition=bigquery.WriteDisposition.WRITE_TRUNCATE,
        schema_update_options=[bigquery.SchemaUpdateOption.ALLOW_FIELD_ADDITION]
    )
    
    job = client.load_table_from_dataframe(
        data_df,
        table_ref,
        job_config=job_config
    )
    
    job.result()
    
    print(f"✓ Uploaded {len(data_df)} records to BigQuery")


@component(
    base_image='python:3.9',
    packages_to_install=['google-cloud-bigquery', 'pandas', 'db-dtypes']
)
def extract_data(
    project_id: str,
    dataset_id: str,
    table_id: str,
    output_dataset: Output[Dataset]
):
    """Extract data from BigQuery"""
    from google.cloud import bigquery
    import pandas as pd
    
    client = bigquery.Client(project=project_id)
    
    query = f"""
        SELECT *
        FROM `{project_id}.{dataset_id}.{table_id}`
        LIMIT 1000
    """
    
    df = client.query(query).to_dataframe()
    
    # Save to output
    df.to_csv(output_dataset.path, index=False)
    
    print(f"Extracted {len(df)} records from BigQuery")


@component(
    base_image='python:3.9',
    packages_to_install=['scikit-learn', 'pandas', 'joblib']
)
def train_model(
    input_dataset: Dataset,
    model: Output[Model],
    metrics: Output[Metrics]
):
    """Train a simple model"""
    import pandas as pd
    import json
    from sklearn.ensemble import RandomForestClassifier
    from sklearn.model_selection import train_test_split
    from sklearn.metrics import accuracy_score, precision_score, recall_score
    import joblib
    
    # Load data
    df = pd.read_csv(input_dataset.path)
    
    # Parse features
    features_list = []
    labels = []
    
    for _, row in df.iterrows():
        features = json.loads(row['features'])
        features_list.append([
            features['feature_1'],
            features['feature_2'],
            features['feature_3'],
            1 if features['feature_4'] == 'A' else 0
        ])
        labels.append(1 if row['label'] == 'positive' else 0)
    
    X = pd.DataFrame(features_list, columns=['f1', 'f2', 'f3', 'f4'])
    y = pd.Series(labels)
    
    # Train model
    X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)
    
    clf = RandomForestClassifier(n_estimators=100, random_state=42)
    clf.fit(X_train, y_train)
    
    # Evaluate
    y_pred = clf.predict(X_test)
    accuracy = accuracy_score(y_test, y_pred)
    precision = precision_score(y_test, y_pred, zero_division=0)
    recall = recall_score(y_test, y_pred, zero_division=0)
    
    print(f"Accuracy: {accuracy:.4f}")
    print(f"Precision: {precision:.4f}")
    print(f"Recall: {recall:.4f}")
    
    # Save model
    joblib.dump(clf, model.path + '.joblib')
    
    # Log metrics
    metrics.log_metric('accuracy', accuracy)
    metrics.log_metric('precision', precision)
    metrics.log_metric('recall', recall)


@component(
    base_image='python:3.9'
)
def evaluate_model(
    metrics: Metrics,
    threshold: float
) -> str:
    """Evaluate if model meets threshold"""
    accuracy = metrics.metadata.get('accuracy', 0.0)
    
    if accuracy >= threshold:
        print(f"✓ Model accuracy {accuracy:.4f} meets threshold {threshold}")
        return 'PASS'
    else:
        print(f"✗ Model accuracy {accuracy:.4f} below threshold {threshold}")
        return 'FAIL'


@dsl.pipeline(
    name='simple-training-pipeline',
    description='A simple training pipeline for testing'
)
def training_pipeline(
    project_id: str,
    dataset_id: str,
    train_table_id: str,
    accuracy_threshold: float = 0.7
):
    """Simple training pipeline"""
    
    # Step 1: Extract data
    extract_task = extract_data(
        project_id=project_id,
        dataset_id=dataset_id,
        table_id=train_table_id
    )
    
    # Step 2: Train model
    train_task = train_model(
        input_dataset=extract_task.outputs['output_dataset']
    )
    
    # Step 3: Evaluate
    eval_task = evaluate_model(
        metrics=train_task.outputs['metrics'],
        threshold=accuracy_threshold
    )


def compile_pipeline(output_file='pipeline.json'):
    """Compile the pipeline to JSON"""
    print(f"Compiling pipeline to {output_file}...")
    
    compiler.Compiler().compile(
        pipeline_func=training_pipeline,
        package_path=output_file
    )
    
    print(f"✓ Pipeline compiled to {output_file}")


def submit_pipeline(project_id, region, pipeline_root, service_account, dataset_id, train_table_id):
    """Submit pipeline to Vertex AI"""
    print(f"Submitting pipeline to Vertex AI...")
    
    aiplatform.init(project=project_id, location=region)
    
    # Compile pipeline
    compile_pipeline('pipeline.json')
    
    # Submit pipeline
    job = aiplatform.PipelineJob(
        display_name='simple-training-pipeline',
        template_path='pipeline.json',
        pipeline_root=pipeline_root,
        parameter_values={
            'project_id': project_id,
            'dataset_id': dataset_id,
            'train_table_id': train_table_id,
            'accuracy_threshold': 0.7
        },
        enable_caching=True
    )
    
    job.submit(service_account=service_account)
    
    print(f"✓ Pipeline submitted: {job.resource_name}")
    print(f"  View in console: {job._dashboard_uri()}")
    
    return job


def main():
    parser = argparse.ArgumentParser(description='Test GCP Batch Training Pipeline Infrastructure')
    parser.add_argument('--project-id', required=True, help='GCP Project ID')
    parser.add_argument('--region', default='us-central1', help='GCP Region')
    parser.add_argument('--dataset-id', required=True, help='BigQuery dataset ID')
    parser.add_argument('--train-table-id', default='train_data', help='Train data table ID')
    parser.add_argument('--test-table-id', default='test_data', help='Test data table ID')
    parser.add_argument('--pipeline-root', required=True, help='GCS path for pipeline root (gs://bucket/path)')
    parser.add_argument('--service-account', required=True, help='Service account email for pipeline')
    parser.add_argument('--num-train-samples', type=int, default=1000, help='Number of training samples')
    parser.add_argument('--num-test-samples', type=int, default=200, help='Number of test samples')
    parser.add_argument('--compile-only', action='store_true', help='Only compile pipeline, do not submit')
    
    args = parser.parse_args()
    
    print("=" * 80)
    print("GCP Batch Training Pipeline Test Application")
    print("=" * 80)
    print(f"Project ID: {args.project_id}")
    print(f"Region: {args.region}")
    print(f"Dataset: {args.dataset_id}")
    print(f"Pipeline Root: {args.pipeline_root}")
    print("=" * 80)
    
    try:
        # Step 1: Generate and upload training data
        print("\n[Step 1] Generating and uploading training data...")
        train_data = generate_training_data(args.num_train_samples)
        upload_to_bigquery(
            args.project_id,
            args.dataset_id,
            args.train_table_id,
            train_data
        )
        
        # Step 2: Generate and upload test data
        print("\n[Step 2] Generating and uploading test data...")
        test_data = generate_training_data(args.num_test_samples)
        upload_to_bigquery(
            args.project_id,
            args.dataset_id,
            args.test_table_id,
            test_data
        )
        
        if args.compile_only:
            # Step 3: Compile pipeline only
            print("\n[Step 3] Compiling pipeline...")
            compile_pipeline('pipeline.json')
            print("\n✓ Pipeline compiled successfully!")
            print("  File: pipeline.json")
        else:
            # Step 3: Submit pipeline
            print("\n[Step 3] Submitting pipeline to Vertex AI...")
            job = submit_pipeline(
                args.project_id,
                args.region,
                args.pipeline_root,
                args.service_account,
                args.dataset_id,
                args.train_table_id
            )
            
            print("\n" + "=" * 80)
            print("✓ Test completed successfully!")
            print("=" * 80)
            print("\nNext steps:")
            print("1. Monitor pipeline execution in Vertex AI console")
            print("2. Check pipeline artifacts in GCS")
            print("3. Review model metrics and evaluation results")
            print("4. Register successful models to Model Registry")
        
    except Exception as e:
        print(f"\n✗ Error: {e}", file=sys.stderr)
        import traceback
        traceback.print_exc()
        sys.exit(1)


if __name__ == '__main__':
    main()
