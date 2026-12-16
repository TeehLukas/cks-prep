#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../scripts/lib.sh"
backup_once "$APISERVER_MANIFEST" q16-kube-apiserver.yaml
kubectl create clusterrolebinding system:anonymous --clusterrole=cluster-admin --user=system:anonymous \
  --dry-run=client -o yaml | kubectl apply -f -
OLD=$(apiserver_pid)
set_flag "$APISERVER_MANIFEST" anonymous-auth true
set_flag "$APISERVER_MANIFEST" authorization-mode AlwaysAllow
del_flag "$APISERVER_MANIFEST" enable-admission-plugins
wait_apiserver "$OLD"
echo "✅ Lab 16 ready"
