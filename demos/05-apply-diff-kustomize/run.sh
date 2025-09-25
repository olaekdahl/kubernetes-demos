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
  local svc=$1
  local local_port=$2
  local target_port=${3:-$local_port}
  if [[ -n "${PF_PID:-}" ]]; then
    kill "$PF_PID" >/dev/null 2>&1 || true
    wait "$PF_PID" 2>/dev/null || true
  fi
  kubectl -n "$NS" port-forward svc/"$svc" "$local_port:$target_port" >/tmp/pf-app.log 2>&1 &
  PF_PID=$!
  for i in {1..40}; do
    if curl -fs "http://127.0.0.1:${local_port}" >/dev/null; then
      return 0
    fi
    sleep 0.25
  done
  echo "Port-forward to svc/$svc did not become ready in time" >&2
  return 1
}

NS=demo-kustomize
kubectl get ns "$NS" >/dev/null 2>&1 || kubectl create ns "$NS"

echo "==> Base apply"
kubectl -n "$NS" apply -k "$HERE/base"
kubectl -n "$NS" rollout status deploy/app --timeout=120s

echo
echo "==> Show diff before applying overlay"
kubectl -n "$NS" diff -k "$HERE/overlays/blue" || true

echo
echo "==> Apply overlay"
kubectl -n "$NS" apply -k "$HERE/overlays/blue"
kubectl -n "$NS" rollout status deploy/app --timeout=120s

echo
echo "==> Verify version via port-forward"
trap '[[ -n "${PF_PID:-}" ]] && kill "$PF_PID" >/dev/null 2>&1 || true' EXIT
start_port_forward app 19090 8080
retry_curl http://127.0.0.1:19090

echo
echo "Done."
