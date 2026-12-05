"""Small Flask web app that talks to a Redis container.

Deployed by Terraform (Docker provider) from a GitHub Actions pipeline.
"""
import os
import socket

from flask import Flask, jsonify
import redis

APP_VERSION = os.getenv("APP_VERSION", "dev")
REDIS_HOST = os.getenv("REDIS_HOST", "localhost")
REDIS_PORT = int(os.getenv("REDIS_PORT", "6379"))

app = Flask(__name__)


def get_redis():
    return redis.Redis(host=REDIS_HOST, port=REDIS_PORT, socket_connect_timeout=2, decode_responses=True)


@app.route("/")
def index():
    """Counts visits in Redis, which proves the two containers can talk."""
    visits = get_redis().incr("visits")
    return jsonify(
        message="CI/CD Pipeline Project: GitHub Actions + Terraform + Docker",
        visits=int(visits),
        version=APP_VERSION,
        container=socket.gethostname(),
    )


@app.route("/health")
def health():
    """Reports app health and whether Redis answers a PING."""
    try:
        redis_ok = bool(get_redis().ping())
    except redis.exceptions.RedisError:
        redis_ok = False
    status = "healthy" if redis_ok else "degraded"
    return jsonify(status=status, redis=redis_ok, version=APP_VERSION), (200 if redis_ok else 503)


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=int(os.getenv("PORT", "5000")))
