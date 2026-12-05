# CI/CD Pipeline Integration: Report

## Group Members
Deme Kalev (individual submission)

## GitHub Repository
https://github.com/DemetarKalev-1/cicd-pipeline-project

## Deployment Setup
**Environment:** Local Docker (Option A).

GitHub Actions runs on a GitHub-hosted `ubuntu-latest` runner, which already has Docker installed. The workflow builds the app image on the runner, then Terraform (kreuzwerker/docker provider) talks to the runner's own Docker socket to create the network, volume, Redis container and app container. No cloud credentials or repository secrets are needed. Terraform state is local to each run and is destroyed at the end of the job (`terraform destroy`), so every run starts clean.

## Verification Evidence

Replace the placeholders below with your screenshots and the links to your runs.

### Requirement 1: Git/GitHub
Screenshot: the repo main page showing `app/`, `terraform/`, `scripts/`, `.github/workflows/`, `README.md`. Also show `app/Dockerfile` and `.github/workflows/ci-cd.yml`.

### Requirement 2: Automated CI trigger
Screenshot: Actions tab showing a run whose event is `push` (the event appears under the run title, for example "push" by your username). Link to the push triggered run: `<paste run URL>`

### Requirement 3: GitHub Actions (the builder)
Screenshot: the successful run page with all steps green. Open the steps "Checkout repository", "Build Docker image" (shows the `docker images` output) and "Terraform apply".

### Requirement 4: Terraform (the deployer)
Screenshot: the "Terraform apply" step log ending in `Apply complete! Resources: 5 added`, and the "Verify deployed infrastructure" step showing `terraform output`.

### Requirement 5: Docker runtime
Screenshot: the "Smoke test" step log showing `/health` returning healthy, the visits counter going 1 to 2, and the final `PASS` line. Also screenshot the Job Summary at the bottom of the run page (Terraform outputs, `docker ps`, HTTP responses).

## Output from a successful run

```
<paste the Smoke test step output here>
```
