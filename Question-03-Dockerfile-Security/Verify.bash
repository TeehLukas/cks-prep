#!/usr/bin/env bash
source "$(dirname "$0")/../scripts/lib.sh"
info "Verifying Q03"
F=/opt/course/3/Dockerfile; M=/opt/course/3/deployment.yaml
check_eq "Dockerfile: last USER instruction" "USER nobody" "$(grep -E '^\s*USER\s' $F | tail -1 | xargs)"
check "Dockerfile: no 'USER root' left" bash -c "! grep -qiE '^\s*USER\s+(root|0)\s*$' $F"
J='{.spec.template.spec.containers[0].securityContext.runAsUser} {.spec.template.spec.containers[0].securityContext.readOnlyRootFilesystem} {.spec.template.spec.containers[0].securityContext.privileged}'
check_eq "deployment.yaml: runAsUser/readOnlyRootFilesystem/privileged" "65535 true false" "$(kubectl create --dry-run=client -f $M -o jsonpath="$J" 2>/dev/null)"
check_eq "live Deployment: runAsUser/readOnlyRootFilesystem/privileged" "65535 true false" "$(kubectl -n app-team get deploy legacy-app -o jsonpath="$J" 2>/dev/null)"
check "Deployment legacy-app is available" wait_rollout app-team legacy-app 60s
summary
