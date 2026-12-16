#!/usr/bin/env bash
source "$(dirname "$0")/../scripts/lib.sh"
info "Verifying Q02"
check "secret web-tls exists" kubectl -n secure-web get secret web-tls
check_eq "secret type" "kubernetes.io/tls" "$(kubectl -n secure-web get secret web-tls -o jsonpath='{.type}' 2>/dev/null)"
CRT=$(kubectl -n secure-web get secret web-tls -o jsonpath='{.data.tls\.crt}' 2>/dev/null | base64 -d 2>/dev/null)
KEY=$(kubectl -n secure-web get secret web-tls -o jsonpath='{.data.tls\.key}' 2>/dev/null | base64 -d 2>/dev/null)
check "tls.crt matches /opt/course/2/web.crt" test "$CRT" = "$(cat /opt/course/2/web.crt)"
check "tls.key matches /opt/course/2/web.key" test "$KEY" = "$(cat /opt/course/2/web.key)"
check "deployment web is available" wait_rollout secure-web web 60s
summary
