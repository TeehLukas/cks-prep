#!/usr/bin/env bash
# Q14 setup: install Istio (minimal profile) + an application namespace without sidecars
set -euo pipefail
source "$(dirname "$0")/../scripts/lib.sh"
ISTIO_VERSION=1.32.1
if ! command -v istioctl >/dev/null 2>&1; then
  info "Installing istioctl $ISTIO_VERSION ..."
  curl -fsSL "https://github.com/istio/istio/releases/download/$ISTIO_VERSION/istioctl-$ISTIO_VERSION-linux-amd64.tar.gz" | tar xz -C /usr/local/bin istioctl
fi
if ! kubectl -n istio-system get deploy istiod >/dev/null 2>&1; then
  info "Installing Istio control plane (takes 1-3 minutes) ..."
  istioctl install --set profile=minimal \
    --set values.pilot.resources.requests.cpu=100m \
    --set values.pilot.resources.requests.memory=256Mi -y
fi
kubectl -n istio-system rollout status deploy istiod --timeout=300s || warn "istiod not ready yet"

kubectl create ns payment --dry-run=client -o yaml | kubectl apply -f -
kubectl label ns payment istio-injection- >/dev/null 2>&1 || true
kubectl -n payment delete peerauthentication --all >/dev/null 2>&1 || true
kubectl -n payment create deployment payment-api --image=nginx:1.27 --replicas=2 --dry-run=client -o yaml | kubectl apply -f -
kubectl -n payment expose deployment payment-api --port 80 --dry-run=client -o yaml | kubectl apply -f -
kubectl -n payment rollout restart deploy payment-api >/dev/null

# client outside the mesh (for testing)
kubectl create ns legacy --dry-run=client -o yaml | kubectl apply -f -
kubectl -n legacy run client --image=busybox:1.36 --command -- sh -c "sleep 1d" 2>/dev/null || true
kubectl -n payment rollout status deploy payment-api --timeout=120s >/dev/null || true
echo "✅ Lab 14 ready"
