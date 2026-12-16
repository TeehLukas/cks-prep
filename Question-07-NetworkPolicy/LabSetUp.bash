#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../scripts/lib.sh"
for ns in prod data dev; do
  kubectl create ns $ns --dry-run=client -o yaml | kubectl apply -f -
  kubectl label ns $ns env=$ns --overwrite
  kubectl -n $ns delete networkpolicy --all >/dev/null
done
kubectl -n data create deployment db --image=nginx:1.27 --dry-run=client -o yaml | kubectl apply -f -
kubectl -n data expose deployment db --port 80 --dry-run=client -o yaml | kubectl apply -f -
kubectl -n prod create deployment web --image=nginx:1.27 --dry-run=client -o yaml | kubectl apply -f -
kubectl -n prod expose deployment web --port 80 --dry-run=client -o yaml | kubectl apply -f -
for ns in prod dev; do
  kubectl -n $ns run client --image=busybox:1.36 --command -- sh -c "sleep 1d" 2>/dev/null || true
done
kubectl -n data rollout status deploy db --timeout=120s >/dev/null || true
kubectl -n prod rollout status deploy web --timeout=120s >/dev/null || true
echo "✅ Lab 07 ready"
