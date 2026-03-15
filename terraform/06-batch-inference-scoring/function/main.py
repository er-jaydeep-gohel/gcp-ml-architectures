import os
import json
from datetime import datetime
from google.cloud import aiplatform
from google.cloud import pubsub_v1
import functions_framework

# Environment variables
PROJECT_ID = os.environ.get('PROJECT_ID')
REGION = os.environ.get('REGION')
BATCH_SA_EMAIL = os.environ.get('BATCH_SA_EMAIL')
INPUT_DATASET = os.environ.get('INPUT_DATASET')
INPUT_TABLE = os.environ.get('INPUT_TABLE')
OUTPUT_DATASET = os.environ.get('OUTPUT_DATASET')
OUTPUT_TABLE = os.environ.get('OUTPUT_TABLE')
ERROR_BUCKET = os.environ.get('ERROR_BUCKET')
MACHINE_TYPE = os.environ.get('MACHINE_TYPE', 'n1-standard-4')
MAX_REPLICA_COUNT = int(os.environ.get('MAX_REPLICA_COUNT', '10'))
TIMEOUT_HOURS = int(os.environ.get('TIMEOUT_HOURS', '24'))
PUBSUB_TOPIC = os.environ.get('PUBSUB_TOPIC')
ENABLE_PRIVATE_IP = os.environ.get('ENABLE_PRIVATE_IP', 'true').lower() == 'true'
NETWORK = os.environ.get('NETWORK', '')


@functions_framework.http
def submit_batch_job(request):
    """
    Cloud Function to submit Vertex AI Batch Prediction jobs.
    
    Expected request body:
    {
        "model_resource_name": "projects/PROJECT/locations/REGION/models/MODEL_ID",
        "job_display_name": "batch-prediction-job"
    }
    """
    try:
        # Parse request
        request_json = request.get_json(silent=True)
        if not request_json:
            return {'error': 'Invalid request body'}, 400
        
        model_resource_name = request_json.get('model_resource_name')
        job_display_name = request_json.get('job_display_name', f'batch-job-{datetime.now().strftime("%Y%m%d-%H%M%S")}')
        
        if not model_resource_name:
            return {'error': 'model_resource_name is required'}, 400
        
        # Initialize Vertex AI
        aiplatform.init(project=PROJECT_ID, location=REGION)
        
        # Construct input/output URIs
        input_uri = f"bq://{PROJECT_ID}.{INPUT_DATASET}.{INPUT_TABLE}"
        output_uri = f"bq://{PROJECT_ID}.{OUTPUT_DATASET}.{OUTPUT_TABLE}"
        error_uri = f"gs://{ERROR_BUCKET}/errors/{job_display_name}/"
        
        # Create batch prediction job configuration
        job_config = {
            'display_name': job_display_name,
            'model': model_resource_name,
            'input_config': {
                'instances_format': 'bigquery',
                'bigquery_source': {
                    'input_uri': input_uri
                }
            },
            'output_config': {
                'predictions_format': 'bigquery',
                'bigquery_destination': {
                    'output_uri': output_uri
                }
            },
            'dedicated_resources': {
                'machine_spec': {
                    'machine_type': MACHINE_TYPE
                },
                'starting_replica_count': 1,
                'max_replica_count': MAX_REPLICA_COUNT
            },
            'service_account': BATCH_SA_EMAIL,
            'generate_explanation': False,
            'error_output_uri': error_uri
        }
        
        # Add network configuration if private IP is enabled
        if ENABLE_PRIVATE_IP and NETWORK:
            job_config['network'] = NETWORK
        
        # Submit batch prediction job
        batch_prediction_job = aiplatform.BatchPredictionJob.create(
            job_display_name=job_display_name,
            model_name=model_resource_name,
            instances_format='bigquery',
            bigquery_source=input_uri,
            predictions_format='bigquery',
            bigquery_destination_prefix=output_uri,
            machine_type=MACHINE_TYPE,
            starting_replica_count=1,
            max_replica_count=MAX_REPLICA_COUNT,
            service_account=BATCH_SA_EMAIL,
            sync=False
        )
        
        job_id = batch_prediction_job.resource_name
        
        # Publish event to Pub/Sub
        if PUBSUB_TOPIC:
            publisher = pubsub_v1.PublisherClient()
            message_data = json.dumps({
                'job_id': job_id,
                'job_display_name': job_display_name,
                'model': model_resource_name,
                'status': 'SUBMITTED',
                'timestamp': datetime.now().isoformat()
            }).encode('utf-8')
            
            publisher.publish(PUBSUB_TOPIC, message_data)
        
        return {
            'status': 'success',
            'job_id': job_id,
            'job_display_name': job_display_name,
            'input_uri': input_uri,
            'output_uri': output_uri,
            'error_uri': error_uri
        }, 200
        
    except Exception as e:
        error_message = f"Failed to submit batch job: {str(e)}"
        print(error_message)
        return {'error': error_message}, 500
