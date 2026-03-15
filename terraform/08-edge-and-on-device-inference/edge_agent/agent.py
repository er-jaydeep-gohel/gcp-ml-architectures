#!/usr/bin/env python3
"""
Edge Agent for On-Device ML Inference

This agent runs on edge devices and:
1. Downloads TFLite models from Cloud Storage
2. Runs inference using TensorFlow Lite
3. Buffers logs and uploads to BigQuery
4. Sends telemetry to Pub/Sub
5. Handles model updates with zero downtime
"""

import os
import sys
import time
import json
import logging
import hashlib
from datetime import datetime
from pathlib import Path
import threading
import queue

import tensorflow as tf
from google.cloud import storage
from google.cloud import bigquery
from google.cloud import pubsub_v1


class EdgeAgent:
    """Edge ML Inference Agent"""
    
    def __init__(self, config):
        self.config = config
        self.project_id = config['project_id']
        self.device_id = config['device_id']
        self.registry_id = config['registry_id']
        self.region = config['region']
        
        # Initialize clients
        self.storage_client = storage.Client(project=self.project_id)
        self.bq_client = bigquery.Client(project=self.project_id)
        self.publisher = pubsub_v1.PublisherClient()
        
        # Model state
        self.current_model = None
        self.model_version = None
        self.interpreter = None
        
        # Log buffer
        self.log_buffer = queue.Queue(maxsize=1000)
        self.metrics_buffer = queue.Queue(maxsize=100)
        
        # Start background threads
        self.start_background_tasks()
        
        logging.info(f"Edge Agent initialized for device {self.device_id}")
    
    def start_background_tasks(self):
        """Start background threads"""
        # Model sync thread
        sync_thread = threading.Thread(target=self.model_sync_loop, daemon=True)
        sync_thread.start()
        
        # Log upload thread
        upload_thread = threading.Thread(target=self.log_upload_loop, daemon=True)
        upload_thread.start()
        
        # Metrics thread
        metrics_thread = threading.Thread(target=self.metrics_loop, daemon=True)
        metrics_thread.start()
    
    def model_sync_loop(self):
        """Periodically check for model updates"""
        while True:
            try:
                self.check_model_updates()
            except Exception as e:
                logging.error(f"Model sync error: {e}")
            
            time.sleep(self.config.get('sync_interval_seconds', 300))
    
    def check_model_updates(self):
        """Check for new model versions"""
        bucket_name = self.config['tflite_bucket']
        model_prefix = self.config.get('model_prefix', 'models/')
        
        bucket = self.storage_client.bucket(bucket_name)
        blobs = list(bucket.list_blobs(prefix=model_prefix))
        
        if not blobs:
            logging.warning("No models found in bucket")
            return
        
        # Get latest model
        latest_blob = max(blobs, key=lambda b: b.updated)
        latest_version = latest_blob.name.split('/')[-1].replace('.tflite', '')
        
        if latest_version != self.model_version:
            logging.info(f"New model version available: {latest_version}")
            self.download_and_load_model(latest_blob, latest_version)
    
    def download_and_load_model(self, blob, version):
        """Download and hot-swap model"""
        try:
            # Download model
            model_path = f"/tmp/model_{version}.tflite"
            blob.download_to_filename(model_path)
            
            # Verify signature if enabled
            if self.config.get('verify_signature', True):
                if not self.verify_model_signature(model_path):
                    logging.error("Model signature verification failed")
                    return
            
            # Load new interpreter
            new_interpreter = tf.lite.Interpreter(model_path=model_path)
            new_interpreter.allocate_tensors()
            
            # Hot-swap (atomic operation)
            old_interpreter = self.interpreter
            self.interpreter = new_interpreter
            self.model_version = version
            self.current_model = model_path
            
            logging.info(f"Model updated to version {version}")
            
            # Clean up old model
            if old_interpreter:
                del old_interpreter
            
        except Exception as e:
            logging.error(f"Failed to load model: {e}")
            # Rollback handled automatically (old interpreter still active)
    
    def verify_model_signature(self, model_path):
        """Verify model cryptographic signature"""
        # Placeholder for signature verification
        # In production, use KMS to verify signature
        return True
    
    def run_inference(self, input_data):
        """Run inference on input data"""
        if not self.interpreter:
            raise RuntimeError("No model loaded")
        
        start_time = time.time()
        
        try:
            # Get input/output details
            input_details = self.interpreter.get_input_details()
            output_details = self.interpreter.get_output_details()
            
            # Set input tensor
            self.interpreter.set_tensor(input_details[0]['index'], input_data)
            
            # Run inference
            self.interpreter.invoke()
            
            # Get output
            output_data = self.interpreter.get_tensor(output_details[0]['index'])
            
            latency_ms = int((time.time() - start_time) * 1000)
            
            # Log inference
            self.log_inference(input_data, output_data, latency_ms)
            
            return output_data, latency_ms
            
        except Exception as e:
            logging.error(f"Inference failed: {e}")
            raise
    
    def log_inference(self, input_data, output_data, latency_ms):
        """Buffer inference log"""
        log_entry = {
            'device_id': self.device_id,
            'inference_id': hashlib.md5(str(time.time()).encode()).hexdigest(),
            'model_version': self.model_version,
            'input_type': 'image',
            'prediction': float(output_data[0][0]),
            'confidence': float(output_data[0][0]),
            'latency_ms': latency_ms,
            'inference_timestamp': datetime.utcnow().isoformat(),
            'uploaded_timestamp': datetime.utcnow().isoformat()
        }
        
        try:
            self.log_buffer.put_nowait(log_entry)
        except queue.Full:
            logging.warning("Log buffer full, dropping log entry")
    
    def log_upload_loop(self):
        """Upload buffered logs to BigQuery"""
        while True:
            try:
                logs = []
                while len(logs) < 100 and not self.log_buffer.empty():
                    logs.append(self.log_buffer.get_nowait())
                
                if logs:
                    self.upload_logs_to_bigquery(logs)
                
            except Exception as e:
                logging.error(f"Log upload error: {e}")
            
            time.sleep(60)  # Upload every minute
    
    def upload_logs_to_bigquery(self, logs):
        """Upload logs to BigQuery"""
        table_id = f"{self.project_id}.{self.config['bq_dataset']}.{self.config['bq_table']}"
        
        errors = self.bq_client.insert_rows_json(table_id, logs)
        
        if errors:
            logging.error(f"BigQuery insert errors: {errors}")
        else:
            logging.info(f"Uploaded {len(logs)} log entries to BigQuery")
    
    def metrics_loop(self):
        """Collect and send device metrics"""
        while True:
            try:
                metrics = self.collect_metrics()
                self.send_telemetry(metrics)
            except Exception as e:
                logging.error(f"Metrics error: {e}")
            
            time.sleep(60)  # Send metrics every minute
    
    def collect_metrics(self):
        """Collect device metrics"""
        import psutil
        
        return {
            'device_id': self.device_id,
            'model_version': self.model_version or 'none',
            'cpu_usage_percent': psutil.cpu_percent(),
            'memory_usage_mb': int(psutil.virtual_memory().used / 1024 / 1024),
            'disk_usage_percent': psutil.disk_usage('/').percent,
            'temperature_celsius': self.get_temperature(),
            'uptime_seconds': int(time.time() - psutil.boot_time()),
            'metric_timestamp': datetime.utcnow().isoformat()
        }
    
    def get_temperature(self):
        """Get device temperature (platform-specific)"""
        try:
            # Raspberry Pi
            with open('/sys/class/thermal/thermal_zone0/temp', 'r') as f:
                temp = float(f.read().strip()) / 1000.0
                return temp
        except:
            return 0.0
    
    def send_telemetry(self, metrics):
        """Send telemetry to Pub/Sub"""
        topic_path = self.publisher.topic_path(
            self.project_id,
            self.config['telemetry_topic']
        )
        
        message_data = json.dumps(metrics).encode('utf-8')
        future = self.publisher.publish(topic_path, message_data)
        future.result()
        
        logging.debug(f"Sent telemetry: {metrics}")


def main():
    logging.basicConfig(level=logging.INFO)
    
    config = {
        'project_id': os.environ.get('PROJECT_ID'),
        'device_id': os.environ.get('DEVICE_ID', 'edge-device-001'),
        'registry_id': os.environ.get('REGISTRY_ID'),
        'region': os.environ.get('REGION', 'us-central1'),
        'tflite_bucket': os.environ.get('TFLITE_BUCKET'),
        'bq_dataset': os.environ.get('BQ_DATASET'),
        'bq_table': os.environ.get('BQ_TABLE', 'inference_logs'),
        'telemetry_topic': os.environ.get('TELEMETRY_TOPIC'),
        'sync_interval_seconds': int(os.environ.get('SYNC_INTERVAL_SECONDS', '300')),
        'verify_signature': os.environ.get('VERIFY_SIGNATURE', 'true').lower() == 'true'
    }
    
    agent = EdgeAgent(config)
    
    print(f"Edge Agent running for device {config['device_id']}")
    print("Press Ctrl+C to stop")
    
    try:
        while True:
            time.sleep(1)
    except KeyboardInterrupt:
        print("\nShutting down...")


if __name__ == '__main__':
    main()
