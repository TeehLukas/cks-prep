#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../scripts/lib.sh"
backup_once "$APISERVER_MANIFEST" q06-kube-apiserver.yaml
mkdir -p /etc/kubernetes/logpolicy /var/log/kubernetes
cat > /etc/kubernetes/logpolicy/sample-policy.yaml <<'YAML'
apiVersion: audit.k8s.io/v1
kind: Policy
# Don't generate audit events for all requests in RequestReceived stage.
omitStages:
  - "RequestReceived"
rules:
  # Don't log watch requests by the "system:kube-proxy" on endpoints or services
  - level: None
    users: ["system:kube-proxy"]
    verbs: ["watch"]
    resources:
    - group: "" # core API group
      resources: ["endpoints", "services"]

  # Don't log authenticated requests to certain non-resource URL paths.
  - level: None
    userGroups: ["system:authenticated"]
    nonResourceURLs:
    - "/api*" # Wildcard matching.
    - "/version"

  # ---- add your rules below ----
YAML
kubectl create ns front-apps --dry-run=client -o yaml | kubectl apply -f -
echo "✅ Lab 06 ready"
