#!/usr/bin/env bash
source "$(dirname "$0")/../scripts/lib.sh"
info "Verifying Q08"
I() { kubectl -n web get ingress web -o jsonpath="$1"; }
check "Ingress web exists" kubectl -n web get ingress web
check_eq "annotation ssl-redirect" "true" "$(I '{.metadata.annotations.nginx\.ingress\.kubernetes\.io/ssl-redirect}' 2>/dev/null)"
check_eq "ingressClassName" "nginx" "$(I '{.spec.ingressClassName}' 2>/dev/null)"
check_eq "tls host + secret" "web.cks.local web-cert" "$(I '{.spec.tls[0].hosts[0]} {.spec.tls[0].secretName}' 2>/dev/null)"
check_eq "rule host + backend" "web.cks.local web 80" "$(I '{.spec.rules[0].host} {.spec.rules[0].http.paths[0].backend.service.name} {.spec.rules[0].http.paths[0].backend.service.port.number}' 2>/dev/null)"
IP=$(kubectl get node "$CP_NODE" -o jsonpath='{.status.addresses[?(@.type=="InternalIP")].address}')
HTTP=$(kubectl -n ingress-nginx get svc ingress-nginx-controller -o jsonpath='{.spec.ports[?(@.name=="http")].nodePort}' 2>/dev/null)
HTTPS=$(kubectl -n ingress-nginx get svc ingress-nginx-controller -o jsonpath='{.spec.ports[?(@.name=="https")].nodePort}' 2>/dev/null)
if [ -n "$HTTPS" ]; then
  sleep 3
  check_eq "HTTP request is redirected to HTTPS" "308" "$(curl --noproxy '*' -s -o /dev/null -w '%{http_code}' -H 'Host: web.cks.local' http://$IP:$HTTP/)"
  check_eq "HTTPS request returns 200" "200" "$(curl --noproxy '*' -sk -o /dev/null -w '%{http_code}' --resolve web.cks.local:$HTTPS:$IP https://web.cks.local:$HTTPS/)"
  check "HTTPS serves the web-cert certificate" bash -c "curl --noproxy '*' -skv --resolve web.cks.local:$HTTPS:$IP https://web.cks.local:$HTTPS/ 2>&1 | grep -q 'CN=web.cks.local'"
else
  warn "ingress-nginx controller service not found - skipping HTTP tests"
fi
summary
