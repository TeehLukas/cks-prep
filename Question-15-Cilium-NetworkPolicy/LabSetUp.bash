#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../scripts/lib.sh"
if ! kubectl get crd ciliumnetworkpolicies.cilium.io >/dev/null 2>&1; then
  info "Cilium is not the CNI here -> installing only the CiliumNetworkPolicy CRD (policies are validated, not enforced)"
  kubectl apply -f https://raw.githubusercontent.com/cilium/cilium/v1.18.6/pkg/k8s/apis/cilium.io/client/crds/v2/ciliumnetworkpolicies.yaml >/dev/null
  kubectl wait --for=condition=Established crd/ciliumnetworkpolicies.cilium.io --timeout=60s >/dev/null
fi
for ns in payments checkout; do kubectl create ns $ns --dry-run=client -o yaml | kubectl apply -f -; done
kubectl -n payments delete cnp --all >/dev/null 2>&1 || true
kubectl -n payments create deployment payments-api --image=nginx:1.27 --dry-run=client -o yaml | kubectl apply -f -
kubectl -n payments create deployment payments-db --image=nginx:1.27 --dry-run=client -o yaml | kubectl apply -f -
kubectl -n checkout create deployment checkout --image=nginx:1.27 --dry-run=client -o yaml | kubectl apply -f -
echo "✅ Lab 15 ready"
