import json
from typing import Dict, Any

def lambda_handler(event: Dict[str, Any], context: Any) -> Dict[str, Any]:
    """
    Simple Lambda Authorizer
    Accepts any token that starts with 'Bearer demo-'
    """
    print(f"Authorizer - Event: {json.dumps(event)}")
    
    token = event.get('authorizationToken', '')
    method_arn = event.get('methodArn', '')
    
    print(f"Token: {token}")
    print(f"Method ARN: {method_arn}")
    
    # Simple validation - accept any token starting with "Bearer demo-"
    if token.startswith('Bearer demo-'):
        print("Token valid - allowing request")
        return generate_policy('demo-user', 'Allow', method_arn)
    else:
        print("Token invalid - denying request")
        return generate_policy('unauthorized', 'Deny', method_arn)


def generate_policy(principal_id: str, effect: str, resource: str) -> Dict[str, Any]:
    """Generate IAM policy for API Gateway"""
    # Replace specific resource with wildcard to allow all methods
    resource_parts = resource.split('/')
    resource_wildcard = '/'.join(resource_parts[:2] + ['*', '*', '*'])
    
    auth_response = {
        'principalId': principal_id,
        'policyDocument': {
            'Version': '2012-10-17',
            'Statement': [
                {
                    'Action': 'execute-api:Invoke',
                    'Effect': effect,
                    'Resource': resource_wildcard
                }
            ]
        },
        'context': {
            'user_id': 'demo-user-123',
            'role': 'developer'
        }
    }
    
    print(f"Generated policy: {json.dumps(auth_response)}")
    return auth_response