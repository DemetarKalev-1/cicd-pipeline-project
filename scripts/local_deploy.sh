#!/usr/bin/env bash
# Runs the same flow as the GitHub Actions pipeline on your own machine.
# Needs: Docker running, Terraform, curl, jq. On Windows, run in Git Bash or WSL.
set -euo pipefail
cd "$(dirname "$0")/.."

TAG="${1:-local}"

echo "==> Unit tests"
(cd app && pip install -q -r requirements-dev.txt && python -m pytest -q)

echo "==> Build image cicd-app:${TAG}"
docker build -t "cicd-app:${TAG}" app

echo "==> Terraform apply"
cd terraform
terraform init -input=false
terraform apply -auto-approve -input=false -var "image_tag=${TAG}"
cd ..

echo "==> Smoke test"
bash scripts/smoke_test.sh http://localhost:8080 cicd-redis
docker ps

echo "Done. Clean up with:  cd terraform && terraform destroy -auto-approve"
