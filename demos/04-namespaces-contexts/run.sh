#!/usr/bin/env bash
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
source "$ROOT/scripts/common.sh"

NS1=team-a
NS2=team-b

kubectl get ns "$NS1" >/dev/null 2>&1 || kubectl create ns "$NS1"
kubectl get ns "$NS2" >/dev/null 2>&1 || kubectl create ns "$NS2"

kubectl -n "$NS1" apply -f "$HERE/pod-a.yaml"
kubectl -n "$NS2" apply -f "$HERE/pod-b.yaml"

echo "==> Without -n (defaults to 'default' ns)"
kubectl get pods || true

echo
echo "==> With -n"
kubectl -n "$NS1" get pod -o wide
kubectl -n "$NS2" get pod -o wide

echo
echo "==> Set default namespace in current context"
CTX=$(kubectl config current-context)
echo "Current context: $CTX"
kubectl config set-context "$CTX" --namespace="$NS1" >/dev/null
kubectl get pods

echo
echo "==> Switch default namespace again"
kubectl config set-context "$CTX" --namespace="$NS2" >/dev/null
kubectl get pods

echo
echo "==> Reset to default"
kubectl config set-context "$CTX" --namespace=default >/dev/null

echo "Done."
