from fastapi.testclient import TestClient

from app.main import app

client = TestClient(app)


def test_health_response_has_json_content_type_and_only_expected_fields() -> None:
    response = client.get("/api/health")

    assert response.status_code == 200
    assert response.headers["content-type"].startswith("application/json")
    assert set(response.json().keys()) == {"status"}


def test_unknown_route_returns_404_with_error_detail() -> None:
    response = client.get("/api/does-not-exist")

    assert response.status_code == 404
    assert "detail" in response.json()


def test_cors_allows_configured_local_origin() -> None:
    response = client.options(
        "/api/health",
        headers={
            "Origin": "http://localhost:5173",
            "Access-Control-Request-Method": "GET",
        },
    )

    assert response.status_code == 200
    assert response.headers.get("access-control-allow-origin") == "http://localhost:5173"


def test_cors_does_not_allow_arbitrary_origin() -> None:
    response = client.options(
        "/api/health",
        headers={
            "Origin": "https://evil.example",
            "Access-Control-Request-Method": "GET",
        },
    )

    assert response.headers.get("access-control-allow-origin") != "https://evil.example"
