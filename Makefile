SHELL := /usr/bin/env bash

CLUSTER := kubectl-demos
KUBECONFIG := $(HOME)/.kube/config

.PHONY: kind-up kind-down cluster-info demos demo-01 demo-02 demo-03 demo-04 demo-05

kind-up:
	set -euo pipefail; \
	if ! command -v kind >/dev/null; then echo "kind is required"; exit 1; fi; \
	if ! command -v kubectl >/dev/null; then echo "kubectl is required"; exit 1; fi; \
	kind get clusters | grep -q "^$(CLUSTER)$$" || kind create cluster --name $(CLUSTER) --config kind/kind.yaml --wait 5m || (echo "\nRetrying with single-node cluster..."; kind delete cluster --name $(CLUSTER) || true; kind create cluster --name $(CLUSTER) --image kindest/node:v1.30.0 --wait 5m); \
	kubectl cluster-info

kind-down:
	-kind delete cluster --name $(CLUSTER)

cluster-info:
	kubectl cluster-info
	kubectl get nodes -o wide

demo-01:
	bash demos/01-curl-apiserver/run.sh

demo-02:
	bash demos/02-kubectl-basics/run.sh

demo-03:
	bash demos/03-deployments-services/run.sh

demo-04:
	bash demos/04-namespaces-contexts/run.sh

demo-05:
	bash demos/05-apply-diff-kustomize/run.sh
