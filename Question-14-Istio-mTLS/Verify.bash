#!/usr/bin/env bash
source "$(dirname "$0")/../scripts/lib.sh"
info "Verifying Q14"
check_eq "namespace payment has istio-injection=enabled" "enabled" "$(kubectl get ns payment -o jsonpath='{.metadata.labels.istio-injection}')"
check "Deployment payment-api is available" wait_rollout payment payment-api 90s
# istio-proxy is a normal container or (native sidecar) an initContainer
PODS=$(kubectl -n payment get pods -l app=payment-api -o go-template='{{range .items}}{{if not .metadata.deletionTimestamp}}{{.metadata.name}}:{{range .spec.initContainers}}{{.name}},{{end}}{{range .spec.containers}}{{.name}},{{end}} {{end}}{{end}}' 2>/dev/null)
check "pods of payment-api exist" test -n "$PODS"
check "all payment-api pods have the istio-proxy sidecar" bash -c "for p in $PODS; do grep -q istio-proxy <<<\"\$p\" || exit 1; done"
check "PeerAuthentication 'default' exists in payment" kubectl -n payment get peerauthentication default
check_eq "PeerAuthentication mtls mode (namespace-wide)" "STRICT" \
  "$(kubectl -n payment get peerauthentication default -o go-template='{{if not .spec.selector}}{{.spec.mtls.mode}}{{end}}' 2>/dev/null)"
check "plaintext from outside the mesh is rejected" bash -c "! kubectl -n legacy exec client -- wget -qO- -T 3 http://payment-api.payment"
summary
