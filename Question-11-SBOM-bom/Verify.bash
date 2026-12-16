#!/usr/bin/env bash
source "$(dirname "$0")/../scripts/lib.sh"
info "Verifying Q11"
F=/opt/course/11/alpine.spdx
check "SPDX document $F exists" test -s $F
check "document is SPDX" grep -qi 'spdxversion' $F
check "document is for alpine 3.19.1" grep -q '3.19.1' $F
check "document lists libcrypto3 3.1.4-r5" grep -q 'libcrypto3.*3.1.4-r5' $F
check_eq "remaining containers (name=image)" "alpine-a=alpine:3.20.0 alpine-c=alpine:3.16.9 " \
  "$(kubectl -n alpine get deploy alpine -o jsonpath='{range .spec.template.spec.containers[*]}{.name}={.image} {end}' 2>/dev/null)"
check "Deployment is available" wait_rollout alpine alpine 90s
summary
