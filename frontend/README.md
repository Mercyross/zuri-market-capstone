# Frontend

React + Vite storefront, built to static files and served by nginx.

## Configuration

Vite reads `VITE_*` variables **at build time**, so they are Docker build arguments, not Kubernetes ConfigMap values. Changing one means rebuilding the image.

| Variable | Purpose | Value in CI |
|---|---|---|
| `VITE_API_URL` | Base URL of the API | empty, so the browser calls `/api` on the same host through the ingress |
| `VITE_STORE_NAME` | Store display name (TODO: confirm used) | TODO |

## Run

```bash
npm install        # commit package-lock.json afterwards
npm run dev        # Vite dev server on 5173
npm run build      # output in dist/
npm run preview
```

The starter has no `start`, `lint` or `test` scripts. Add `lint` and `test` (Phase 2) so CI can call them.

## Container

- Multi-stage build: `node:22-alpine` builds, nginx serves `dist/`
- Image: `ghcr.io/mercyross/zuri-market-capstone-frontend:sha-<commit>`
- Build: `docker build --build-arg VITE_API_URL= -t zuri-frontend ./frontend`
- nginx must listen on **8080** to match the Kubernetes manifests (TODO: check `nginx.conf` and the Dockerfile `EXPOSE`; if it listens on 80, change `containerPort` and the ConfigMap to match)

## Kubernetes

Manifests in `../k8s/frontend/`: 2 replicas, nginx config mounted from ConfigMap `frontend-nginx` with a `try_files` fallback so client-side routes work on refresh.