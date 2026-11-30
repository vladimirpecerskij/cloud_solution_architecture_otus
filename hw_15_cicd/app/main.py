import json
from datetime import datetime, timezone


def calculate_health_status(cpu_load: float, memory_load: float) -> dict:
    if not (0.0 <= cpu_load <= 100.0 and 0.0 <= memory_load <= 100.0):
        raise ValueError("Metrics must be between 0 and 100")
    status = "HEALTHY" if cpu_load < 85.0 and memory_load < 90.0 else "DEGRADED"
    return {
        "service": "otus-cloud-app",
        "version": "1.0.0",
        "status": status,
        "cpu_load": cpu_load,
        "memory_load": memory_load,
        "timestamp": datetime.now(timezone.utc).isoformat()
    }


def handler(event, context):
    body = calculate_health_status(cpu_load=24.5, memory_load=41.0)
    return {
        "statusCode": 200,
        "headers": {"Content-Type": "application/json"},
        "body": json.dumps(body)
    }
