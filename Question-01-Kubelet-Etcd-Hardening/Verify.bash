#!/usr/bin/env bash
source "$(dirname "$0")/../scripts/lib.sh"
info "Verifying Q01 (node: $CP_NODE)"

wait_apiserver >/dev/null 2>&1
CFG=$(kubectl get --raw "/api/v1/nodes/$CP_NODE/proxy/configz" 2>/dev/null)
check "kubelet: anonymous auth disabled (configz)" grep -q '"anonymous":{"enabled":false}' <<<"$CFG"
check "kubelet: authorization mode Webhook (configz)" grep -q '"authorization":{"mode":"Webhook"' <<<"$CFG"
CODE=$(curl -sk -o /dev/null -w '%{http_code}' https://127.0.0.1:10250/pods)
check_eq "kubelet: anonymous request to :10250/pods is rejected" "401" "$CODE"
check_eq "etcd manifest: --client-cert-auth" "true" "$(get_flag "$ETCD_MANIFEST" client-cert-auth)"
check_eq "etcd process: --client-cert-auth" "true" "$(running_flag etcd client-cert-auth)"
check "node $CP_NODE is Ready" bash -c "kubectl get node $CP_NODE -o jsonpath='{.status.conditions[?(@.type==\"Ready\")].status}' | grep -q True"
summary
