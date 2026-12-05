#!/usr/bin/env bash
# Smoke test: checks the app is up and that the app container really talks to Redis.
# Usage: scripts/smoke_test.sh [base_url] [redis_container]
set -euo pipefail

BASE_URL="${1:-http://localhost:8080}"
REDIS_CONTAINER="${2:-cicd-redis}"

echo "Waiting for ${BASE_URL}/health ..."
for i in $(seq 1 30); do
  if curl -fsS "${BASE_URL}/health" > /tmp/health.json 2>/dev/null; then
    break
  fi
  if [ "$i" -eq 30 ]; then
    echo "FAIL: /health never returned 200"
    exit 1
  fi
  sleep 2
done
echo "Health response:"
cat /tmp/health.json; echo

[ "$(jq -r .status /tmp/health.json)" = "healthy" ] || { echo "FAIL: status is not healthy"; exit 1; }
[ "$(jq -r .redis /tmp/health.json)" = "true" ] || { echo "FAIL: app cannot reach Redis"; exit 1; }

echo "Calling / twice to test app -> Redis communication ..."
curl -fsS "${BASE_URL}/" > /tmp/visit1.json
curl -fsS "${BASE_URL}/" > /tmp/visit2.json
echo "Visit 1: $(cat /tmp/visit1.json)"
echo "Visit 2: $(cat /tmp/visit2.json)"

V1=$(jq -r .visits /tmp/visit1.json)
V2=$(jq -r .visits /tmp/visit2.json)
if [ "$V2" -le "$V1" ]; then
  echo "FAIL: visits counter did not increase ($V1 -> $V2)"
  exit 1
fi

REDIS_VALUE=$(docker exec "${REDIS_CONTAINER}" redis-cli GET visits)
echo "redis-cli GET visits (inside ${REDIS_CONTAINER}): ${REDIS_VALUE}"
if [ "${REDIS_VALUE}" != "${V2}" ]; then
  echo "FAIL: Redis value (${REDIS_VALUE}) does not match app counter (${V2})"
  exit 1
fi

echo "PASS: app is healthy and talking to Redis (visits ${V1} -> ${V2})"
