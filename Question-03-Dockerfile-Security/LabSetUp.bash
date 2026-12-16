#!/usr/bin/env bash
# Q03 setup: insecure Dockerfile + insecure Deployment manifest
set -euo pipefail
source "$(dirname "$0")/../scripts/lib.sh"

mkdir -p /opt/course/3
cat > /opt/course/3/Dockerfile <<'DOCKERFILE'
FROM ubuntu:24.04
RUN apt-get update && apt-get install -y --no-install-recommends curl ca-certificates \
    && rm -rf /var/lib/apt/lists/*
COPY app.sh /app/app.sh
USER root
ENTRYPOINT ["/app/app.sh"]
DOCKERFILE

cat > /opt/course/3/deployment.yaml <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: legacy-app
  namespace: app-team
spec:
  replicas: 1
  selector:
    matchLabels:
      app: legacy-app
  template:
    metadata:
      labels:
        app: legacy-app
    spec:
      containers:
      - name: app
        image: busybox:1.36
        command: ["sh", "-c", "while true; do date; sleep 10; done"]
        securityContext:
          runAsUser: 0
          readOnlyRootFilesystem: false
          privileged: true
YAML
kubectl create ns app-team --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f /opt/course/3/deployment.yaml
echo "✅ Lab 03 ready"
