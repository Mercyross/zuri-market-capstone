# Zuri Market DevOps Capstone

One repository that takes a small web shop from a laptop to a running Kubernetes node on AWS, with automated checks, scanned images, remote Terraform state and no long-lived cloud keys.

**Live dev node:** `http://<NODE_PUBLIC_IP>/` (TODO: paste current IP from `terraform output public_ip`)

## Credits
Starter code: `Test-class2026/zuriapp-backend` and `Test-class2026/zuriapp-frontend`, imported as the `backend/` and `frontend/` folders.

## Architecture

```
Developer ── PR ──> GitHub Actions
                      ci.yml : install, lint, test, audit, quality gate
                      cd.yml : publish ─┐
                               infra   ─┼─> deploy
                                        │
 publish : build -> Trivy scan -> push to GHCR (sha-<commit>)
 infra   : OIDC -> terraform apply (S3 remote state)
 deploy  : OIDC -> SSM Run Command -> k3s on EC2 -> smoke test

AWS (eu-west-2)
  EC2 t3.medium, k3s ── Traefik ingress ──┬─ /api -> backend  (port 5000)
                                          └─ /    -> frontend (nginx)
  Secrets Manager: zuri/dev/backend  -> Kubernetes Secret (scripts/sync-secrets.sh)
  S3: Terraform state
```

| Folder | Purpose |
|---|---|
| `backend/` | Node API, Dockerfile, tests. See `backend/README.md` |
| `frontend/` | React + Vite app served by nginx. See `frontend/README.md` |
| `terraform/` | `bootstrap/` (state bucket), `modules/`, `environments/dev`, `environments/prod` |
| `k8s/` | Namespace, RBAC, ConfigMaps, Deployments, Services, Ingress |
| `scripts/` | `sync-secrets.sh`, health check, image helper |
| `.github/workflows/` | `ci.yml`, `cd.yml` |
| `docker-compose.yml` | Local run of both apps |

## Run it locally

Prerequisites: Docker with Compose, Node 22.

```bash
cp .env.example .env     # fill in values; never commit .env
docker compose up --build
```

- Frontend: http://localhost:5173 (TODO: confirm port in compose file)
- Backend: http://localhost:5000/api/health

## Deploy

Merge to `main`. `cd.yml` does everything:

1. **publish**: builds each image, fails on CRITICAL/HIGH vulnerabilities (Trivy), pushes `ghcr.io/mercyross/zuri-market-capstone-<app>:sha-<commit>`.
2. **infra**: assumes the AWS role through GitHub OIDC, runs `terraform apply` for `environments/dev`.
3. **deploy**: sends a rollout script to the node with SSM Run Command (no SSH, no inbound admin port), waits for rollouts, then curls `/api/health` and `/` from the runner.

## Security decisions

| Decision | Why |
|---|---|
| GitHub OIDC instead of AWS access keys | Nothing long-lived to leak. Role trusts only `main` of this repo, matched on the numeric account and repo IDs |
| Workflow permissions default to `contents: read` | Each job asks only for what it needs |
| Third-party actions pinned to commit SHA | Version tags can be rewritten (Trivy action compromise, March 2026) |
| Secrets in AWS Secrets Manager | No Secret manifest in Git |
| Pods run non-root, read-only filesystem, capabilities dropped (backend) | Limits blast radius |
| SSM instead of SSH | No open port 22, every command logged |
| Branch protection on `main` | Only reviewed code can assume the deploy role |

## Cost and teardown

- Single `t3.medium` running k3s (about US$1 to 1.50 per day). EKS would add about US$0.10 per hour for the control plane alone.
- AWS Budget alert at US$10 (TODO: screenshot).
- Destroy `prod` after capturing evidence: `cd terraform/environments/prod && terraform destroy`.
- Keep `dev` running until the presentation so the health-check history survives.

## Evidence checklist

| Rubric area (weight) | Evidence | Where | Done |
|---|---|---|---|
| Local deployment (20%) | `docker compose up` works from a clean clone | this README | TODO |
| Behaviour and communication (15%) | Backend tests, ingress routing `/api` vs `/` | `backend/README.md`, `kubectl get ingress` | TODO |
| Terraform and cloud (20%) | `terraform plan` reviewed in PR, remote state in S3 | PR link, screenshot | TODO |
| CI/CD (15%) | Green `cd` run, health check, failure report, teardown | Actions run link | TODO |
| Security, cost, safety (15%) | OIDC trust policy, no secrets in Git, budget, verified teardown | IAM screenshot, `git log -S` check | TODO |
| Documentation (15%) | This README, diagram, reflection | this file | TODO |

## Troubleshooting log

| Problem | Cause | Fix |
|---|---|---|
| `Not authorized to perform sts:AssumeRoleWithWebIdentity` | Trust policy `sub` did not match. GitHub sent `repo:Mercyross@<account-id>/zuri-market-capstone@<repo-id>:ref:refs/heads/main` | Updated the trust policy to the exact subject |
| `ImagePullBackOff` | GHCR packages were private | Set both packages to public |

## Reflection

TODO: what you would change with more time (ArgoCD so Git is the source of truth, separate read-only plan role for pull requests, HTTPS and a domain, Prometheus alerts).

