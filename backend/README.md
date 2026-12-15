# Backend

Node API for Zuri Market. Listens on port **5000**; routes live under `/api`.

## Configuration

| Variable | Where it comes from | Secret? |
|---|---|---|
| `PORT` | ConfigMap `backend-config` | no |
| `NODE_ENV` | ConfigMap `backend-config` | no |
| TODO | run `grep -n "process.env" server.js` and list every variable here | TODO |

Secret values live in AWS Secrets Manager (`zuri/dev/backend`) and reach the pod as the Kubernetes Secret `backend-secrets`. Never put them in `.env` files that are tracked by Git.

## Run

```bash
npm ci
npm run dev        # development
npm start          # production
```

## Quality checks

```bash
npm run lint
npm test
npm audit --audit-level=high
```

CI runs the same commands on every pull request, followed by the quality gate.

## Endpoints

| Method | Path | Purpose |
|---|---|---|
| GET | `/api/health` | Liveness and readiness probe target (TODO: confirm it exists in `server.js`) |
| GET | `/metrics` | Prometheus metrics (TODO: confirm) |
| TODO | list the real `app.get/post` routes | |

## Container

- Image: `ghcr.io/mercyross/zuri-market-capstone-backend:sha-<commit>`
- Base: `node:22-alpine`, runs as non-root user
- Build: `docker build -t zuri-backend ./backend`

## Kubernetes

Manifests in `../k8s/backend/`: 2 replicas, rolling update with `maxUnavailable: 0`, readiness and liveness probes on `/api/health`, CPU and memory limits.