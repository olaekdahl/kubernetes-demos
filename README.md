# kubectl Demos (with kind)

A set of **runnable** demos that start from **curling the Kubernetes API server** in a kind cluster and build up to everyday kubectl workflows.

## Prerequisites
- Docker (or another container runtime compatible with kind)
- `kind` v0.20+
- `kubectl` v1.28+
- `jq` and `curl` (host tools)
- macOS, Linux, or WSL2 on Windows

> These demos create and destroy a local kind cluster named **`kubectl-demos`** so they won't impact your other clusters.

## Quick start
```bash
# 1) Create cluster
make kind-up

# 2) Run the demos in order
make demo-01
make demo-02
make demo-03
make demo-04
make demo-05

# 3) Tear down
make kind-down
```

Each `demo-XX` target is idempotent and safe to re-run.

## Demos

### 01 - Curl the API server (two ways)
- Inside a pod using a **service account token** and the cluster **CA**.
- From the host via `kubectl proxy`.
What you’ll learn: the raw REST endpoint layout (`/api`, `/apis`, resource groups/versions), authentication concepts, and why `kubectl` is just a REST client.

### 02 - kubectl basics
Create pods, configmaps, and secrets. Use `get`, `describe`, `logs`, `exec`, and `cp` to interact with workloads.

### 03 - Deployments & Services
Declaratively apply a Deployment and Service, scale, watch rollouts, port-forward, and test from the host.

### 04 - Namespaces & contexts
Work with multiple namespaces, set defaults, and avoid “namespace gotchas”.

### 05 - Apply, diff & Kustomize
Use `kubectl diff` safely, then layer small changes with Kustomize overlays.

---

## Cleanup
```bash
make kind-down
```

## Troubleshooting
- If `kubectl` can’t find the cluster: ensure `kind get clusters` lists `kubectl-demos`.
- If image pulls are slow, try: `docker system prune -f` (careful: removes unused images/containers).
