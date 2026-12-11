from fastapi.testclient import TestClient

from app.main import app


client = TestClient(app)


def test_root_returns_running_status():
    response = client.get("/")

    assert response.status_code == 200

    payload = response.json()

    assert payload["application"] == "KOTEYO"
    assert payload["service"] == "backend-api"
    assert payload["version"] == "0.1.0"
    assert payload["environment"] == "development"
    assert payload["status"] == "running"


def test_health_returns_healthy_status():
    response = client.get("/health")

    assert response.status_code == 200

    payload = response.json()

    assert payload["status"] == "healthy"
    assert payload["service"] == "koteyo-api"
    assert payload["environment"] == "development"


def test_openapi_contains_system_routes():
    response = client.get("/openapi.json")

    assert response.status_code == 200

    payload = response.json()

    assert payload["info"]["title"] == "KOTEYO API"
    assert payload["info"]["version"] == "0.1.0"
    assert "/" in payload["paths"]
    assert "/health" in payload["paths"]