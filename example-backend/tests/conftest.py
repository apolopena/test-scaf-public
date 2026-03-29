"""Shared fixtures for example-backend tests."""

import subprocess
import sys
import time
from pathlib import Path

import httpx
import pytest

# Path setup — find component root
COMPONENT_DIR = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(COMPONENT_DIR))


@pytest.fixture(scope="session")
def server_url():
    """Start uvicorn server, yield its URL, tear down after all tests."""
    port = 18765
    url = f"http://127.0.0.1:{port}"

    proc = subprocess.Popen(
        [
            sys.executable,
            "-m",
            "uvicorn",
            "app:app",
            "--host",
            "127.0.0.1",
            "--port",
            str(port),
        ],
        cwd=str(COMPONENT_DIR),
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
    )

    # Wait for server to be ready
    for _ in range(50):
        try:
            resp = httpx.get(f"{url}/health", timeout=0.5)
            if resp.status_code == 200:
                break
        except httpx.ConnectError:
            time.sleep(0.1)
    else:
        proc.terminate()
        raise RuntimeError("Server did not start in time")

    yield url

    proc.terminate()
    proc.wait(timeout=5)
