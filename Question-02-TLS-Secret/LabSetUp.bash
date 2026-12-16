#!/usr/bin/env bash
# Q02 setup: Deployment that references a missing TLS secret + certificate files
set -euo pipefail
source "$(dirname "$0")/../scripts/lib.sh"

mkdir -p /opt/course/2
openssl req -x509 -nodes -newkey rsa:2048 -days 365 \
  -keyout /opt/course/2/web.key -out /opt/course/2/web.crt \
  -subj "/CN=web.cks.local" >/dev/null 2>&1

kubectl create ns secure-web --dry-run=client -o yaml | kubectl apply -f -
kubectl -n secure-web delete secret web-tls --ignore-not-found
cat <<'YAML' | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
  namespace: secure-web
spec:
  replicas: 1
  selector:
    matchLabels: {app: web}
  template:
    metadata:
      labels: {app: web}
    spec:
      containers:
      - name: nginx
        image: nginx:1.27
        ports:
        - containerPort: 443
        volumeMounts:
        - name: tls
          mountPath: /etc/nginx/ssl
          readOnly: true
      volumes:
      - name: tls
        secret:
          secretName: web-tls
YAML
echo "✅ Lab 02 ready - the Deployment pods are stuck in ContainerCreating"
