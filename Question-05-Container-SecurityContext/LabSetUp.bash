#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../scripts/lib.sh"
kubectl create ns team-green --dry-run=client -o yaml | kubectl apply -f -
cat <<'YAML' | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: immutable-app
  namespace: team-green
spec:
  replicas: 1
  selector:
    matchLabels: {app: immutable-app}
  template:
    metadata:
      labels: {app: immutable-app}
    spec:
      containers:
      - name: app
        image: busybox:1.36
        command: ["sh", "-c", "while true; do sleep 3600; done"]
        securityContext:
          allowPrivilegeEscalation: true
YAML
echo "✅ Lab 05 ready"
