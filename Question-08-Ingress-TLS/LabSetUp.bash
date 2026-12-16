#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../scripts/lib.sh"
if ! kubectl get ns ingress-nginx >/dev/null 2>&1; then
  info "Installing ingress-nginx controller (NodePort) ..."
  kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.15.1/deploy/static/provider/baremetal/deploy.yaml >/dev/null
fi
kubectl -n ingress-nginx rollout status deploy ingress-nginx-controller --timeout=300s || warn "ingress controller not ready yet"

kubectl create ns web --dry-run=client -o yaml | kubectl apply -f -
kubectl -n web create deployment web --image=nginx:1.27 --dry-run=client -o yaml | kubectl apply -f -
kubectl -n web expose deployment web --port 80 --dry-run=client -o yaml | kubectl apply -f -
mkdir -p /opt/course/8
openssl req -x509 -nodes -newkey rsa:2048 -days 365 -keyout /opt/course/8/tls.key \
  -out /opt/course/8/tls.crt -subj "/CN=web.cks.local" -addext "subjectAltName=DNS:web.cks.local" >/dev/null 2>&1
kubectl -n web create secret tls web-cert --cert=/opt/course/8/tls.crt --key=/opt/course/8/tls.key \
  --dry-run=client -o yaml | kubectl apply -f -
kubectl -n web delete ingress --all >/dev/null 2>&1 || true
echo "✅ Lab 08 ready"
