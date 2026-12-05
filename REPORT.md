# CI/CD Pipeline Integration: Report

## Group Members
Deme Kalev (individual submission)

## GitHub Repository
https://github.com/DemetarKalev-1/cicd-pipeline-project

## Deployment Setup
**Environment:** Local Docker (Option A).

GitHub Actions runs on a GitHub-hosted `ubuntu-latest` runner, which already has Docker installed. The workflow builds the app image on the runner, then Terraform (kreuzwerker/docker provider) talks to the runner's own Docker socket to create the network, volume, Redis container and app container. No cloud credentials or repository secrets are needed. Terraform state is local to each run and is destroyed at the end of the job (`terraform destroy`), so every run starts clean.

## Verification Evidence

### Successful pipeline runs
| Run | Trigger | Change | Link |
|---|---|---|---|
| 1 | push to `main` | First commit, app version 1.0 | https://github.com/DemetarKalev-1/cicd-pipeline-project/actions/runs/47534892061 |
| 2 | push to `main` | `APP_VERSION` changed from 1.0 to 1.1 | https://github.com/DemetarKalev-1/cicd-pipeline-project/actions/runs/47535003199 |

### Requirement 1: Git/GitHub
The repository holds the app source (`app/`), the Terraform files (`terraform/`), the workflow (`.github/workflows/ci-cd.yml`) and the Dockerfile (`app/Dockerfile`).

_Screenshot: repository main page, `app/Dockerfile` and `.github/workflows/ci-cd.yml`._

### Requirement 2: Automated CI trigger
The workflow runs on push and pull_request to `main`. Both runs above started automatically from a push.

Push triggered run: https://github.com/DemetarKalev-1/cicd-pipeline-project/actions/runs/47535003199

_Screenshot: Actions tab showing both runs as pushed by DemetarKalev-1._

### Requirement 3: GitHub Actions (the builder)
The job checks out the code, runs the unit tests, builds the Docker image and runs `terraform apply`.

_Screenshot: run page with all steps green, with "Checkout repository", "Build Docker image" and "Terraform apply" opened._

### Requirement 4: Terraform (the deployer)
Terraform uses the kreuzwerker/docker provider to create the network, volume, Redis image, Redis container and app container. Both runs ended with `Apply complete! Resources: 5 added, 0 changed, 0 destroyed.`

_Screenshot: end of the "Terraform apply" log and the "Verify deployed infrastructure" step with `terraform output`._

### Requirement 5: Docker runtime
After Terraform finishes, the pipeline waits for both containers to report healthy, then runs the smoke test: `/health`, two calls to `/` and a direct read from Redis.

_Screenshot: "Smoke test" step log and the Job Summary of the run._

## Output from a successful run
Smoke test step from run 2:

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
