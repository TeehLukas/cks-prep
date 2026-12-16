#!/usr/bin/env bash
# Q01 setup: make kubelet (controlplane) and etcd insecure
set -euo pipefail
source "$(dirname "$0")/../scripts/lib.sh"

KCFG=/var/lib/kubelet/config.yaml
backup_once "$KCFG" q01-kubelet-config.yaml
backup_once "$ETCD_MANIFEST" q01-etcd.yaml

info "Making kubelet insecure (anonymous auth + AlwaysAllow)"
sed -i '/^  anonymous:/,/enabled:/ s/enabled: false/enabled: true/' "$KCFG"
sed -i -E 's/^  mode: Webhook\s*$/  mode: AlwaysAllow/' "$KCFG"
systemctl daemon-reload && systemctl restart kubelet

info "Making etcd insecure (--client-cert-auth=false)"
OLD=$(apiserver_pid || true)
set_flag "$ETCD_MANIFEST" client-cert-auth false
sleep 20
wait_apiserver || true
echo "✅ Lab 01 ready"
