"""Integration tests — real HTTP requests against a running server."""

import httpx


class TestHealthEndpoint:
    """Test the /health endpoint via real HTTP."""

    def test_health_returns_200(self, server_url):
        resp = httpx.get(f"{server_url}/health", timeout=5)
        assert resp.status_code == 200

    def test_health_returns_ok_status(self, server_url):
        resp = httpx.get(f"{server_url}/health", timeout=5)
        assert resp.json()["status"] == "ok"

    def test_health_response_is_json(self, server_url):
        resp = httpx.get(f"{server_url}/health", timeout=5)
        assert resp.headers["content-type"] == "application/json"
