#!/usr/bin/env bash
source "$(dirname "$0")/../scripts/lib.sh"
info "Verifying Q06"
M=$APISERVER_MANIFEST; LOG=/var/log/kubernetes/audit-logs.txt
wait_apiserver >/dev/null 2>&1
check_eq "manifest: --audit-policy-file" "/etc/kubernetes/logpolicy/sample-policy.yaml" "$(get_flag $M audit-policy-file)"
check_eq "manifest: --audit-log-path" "$LOG" "$(get_flag $M audit-log-path)"
check_eq "manifest: --audit-log-maxage" "10" "$(get_flag $M audit-log-maxage)"
check_eq "manifest: --audit-log-maxbackup" "2" "$(get_flag $M audit-log-maxbackup)"
check_eq "running kube-apiserver uses the policy" "/etc/kubernetes/logpolicy/sample-policy.yaml" "$(running_flag kube-apiserver audit-policy-file)"
check "audit log file is written" test -s $LOG

# functional tests of the policy
NS="audit-check-$RANDOM"
kubectl create ns $NS >/dev/null 2>&1
kubectl label ns $NS cks=test >/dev/null 2>&1
kubectl -n $NS create secret generic s1 --from-literal=a=b >/dev/null 2>&1
kubectl -n $NS create configmap c1 --from-literal=a=b >/dev/null 2>&1
kubectl -n $NS get pods >/dev/null 2>&1
kubectl -n front-apps create deployment audit-check --image=nginx >/dev/null 2>&1
sleep 3
ev() { grep -E "\"level\":\"$1\".*\"requestURI\":\"$2[?\"].*\"verb\":\"$3\"" $LOG >/dev/null 2>&1; }
check "namespaces logged at RequestResponse" ev RequestResponse "/api/v1/namespaces/$NS" patch
check "secrets logged at Metadata" ev Metadata "/api/v1/namespaces/$NS/secrets" create
check "configmaps logged at Metadata" ev Metadata "/api/v1/namespaces/$NS/configmaps" create
check "deployments in front-apps logged at Request" ev Request "/apis/apps/v1/namespaces/front-apps/deployments" create
check "catch-all: other requests (pods list) logged at Metadata" ev Metadata "/api/v1/namespaces/$NS/pods" list
kubectl -n front-apps delete deployment audit-check --wait=false >/dev/null 2>&1
kubectl delete ns $NS --wait=false >/dev/null 2>&1
summary
