#!/usr/bin/env bash
set -euo pipefail

need() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "Missing dependency: $1" >&2
    exit 1
  fi
}

need kubectl
need jq
need curl

# Ensure we're pointing at the right cluster
if ! kubectl config get-clusters | grep -q "^kind-kubectl-demos$"; then
  echo "Kubeconfig not pointing at kind-kubectl-demos. Run: make kind-up" >&2
  exit 1
fi
