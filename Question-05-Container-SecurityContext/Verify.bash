#!/usr/bin/env bash
source "$(dirname "$0")/../scripts/lib.sh"
info "Verifying Q05"
D() { kubectl -n team-green get deploy immutable-app -o jsonpath="$1"; }
C=$(D '{.spec.template.spec.containers[0].securityContext.runAsUser}' 2>/dev/null)
P=$(D '{.spec.template.spec.securityContext.runAsUser}' 2>/dev/null)
check_eq "runAsUser" "30000" "${C:-$P}"
check_eq "readOnlyRootFilesystem" "true" "$(D '{.spec.template.spec.containers[0].securityContext.readOnlyRootFilesystem}' 2>/dev/null)"
check_eq "allowPrivilegeEscalation" "false" "$(D '{.spec.template.spec.containers[0].securityContext.allowPrivilegeEscalation}' 2>/dev/null)"
check "Deployment is available" wait_rollout team-green immutable-app 60s
check_eq "running container uid" "30000" "$(kubectl -n team-green exec deploy/immutable-app -- id -u 2>/dev/null)"
check "root filesystem is read-only" bash -c "! kubectl -n team-green exec deploy/immutable-app -- touch /cks-test"
summary
