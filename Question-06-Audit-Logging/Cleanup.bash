#!/usr/bin/env bash
# restores the kube-apiserver manifest from before the lab (disables audit logging again)
source "$(dirname "$0")/../scripts/lib.sh"
OLD=$(apiserver_pid); restore_backup "$APISERVER_MANIFEST" q06-kube-apiserver.yaml && wait_apiserver "$OLD"
echo "✅ Q06 cleaned up"
