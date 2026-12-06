# CI/CD Pipeline Integration: Report

## Group Members

Demetar Kalev (individual submission)

## GitHub Repository

https://github.com/DemetarKalev-1/cicd-pipeline-project

## Deployment Setup

Environment: Local Docker (Option A).

GitHub Actions runs on a GitHub-hosted ubuntu-latest runner, which already has Docker installed. The workflow builds the app image on the runner, then Terraform (kreuzwerker/docker provider) talks to the runner's own Docker socket to create the network, volume, Redis container and app container. No cloud credentials or repository secrets are needed. Terraform state is local to each run and is destroyed at the end of the job (terraform destroy), so every run starts clean.

## Successful Pipeline Runs

Run 1 (push to main, first commit, app version 1.0):

https://github.com/DemetarKalev-1/cicd-pipeline-project/actions/runs/47534892061

Run 2 (push to main, APP_VERSION changed from 1.0 to 1.1):

https://github.com/DemetarKalev-1/cicd-pipeline-project/actions/runs/47535003199

The output below is copied from run 2.

## Requirement 1: Git/GitHub

The repository holds the app source (app/), the Dockerfile (app/Dockerfile), the Terraform files (terraform/) and the workflow (.github/workflows/ci-cd.yml).

![Repository file list](docs/repo.jpg)

## Requirement 2: Automated CI Trigger

The workflow runs on push and pull_request to main. Each push started a run automatically, and each run passed.

![Actions tab with push triggered runs](docs/actions.jpg)

![Run 2 triggered via push, status Success](docs/run2.jpg)

## Requirement 3: GitHub Actions (The Builder)

The job checks out the repository, runs the unit tests, builds the Docker image and runs terraform apply. Image build output:

![Run 2: every step green](docs/steps.jpg)

```
#12 naming to docker.io/library/cicd-app:9f653f1 done

IMAGE              ID             DISK USAGE   CONTENT SIZE   EXTRA
cicd-app:9f653f1   086881e1606d        191MB         46.2MB        
```

## Requirement 4: Terraform (The Deployer)

Terraform creates the network, volume, Redis image, Redis container and app container. Terraform apply log:

![Terraform apply step log](docs/apply.jpg)

At the end of the job:

```
Destroy complete! Resources: 5 destroyed.
```

## Requirement 5: Docker Runtime

After Terraform finishes, the pipeline waits until both containers report healthy and lists them:

![Verify deployed infrastructure step log](docs/verify.jpg)

It then runs the smoke test: /health, two calls to / and a direct read from Redis.

![Smoke test step log](docs/smoke.jpg)

Text of the smoke test output:

```
Waiting for http://localhost:8080/health ...
Health response:
{"redis":true,"status":"healthy","version":"1.1"}

Calling / twice to test app -> Redis communication ...
Visit 1: {"container":"93d07e859b79","message":"CI/CD Pipeline Project: GitHub Actions + Terraform + Docker","version":"1.1","visits":1}
Visit 2: {"container":"93d07e859b79","message":"CI/CD Pipeline Project: GitHub Actions + Terraform + Docker","version":"1.1","visits":2}
redis-cli GET visits (inside cicd-redis): 2
PASS: app is healthy and talking to Redis (visits 1 -> 2)
```

The Job Summary at the bottom of the run page repeats the Terraform outputs, docker ps and the HTTP responses:

![Job Summary of run 2](docs/summary.jpg)
