#!/bin/bash

# Deploy Dataflow Streaming Pipeline
# This script deploys the streaming ML pipeline to Dataflow

set -e

# Parse arguments
PROJECT_ID=$1
REGION=$2
INPUT_SUBSCRIPTION=$3
OUTPUT_TOPIC=$4
DLQ_TOPIC=$5
BQ_TABLE=$6
BQ_DLQ_TABLE=$7
TEMP_BUCKET=$8
STAGING_BUCKET=$9
SERVICE_ACCOUNT=${10}
NETWORK=${11}
SUBNETWORK=${12}

if [ -z "$PROJECT_ID" ]; then
    echo "Usage: $0 PROJECT_ID REGION INPUT_SUBSCRIPTION OUTPUT_TOPIC DLQ_TOPIC BQ_TABLE BQ_DLQ_TABLE TEMP_BUCKET STAGING_BUCKET SERVICE_ACCOUNT NETWORK SUBNETWORK"
    exit 1
fi

echo "Deploying Dataflow Streaming Pipeline..."
echo "Project: $PROJECT_ID"
echo "Region: $REGION"

# Deploy pipeline
python streaming_pipeline.py \
    --input-subscription="$INPUT_SUBSCRIPTION" \
    --output-topic="$OUTPUT_TOPIC" \
    --dlq-topic="$DLQ_TOPIC" \
    --bq-table="$BQ_TABLE" \
    --bq-dlq-table="$BQ_DLQ_TABLE" \
    --runner=DataflowRunner \
    --project="$PROJECT_ID" \
    --region="$REGION" \
    --temp_location="gs://$TEMP_BUCKET/temp" \
    --staging_location="gs://$STAGING_BUCKET/staging" \
    --service_account_email="$SERVICE_ACCOUNT" \
    --network="$NETWORK" \
    --subnetwork="$SUBNETWORK" \
    --no_use_public_ips \
    --enable_streaming_engine \
    --max_num_workers=10 \
    --autoscaling_algorithm=THROUGHPUT_BASED \
    --job_name="streaming-ml-pipeline-$(date +%Y%m%d-%H%M%S)"

echo "Pipeline deployed successfully!"
