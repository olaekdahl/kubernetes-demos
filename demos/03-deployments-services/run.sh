#!/usr/bin/env bash
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
source "$ROOT/scripts/common.sh"

retry_curl() {
  local url=$1
  local attempts=${2:-60}
  local delay=${3:-0.3}
  local output
  for ((i=1; i<=attempts; i++)); do
    if output=$(curl -fsS "$url" 2>/dev/null); then
      printf '%s' "$output"
      return 0
    fi
    sleep "$delay"
  done
  echo "Failed to reach $url after $attempts attempts" >&2
  return 1
}

start_port_forward() {
  if [[ -n "${PF_PID:-}" ]]; then
    kill "$PF_PID" >/dev/null 2>&1 || true
    wait "$PF_PID" 2>/dev/null || true
  fi
  kubectl -n "$NS" port-forward svc/web 18080:80 >/tmp/pf-web.log 2>&1 &
  PF_PID=$!
  for i in {1..40}; do
    if curl -fs http://127.0.0.1:18080 >/dev/null; then
      return 0
    fi
    sleep 0.25
  done
  echo "Port-forward to svc/web did not become ready in time" >&2
  return 1
}

NS=demo-deploy
kubectl get ns "$NS" >/dev/null 2>&1 || kubectl create ns "$NS"

kubectl -n "$NS" apply -f "$HERE/deployment.yaml"
kubectl -n "$NS" apply -f "$HERE/service.yaml"

echo "==> Wait for rollout"
kubectl -n "$NS" rollout status deploy/web --timeout=120s

echo
echo "==> Scale up then down"
kubectl -n "$NS" scale deploy/web --replicas=4
kubectl -n "$NS" get pods -o wide
sleep 2
kubectl -n "$NS" scale deploy/web --replicas=2

echo
echo "==> Port-forward and test"
trap '[[ -n "${PF_PID:-}" ]] && kill "$PF_PID" >/dev/null 2>&1 || true' EXIT
start_port_forward
retry_curl http://127.0.0.1:18080 | head -n 5

echo
echo "==> Rollout a new version (different index) and watch"
kubectl -n "$NS" apply -f "$HERE/deployment-v2.yaml"
kubectl -n "$NS" rollout status deploy/web --timeout=120s
start_port_forward
retry_curl http://127.0.0.1:18080 | head -n 5

echo
echo "Done."
