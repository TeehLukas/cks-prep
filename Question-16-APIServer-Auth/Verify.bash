#!/usr/bin/env bash
source "$(dirname "$0")/../scripts/lib.sh"
info "Verifying Q16"
M=$APISERVER_MANIFEST
wait_apiserver >/dev/null 2>&1
check_eq "manifest: --anonymous-auth" "false" "$(get_flag $M anonymous-auth)"
check_eq "manifest: --authorization-mode" "Node,RBAC" "$(get_flag $M authorization-mode)"
check "manifest: NodeRestriction enabled" bash -c "grep -E -- '- --enable-admission-plugins=' $M | grep -q NodeRestriction"
check_eq "running kube-apiserver: --anonymous-auth" "false" "$(running_flag kube-apiserver anonymous-auth)"
check_eq "running kube-apiserver: --authorization-mode" "Node,RBAC" "$(running_flag kube-apiserver authorization-mode)"
check_eq "anonymous request is rejected" "401" "$(curl --noproxy '*' -sk -o /dev/null -w '%{http_code}' https://127.0.0.1:6443/api/v1/namespaces)"
check "ClusterRoleBinding system:anonymous deleted" bash -c "! kubectl get clusterrolebinding system:anonymous"
check "RBAC is enforced (default SA cannot list secrets)" bash -c "! kubectl auth can-i list secrets -A --as=system:serviceaccount:default:default"
check "NodeRestriction: kubelet cannot modify another node" bash -c \
  "! kubectl --kubeconfig /etc/kubernetes/kubelet.conf label node $WORKER_NODE cks-test=1 --overwrite --dry-run=server"
summary
