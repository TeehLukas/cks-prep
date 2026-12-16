#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../scripts/lib.sh"
kubectl create ns team-red --dry-run=client -o yaml | kubectl apply -f -
kubectl label ns team-red pod-security.kubernetes.io/enforce=restricted pod-security.kubernetes.io/enforce-version=latest --overwrite
kubectl -n team-red delete deploy restricted-app --ignore-not-found >/dev/null
cat <<'YAML' | kubectl apply -f - 2>/dev/null
apiVersion: apps/v1
kind: Deployment
metadata:
  name: restricted-app
  namespace: team-red
spec:
  replicas: 2
  selector:
    matchLabels: {app: restricted-app}
  template:
    metadata:
      labels: {app: restricted-app}
    spec:
      containers:
      - name: app
        image: busybox:1.36
        command: ["sh", "-c", "while true; do date; sleep 3600; done"]
        securityContext:
          privileged: true
        volumeMounts:
        - name: host-logs
          mountPath: /host/var/log
      volumes:
      - name: host-logs
        hostPath:
          path: /var/log
YAML
echo "✅ Lab 12 ready - no Pods are created (see: kubectl -n team-red describe rs)"
