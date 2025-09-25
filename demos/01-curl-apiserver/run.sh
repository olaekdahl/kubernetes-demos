#!/usr/bin/env bash
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
source "$ROOT/scripts/common.sh"

NS=demo-curl
kubectl get ns "$NS" >/dev/null 2>&1 || kubectl create ns "$NS"

# 1) Inside the cluster: use a pod with the default service account
kubectl -n "$NS" apply -f "$HERE/pod-curl.yaml"
kubectl -n "$NS" wait --for=condition=Ready pod/curl -o jsonpath='{.status.phase}' --timeout=90s >/dev/null

echo
echo "==> Curl from INSIDE the cluster using service account token + CA"
kubectl -n "$NS" exec curl -- sh -ceu '
  echo "Token path: /var/run/secrets/kubernetes.io/serviceaccount/token"
  API="https://kubernetes.default.svc"
  CACERT="/var/run/secrets/kubernetes.io/serviceaccount/ca.crt"
  TOK=$(cat /var/run/secrets/kubernetes.io/serviceaccount/token)
  echo "GET $API/api"
  curl -sS --cacert "$CACERT" -H "Authorization: Bearer $TOK" "$API/api" | jq .
  echo
  echo "GET $API/apis"
  curl -sS --cacert "$CACERT" -H "Authorization: Bearer $TOK" "$API/apis" | jq ".groups[0:5]"
'

# 2) From the host via kubectl proxy (no TLS hassle)
echo
echo "==> Curl from HOST via kubectl proxy"
kubectl proxy --port=8001 >/tmp/kubectl-proxy.log 2>&1 &
PROXY_PID=$!
trap "kill $PROXY_PID >/dev/null 2>&1 || true" EXIT

# Wait for proxy to be ready
for i in {1..20}; do
  if curl -fsS http://127.0.0.1:8001/version >/dev/null; then break; fi
  sleep 0.3
done

echo "GET http://127.0.0.1:8001/api"
curl -sS http://127.0.0.1:8001/api | jq .
echo
echo "GET http://127.0.0.1:8001/apis/apps/v1"
curl -sS http://127.0.0.1:8001/apis/apps/v1 | jq '.resources | map(select(.namespaced==true)) | .[0:5]'

echo
echo "Done. (Proxy PID: $PROXY_PID)"
