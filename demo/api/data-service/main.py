import json
import os
from datetime import datetime, timedelta
from typing import Dict, Any
import random

def lambda_handler(event: Dict[str, Any], context: Any) -> Dict[str, Any]:
    """
    Data Service - Returns analytics and statistics data
    """
    print(f"Data Service - Event: {json.dumps(event)}")
    
    http_method = event.get('httpMethod', 'GET')
    path = event.get('path', '')
    
    # CORS preflight
    if http_method == 'OPTIONS':
        return cors_response(200, {})
    
    # Route: GET /api/data/statistics
    if 'statistics' in path and http_method == 'GET':
        return get_statistics()
    
    # Route: GET /api/data/activity
    elif 'activity' in path and http_method == 'GET':
        return get_activity()
    
    # Route: GET /api/data/metrics
    elif 'metrics' in path and http_method == 'GET':
        return get_metrics()
    
    # Route: GET /api/data/health
    elif 'health' in path and http_method == 'GET':
        return health_check()
    
    else:
        return cors_response(404, {"error": "Route not found", "path": path})


def get_statistics() -> Dict[str, Any]:
    """Return system statistics"""
    stats = {
        "total_users": 1247,
        "active_users": 892,
        "total_sessions": 3456,
        "avg_session_duration": "23.5 minutes",
        "total_requests": 45678,
        "success_rate": 98.5,
        "error_rate": 1.5,
        "uptime_percentage": 99.9
    }
    
    return cors_response(200, {
        "success": True,
        "data": stats,
        "timestamp": datetime.utcnow().isoformat()
    })


def get_activity() -> Dict[str, Any]:
    """Return recent activity data"""
    # Generate last 7 days of activity
    activities = []
    for i in range(7):
        date = datetime.utcnow() - timedelta(days=i)
        activities.append({
            "date": date.strftime("%Y-%m-%d"),
            "users": random.randint(800, 1000),
            "requests": random.randint(5000, 8000),
            "errors": random.randint(50, 150)
        })
    
    return cors_response(200, {
        "success": True,
        "data": activities,
        "period": "last_7_days",
        "timestamp": datetime.utcnow().isoformat()
    })


def get_metrics() -> Dict[str, Any]:
    """Return performance metrics"""
    metrics = {
        "api_response_time": {
            "avg": 145,
            "min": 23,
            "max": 456,
            "unit": "ms"
        },
        "database_query_time": {
            "avg": 67,
            "min": 12,
            "max": 234,
            "unit": "ms"
        },
        "cpu_usage": {
            "current": 45.6,
            "avg": 42.3,
            "max": 78.9,
            "unit": "%"
        },
        "memory_usage": {
            "current": 62.1,
            "avg": 58.7,
            "max": 85.4,
            "unit": "%"
        },
        "requests_per_minute": {
            "current": 234,
            "avg": 198,
            "max": 567
        }
    }
    
    return cors_response(200, {
        "success": True,
        "data": metrics,
        "timestamp": datetime.utcnow().isoformat()
    })


def health_check() -> Dict[str, Any]:
    """Health check endpoint"""
    return cors_response(200, {
        "service": "data-service",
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