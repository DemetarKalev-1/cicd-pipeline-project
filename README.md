# CI/CD Pipeline Integration

![CI/CD Pipeline](https://github.com/DemetarKalev-1/cicd-pipeline-project/actions/workflows/ci-cd.yml/badge.svg)

A small Flask + Redis app deployed to Docker by Terraform, with the whole build, deploy and test flow automated by GitHub Actions. The goal is to show Git/GitHub, GitHub Actions, Terraform and Docker working together.

## How it works

```
git push  ->  GitHub Actions  ->  pytest  ->  docker build  ->  terraform apply
                                                                      |
                                      app container <-> redis container (shared network + volume)
                                                                      |
                                              smoke test  ->  terraform destroy
```

1. A push or pull request to `main` triggers `.github/workflows/ci-cd.yml`.
2. The workflow runs unit tests and builds the image `cicd-app:<commit sha>`.
3. Terraform (kreuzwerker/docker provider) creates a network, a volume, a Redis container and the app container.
4. `scripts/smoke_test.sh` checks `/health`, calls `/` twice to prove the visit counter in Redis increases, and reads the value straight from Redis.
5. The runner is cleaned up with `terraform destroy`.

## Repo layout

| Path | Purpose |
|---|---|
| `app/` | Flask app, Dockerfile, unit tests |
| `terraform/` | Docker infrastructure (`versions.tf`, `variables.tf`, `main.tf`, `outputs.tf`) |
| `scripts/` | `smoke_test.sh`, `local_deploy.sh` |
| `.github/workflows/ci-cd.yml` | The pipeline |

## Deploy and test locally

Needs Docker running, Terraform, Python 3, curl and jq (use Git Bash or WSL on Windows).

```bash
bash scripts/local_deploy.sh
curl http://localhost:8080/health
curl http://localhost:8080/
# clean up
cd terraform && terraform destroy -auto-approve
```

## Run the pipeline

Push to `main`, open a pull request, or use **Actions > CI/CD Pipeline > Run workflow**. Each run prints a Job Summary with the Terraform outputs, `docker ps` and the HTTP responses.
