#!/usr/bin/env python3
"""
Dataflow Streaming Pipeline for Real-Time ML Predictions

This Apache Beam pipeline:
1. Reads events from Pub/Sub
2. Parses JSON messages
3. Windows events (optional)
4. Enriches with features
5. Makes ML predictions
6. Writes to BigQuery and output Pub/Sub topic
"""

import argparse
import json
import logging
from datetime import datetime
import apache_beam as beam
from apache_beam.options.pipeline_options import PipelineOptions, StandardOptions
from apache_beam.io import ReadFromPubSub, WriteToPubSub
from apache_beam.io.gcp.bigquery import WriteToBigQuery, BigQueryDisposition
from apache_beam.transforms.window import FixedWindows


class ParseEventFn(beam.DoFn):
    """Parse JSON event messages"""
    
    def process(self, element):
        try:
            event = json.loads(element.decode('utf-8'))
            yield event
        except Exception as e:
            logging.error(f"Failed to parse message: {e}")
            # Send to DLQ
            yield beam.pvalue.TaggedOutput('dlq', {
                'message_data': element.decode('utf-8', errors='ignore'),
                'error_message': str(e),
                'error_timestamp': datetime.utcnow().isoformat()
            })


class EnrichEventFn(beam.DoFn):
    """Enrich events with additional features"""
    
    def process(self, element):
        # Add enrichment logic here
        # For example, fetch user profile from Feature Store
        element['enriched'] = True
        element['enrichment_timestamp'] = datetime.utcnow().isoformat()
        yield element


class PredictFn(beam.DoFn):
    """Make ML predictions on events"""
    
    def __init__(self, model_path=None, endpoint_id=None):
        self.model_path = model_path
        self.endpoint_id = endpoint_id
        self.model = None
    
    def setup(self):
        """Load model once per worker"""
        if self.model_path:
            # Load model from GCS
            # Example: self.model = joblib.load(self.model_path)
            logging.info(f"Model loaded from {self.model_path}")
        elif self.endpoint_id:
            # Initialize Vertex AI client
            logging.info(f"Using Vertex AI endpoint: {self.endpoint_id}")
    
    def process(self, element):
        start_time = datetime.utcnow()
        
        try:
            # Extract features
            features = self._extract_features(element)
            
            # Make prediction
            if self.model:
                # Local inference
                prediction = self._predict_local(features)
            elif self.endpoint_id:
                # Vertex AI endpoint
                prediction = self._predict_endpoint(features)
            else:
                # Mock prediction for testing
                prediction = 0.5
            
            # Calculate processing time
            processing_time_ms = int((datetime.utcnow() - start_time).total_seconds() * 1000)
            
            # Format result
            result = {
                'event_id': element.get('event_id'),
                'user_id': element.get('user_id'),
                'event_type': element.get('event_type'),
                'event_data': json.dumps(element.get('data', {})),
                'prediction': float(prediction),
                'prediction_timestamp': datetime.utcnow().isoformat(),
                'model_version': 'v1.0',
                'processing_time_ms': processing_time_ms
            }
            
            yield result
            
        except Exception as e:
            logging.error(f"Prediction failed: {e}")
            yield beam.pvalue.TaggedOutput('dlq', {
                'message_data': json.dumps(element),
                'error_message': str(e),
                'error_timestamp': datetime.utcnow().isoformat()
            })
    
    def _extract_features(self, element):
        """Extract features from event"""
        return {
            'feature1': element.get('value1', 0.0),
            'feature2': element.get('value2', 0.0)
        }
    
    def _predict_local(self, features):
        """Run inference with local model"""
        # Implement local model inference
        return 0.5
    
    def _predict_endpoint(self, features):
        """Call Vertex AI endpoint"""
        # Implement Vertex AI endpoint call
        return 0.5


class FormatOutputFn(beam.DoFn):
    """Format predictions for Pub/Sub output"""
    
    def process(self, element):
        message = json.dumps(element).encode('utf-8')
        yield message


def run(argv=None):
    """Main pipeline execution"""
    
    parser = argparse.ArgumentParser()
    parser.add_argument('--input-subscription', required=True, help='Input Pub/Sub subscription')
    parser.add_argument('--output-topic', required=True, help='Output Pub/Sub topic')
    parser.add_argument('--dlq-topic', required=True, help='Dead Letter Queue topic')
    parser.add_argument('--bq-table', required=True, help='BigQuery output table (project:dataset.table)')
    parser.add_argument('--bq-dlq-table', required=True, help='BigQuery DLQ table')
    parser.add_argument('--model-path', default=None, help='GCS path to model')
    parser.add_argument('--endpoint-id', default=None, help='Vertex AI endpoint ID')
    parser.add_argument('--window-duration', type=int, default=300, help='Window duration in seconds')
    
    known_args, pipeline_args = parser.parse_known_args(argv)
    
    # Pipeline options
    pipeline_options = PipelineOptions(pipeline_args)
    pipeline_options.view_as(StandardOptions).streaming = True
    
    # BigQuery schema
    bq_schema = {
        'fields': [
            {'name': 'event_id', 'type': 'STRING', 'mode': 'REQUIRED'},
            {'name': 'user_id', 'type': 'STRING', 'mode': 'NULLABLE'},
            {'name': 'event_type', 'type': 'STRING', 'mode': 'REQUIRED'},
            {'name': 'event_data', 'type': 'JSON', 'mode': 'NULLABLE'},
            {'name': 'prediction', 'type': 'FLOAT64', 'mode': 'REQUIRED'},
            {'name': 'prediction_timestamp', 'type': 'TIMESTAMP', 'mode': 'REQUIRED'},
            {'name': 'model_version', 'type': 'STRING', 'mode': 'REQUIRED'},
            {'name': 'processing_time_ms', 'type': 'INT64', 'mode': 'NULLABLE'}
        ]
    }
    
    bq_dlq_schema = {
        'fields': [
            {'name': 'message_data', 'type': 'STRING', 'mode': 'REQUIRED'},
            {'name': 'error_message', 'type': 'STRING', 'mode': 'REQUIRED'},
            {'name': 'error_timestamp', 'type': 'TIMESTAMP', 'mode': 'REQUIRED'},
            {'name': 'stack_trace', 'type': 'STRING', 'mode': 'NULLABLE'}
        ]
    }
    
    with beam.Pipeline(options=pipeline_options) as p:
        # Read from Pub/Sub
        events = (
            p
            | 'Read from Pub/Sub' >> ReadFromPubSub(subscription=known_args.input_subscription)
        )
        
        # Parse events
        parsed_events = (
            events
            | 'Parse Events' >> beam.ParDo(ParseEventFn()).with_outputs('dlq', main='main')
        )
        
        # Process main events
        predictions = (
            parsed_events.main
            | 'Enrich Events' >> beam.ParDo(EnrichEventFn())
            | 'Make Predictions' >> beam.ParDo(
                PredictFn(
                    model_path=known_args.model_path,
                    endpoint_id=known_args.endpoint_id
                )
            ).with_outputs('dlq', main='main')
        )
        
        # Write predictions to BigQuery
        _ = (
            predictions.main
            | 'Write to BigQuery' >> WriteToBigQuery(
                known_args.bq_table,
                schema=bq_schema,
                write_disposition=BigQueryDisposition.WRITE_APPEND,
                create_disposition=BigQueryDisposition.CREATE_NEVER
            )
        )
        
        # Write predictions to output Pub/Sub
        _ = (
            predictions.main
            | 'Format Output' >> beam.ParDo(FormatOutputFn())
            | 'Write to Pub/Sub' >> WriteToPubSub(topic=known_args.output_topic)
        )
        
        # Combine DLQ outputs
        dlq_messages = (
            (parsed_events.dlq, predictions.dlq)
            | 'Flatten DLQ' >> beam.Flatten()
        )
        
        # Write DLQ to BigQuery
        _ = (
            dlq_messages
            | 'Write DLQ to BigQuery' >> WriteToBigQuery(
                known_args.bq_dlq_table,
                schema=bq_dlq_schema,
                write_disposition=BigQueryDisposition.WRITE_APPEND,
                create_disposition=BigQueryDisposition.CREATE_NEVER
            )
        )


if __name__ == '__main__':
    logging.getLogger().setLevel(logging.INFO)
    run()
