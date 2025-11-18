import json
import os
from datetime import datetime
from typing import Dict, Any

def lambda_handler(event: Dict[str, Any], context: Any) -> Dict[str, Any]:
    """
    User Service - Simple service that returns user information
    """
    print(f"User Service - Event: {json.dumps(event)}")
    
    http_method = event.get('httpMethod', 'GET')
    path = event.get('path', '')
    
    # CORS preflight
    if http_method == 'OPTIONS':
        return cors_response(200, {})
    
    # Route: GET /api/users/profile
    if 'profile' in path and http_method == 'GET':
        return get_user_profile()
    
    # Route: GET /api/users/list
    elif 'list' in path and http_method == 'GET':
        return get_user_list()
    
    # Route: GET /api/users/health
    elif 'health' in path and http_method == 'GET':
        return health_check()
    
    else:
        return cors_response(404, {"error": "Route not found", "path": path})


def get_user_profile() -> Dict[str, Any]:
    """Return current user profile"""
    user_profile = {
        "user_id": "demo-user-123",
        "name": "John Demo",
        "email": "john.demo@example.com",
        "role": "Developer",
        "department": "Engineering",
        "status": "active",
        "last_login": datetime.utcnow().isoformat(),
        "preferences": {
            "theme": "light",
            "notifications": True
        }
    }
    
    return cors_response(200, {
        "success": True,
        "data": user_profile,
        "timestamp": datetime.utcnow().isoformat()
    })


def get_user_list() -> Dict[str, Any]:
    """Return list of users"""
    users = [
        {
            "id": "user-001",
            "name": "Alice Johnson",
            "email": "alice@example.com",
            "role": "Admin",
            "status": "active"
        },
        {
            "id": "user-002",
            "name": "Bob Smith",
            "email": "bob@example.com",
            "role": "Developer",
            "status": "active"
        },
        {
            "id": "user-003",
            "name": "Carol White",
            "email": "carol@example.com",
            "role": "Manager",
            "status": "active"
        },
        {
            "id": "user-004",
            "name": "David Brown",
            "email": "david@example.com",
            "role": "Developer",
            "status": "inactive"
        }
    ]
    
    return cors_response(200, {
        "success": True,
        "data": users,
        "count": len(users),
        "timestamp": datetime.utcnow().isoformat()
    })


def health_check() -> Dict[str, Any]:
    """Health check endpoint"""
    return cors_response(200, {
        "service": "user-service",
        "status": "healthy",
        "version": "1.0.0",
        "environment": os.environ.get('ENVIRONMENT', 'dev'),
        "timestamp": datetime.utcnow().isoformat()
    })


def cors_response(status_code: int, body: Dict[str, Any]) -> Dict[str, Any]:
    """Create response with CORS headers"""
    return {
        "statusCode": status_code,
        "headers": {
            "Content-Type": "application/json",
            "Access-Control-Allow-Origin": "*",
            "Access-Control-Allow-Methods": "GET, POST, PUT, DELETE, OPTIONS",
            "Access-Control-Allow-Headers": "Content-Type, Authorization, X-Requested-With"
        },
        "body": json.dumps(body, default=str)
    }