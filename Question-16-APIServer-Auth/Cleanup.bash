#!/usr/bin/env bash
# restores the kube-apiserver manifest from before the lab
source "$(dirname "$0")/../scripts/lib.sh"
OLD=$(apiserver_pid); restore_backup "$APISERVER_MANIFEST" q16-kube-apiserver.yaml && wait_apiserver "$OLD"
kubectl delete clusterrolebinding system:anonymous --ignore-not-found
echo "✅ Q16 cleaned up"
