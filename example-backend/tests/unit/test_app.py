"""Unit tests for the health endpoint function."""

import pytest

from app import health


class TestHealth:
    """Test the health function directly."""

    @pytest.mark.asyncio
    async def test_returns_ok_status(self):
        result = await health()
        assert result == {"status": "ok"}

    @pytest.mark.asyncio
    async def test_returns_dict(self):
        result = await health()
        assert isinstance(result, dict)

    @pytest.mark.asyncio
    async def test_has_status_key(self):
        result = await health()
        assert "status" in result
