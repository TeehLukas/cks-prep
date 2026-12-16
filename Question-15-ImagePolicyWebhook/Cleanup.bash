#!/usr/bin/env bash
# restores the kube-apiserver manifest from before the lab (disables ImagePolicyWebhook)
source "$(dirname "$0")/../scripts/lib.sh"
OLD=$(apiserver_pid); restore_backup "$APISERVER_MANIFEST" q15-kube-apiserver.yaml && wait_apiserver "$OLD"
echo "✅ Q15 cleaned up - Pods can be created again"
