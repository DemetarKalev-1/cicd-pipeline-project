import os
import sys

import pytest
import redis

sys.path.insert(0, os.path.dirname(os.path.dirname(__file__)))

import app as app_module  # noqa: E402


class FakeRedis:
    def __init__(self):
        self.counter = 0

    def incr(self, key):
        self.counter += 1
        return self.counter

    def ping(self):
        return True


class DownRedis:
    def ping(self):
        raise redis.exceptions.ConnectionError("down")


@pytest.fixture
def client(monkeypatch):
    fake = FakeRedis()
    monkeypatch.setattr(app_module, "get_redis", lambda: fake)
    return app_module.app.test_client()


def test_index_counts_visits(client):
    first = client.get("/").get_json()
    second = client.get("/").get_json()
    assert first["visits"] == 1
    assert second["visits"] == 2
    assert "version" in first and "container" in first


def test_health_ok(client):
    resp = client.get("/health")
    assert resp.status_code == 200
    assert resp.get_json() == {"status": "healthy", "redis": True, "version": app_module.APP_VERSION}


def test_health_degraded_when_redis_down(monkeypatch):
    monkeypatch.setattr(app_module, "get_redis", lambda: DownRedis())
    resp = app_module.app.test_client().get("/health")
    assert resp.status_code == 503
    assert resp.get_json()["status"] == "degraded"
