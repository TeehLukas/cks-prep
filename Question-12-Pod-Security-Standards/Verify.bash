#!/usr/bin/env bash
source "$(dirname "$0")/../scripts/lib.sh"
info "Verifying Q12"
check_eq "namespace still enforces restricted" "restricted" "$(kubectl get ns team-red -o jsonpath='{.metadata.labels.pod-security\.kubernetes\.io/enforce}')"
check "Deployment restricted-app is available" wait_rollout team-red restricted-app 90s
check_eq "ready replicas" "2" "$(kubectl -n team-red get deploy restricted-app -o jsonpath='{.status.readyReplicas}' 2>/dev/null)"
check_eq "image unchanged" "busybox:1.36" "$(kubectl -n team-red get deploy restricted-app -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null)"
check "command unchanged" bash -c "kubectl -n team-red get deploy restricted-app -o jsonpath='{.spec.template.spec.containers[0].command}' | grep -q 'sleep 3600'"
W=$(kubectl label --dry-run=server --overwrite ns team-red pod-security.kubernetes.io/enforce=restricted 2>&1)
check "running pods have no restricted violations" bash -c "! grep -qi 'violate' <<<\"\$1\"" _ "$W"
summary
