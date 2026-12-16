#!/usr/bin/env bash
source "$(dirname "$0")/../scripts/lib.sh"
info "Verifying Q10 (worker: $WORKER_NODE)"
CP_VER=$(kubectl get node "$CP_NODE" -o jsonpath='{.status.nodeInfo.kubeletVersion}')
check_eq "kubelet version of $WORKER_NODE" "$CP_VER" "$(kubectl get node "$WORKER_NODE" -o jsonpath='{.status.nodeInfo.kubeletVersion}')"
check_eq "kubeadm version on $WORKER_NODE" "$CP_VER" "$(on_node "$WORKER_NODE" 'kubeadm version -o short' 2>/dev/null)"
check_eq "kubectl version on $WORKER_NODE" "$CP_VER" "$(on_node "$WORKER_NODE" 'kubectl version --client' 2>/dev/null | awk '/Client Version/ {print $3}')"
check_eq "$WORKER_NODE is Ready" "True" "$(kubectl get node "$WORKER_NODE" -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}')"
check_eq "$WORKER_NODE is schedulable (uncordoned)" "" "$(kubectl get node "$WORKER_NODE" -o jsonpath='{.spec.unschedulable}')"
summary
