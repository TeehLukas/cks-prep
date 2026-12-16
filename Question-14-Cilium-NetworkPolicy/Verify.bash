#!/usr/bin/env bash
source "$(dirname "$0")/../scripts/lib.sh"
info "Verifying Q14"
C="kubectl -n payments get cnp"
SEL='{{range $k,$v := .spec.endpointSelector.matchLabels}}{{$k}}={{$v}} {{end}}'
check "CNP allow-checkout-mtls exists" $C allow-checkout-mtls
check "allow-checkout-mtls selects app=payments-api" bash -c "$C allow-checkout-mtls -o go-template='$SEL' | grep -qE '(^| )(k8s:)?app=payments-api'"
FROM=$($C allow-checkout-mtls -o go-template='{{range .spec.ingress}}{{range .fromEndpoints}}{{range $k,$v := .matchLabels}}{{$k}}={{$v}} {{end}}{{end}}{{end}}' 2>/dev/null)
check "allows ingress from namespace checkout" grep -qE '(k8s:)?io\.kubernetes\.pod\.namespace=checkout' <<<"$FROM"
check_eq "mutual authentication required" "required" "$($C allow-checkout-mtls -o go-template='{{range .spec.ingress}}{{with .authentication}}{{.mode}}{{end}}{{end}}' 2>/dev/null)"
check "CNP allow-host exists" $C allow-host
check "allow-host selects app=payments-api" bash -c "$C allow-host -o go-template='$SEL' | grep -qE '(^| )(k8s:)?app=payments-api'"
check "allow-host allows fromEntities host" bash -c "$C allow-host -o go-template='{{range .spec.ingress}}{{range .fromEntities}}{{.}} {{end}}{{end}}' | grep -qw host"
check "allow-host does not require authentication" bash -c "! $C allow-host -o go-template='{{range .spec.ingress}}{{with .authentication}}{{.mode}}{{end}}{{end}}' | grep -q required"
summary
