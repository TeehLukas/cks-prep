#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../scripts/lib.sh"
kubectl create ns monitoring --dry-run=client -o yaml | kubectl apply -f -
kubectl -n monitoring delete sa stats-monitor-sa --ignore-not-found >/dev/null
kubectl -n monitoring create sa stats-monitor-sa
cat <<'YAML' | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: stats-monitor
  namespace: monitoring
spec:
  replicas: 1
  selector:
    matchLabels: {app: stats-monitor}
  template:
    metadata:
      labels: {app: stats-monitor}
    spec:
      serviceAccountName: stats-monitor-sa
      containers:
      - name: monitor
        image: busybox:1.36
        command: ["sh", "-c", "while true; do sleep 3600; done"]
YAML
echo "✅ Lab 09 ready"
