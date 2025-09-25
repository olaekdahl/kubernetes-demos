#!/usr/bin/env bash
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
source "$ROOT/scripts/common.sh"

NS=demo-basics
kubectl get ns "$NS" >/dev/null 2>&1 || kubectl create ns "$NS"

kubectl -n "$NS" apply -f "$HERE/pod.yaml"
kubectl -n "$NS" apply -f "$HERE/configmap.yaml"
kubectl -n "$NS" apply -f "$HERE/secret.yaml"
kubectl -n "$NS" wait --for=condition=Ready pod/demo --timeout=90s >/dev/null

echo "==> Get"
kubectl -n "$NS" get all
kubectl -n "$NS" get cm,secret

echo
echo "==> Describe"
kubectl -n "$NS" describe pod demo

echo
echo "==> Logs & Exec"
kubectl -n "$NS" logs demo --tail=10 || true
kubectl -n "$NS" exec demo -- env | grep DEMO_
kubectl -n "$NS" exec demo -- sh -c 'echo hello from inside > /tmp/hi.txt && cat /tmp/hi.txt'

echo
echo "==> kubectl cp (copy a file out and back)"
kubectl -n "$NS" cp demo:/tmp/hi.txt /tmp/hi.txt
echo "Host copy:"
cat /tmp/hi.txt
echo "Change & copy back:"
echo "changed on host" > /tmp/hi.txt
kubectl -n "$NS" cp /tmp/hi.txt demo:/tmp/hi.txt
kubectl -n "$NS" exec demo -- cat /tmp/hi.txt

echo
echo "Done."
