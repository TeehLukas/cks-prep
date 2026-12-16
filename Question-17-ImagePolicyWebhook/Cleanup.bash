#!/usr/bin/env bash
# restores the kube-apiserver manifest from before the lab (disables ImagePolicyWebhook)
source "$(dirname "$0")/../scripts/lib.sh"
OLD=$(apiserver_pid); restore_backup "$APISERVER_MANIFEST" q17-kube-apiserver.yaml && wait_apiserver "$OLD"
echo "✅ Q17 cleaned up - Pods can be created again"
