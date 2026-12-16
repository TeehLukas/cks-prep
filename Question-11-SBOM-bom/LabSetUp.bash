#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../scripts/lib.sh"
if ! command -v bom >/dev/null 2>&1; then
  info "Installing bom ..."
  curl -fsSL -o /usr/local/bin/bom https://github.com/kubernetes-sigs/bom/releases/download/v0.8.0/bom-amd64-linux
  chmod +x /usr/local/bin/bom
fi
mkdir -p /opt/course/11 && rm -f /opt/course/11/alpine.spdx
kubectl create ns alpine --dry-run=client -o yaml | kubectl apply -f -
cat <<'YAML' | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: alpine
  namespace: alpine
spec:
  replicas: 1
  selector:
    matchLabels: {app: alpine}
  template:
    metadata:
      labels: {app: alpine}
    spec:
      containers:
      - name: alpine-a
        image: alpine:3.20.0
        command: ["sleep", "1000000"]
      - name: alpine-b
        image: alpine:3.19.1
        command: ["sleep", "1000000"]
      - name: alpine-c
        image: alpine:3.16.9
        command: ["sleep", "1000000"]
YAML
echo "✅ Lab 11 ready"
