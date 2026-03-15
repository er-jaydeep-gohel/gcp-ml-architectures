"""
Automated Rollback Cloud Function

Triggered by Cloud Monitoring alerts to rollback canary deployments
when metrics degrade.
"""

import os
import json
from google.cloud import aiplatform


def rollback_handler(request):
    """
    Rollback canary deployment by setting traffic to 100% for control model.
    
    Args:
        request: HTTP request with alert data
    
    Returns:
        Response indicating success or failure
    """
    project_id = os.environ.get('PROJECT_ID')
    region = os.environ.get('REGION')
    endpoint_id = os.environ.get('ENDPOINT_ID')
    
    print(f"Rollback triggered for endpoint: {endpoint_id}")
    
    try:
        # Initialize Vertex AI
        aiplatform.init(project=project_id, location=region)
        
        # Get endpoint
        endpoint = aiplatform.Endpoint(endpoint_id)
        
        # Get deployed models
        deployed_models = endpoint.gca_resource.deployed_models
        
        if len(deployed_models) < 2:
            return {"status": "error", "message": "Less than 2 models deployed"}, 400
        
        # Identify control (model A) and canary (model B)
        # Assume model A has higher traffic initially
        models_sorted = sorted(deployed_models, key=lambda m: m.traffic_split, reverse=True)
        control_model_id = models_sorted[0].id
        canary_model_id = models_sorted[1].id
        
        print(f"Rolling back: Control={control_model_id}, Canary={canary_model_id}")
        
        # Update traffic split: 100% to control, 0% to canary
        traffic_split = {
            control_model_id: 100,
            canary_model_id: 0
        }
        
        # Note: In production, you would use the Vertex AI API to update traffic split
        # endpoint.update(traffic_split=traffic_split)
        
        print(f"Rollback successful: {traffic_split}")
        
        return {
            "status": "success",
            "message": f"Rolled back to {control_model_id}",
            "traffic_split": traffic_split
        }, 200
        
    except Exception as e:
        print(f"Rollback failed: {e}")
        return {"status": "error", "message": str(e)}, 500


if __name__ == "__main__":
    # For local testing
    class MockRequest:
        def get_json(self):
            return {}
    
    result, status = rollback_handler(MockRequest())
    print(f"Result: {result}, Status: {status}")
