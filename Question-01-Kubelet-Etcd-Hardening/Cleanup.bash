#!/usr/bin/env bash
# restores kubelet config + etcd manifest from before the lab
source "$(dirname "$0")/../scripts/lib.sh"
restore_backup /var/lib/kubelet/config.yaml q01-kubelet-config.yaml && systemctl restart kubelet
restore_backup "$ETCD_MANIFEST" q01-etcd.yaml
sleep 20; wait_apiserver; echo "✅ Q01 cleaned up"
