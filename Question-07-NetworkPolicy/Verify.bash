#!/usr/bin/env bash
source "$(dirname "$0")/../scripts/lib.sh"
info "Verifying Q07"
check "NetworkPolicy prod/deny-policy exists" kubectl -n prod get netpol deny-policy
check_eq "deny-policy selects all pods" "{}" "$(kubectl -n prod get netpol deny-policy -o jsonpath='{.spec.podSelector}' 2>/dev/null)"
check_eq "deny-policy: policyTypes Ingress, no ingress rules" "Ingress|" "$(kubectl -n prod get netpol deny-policy -o jsonpath='{.spec.policyTypes[*]}|{.spec.ingress}' 2>/dev/null)"
check "NetworkPolicy data/allow-from-prod exists" kubectl -n data get netpol allow-from-prod
NSSEL=$(kubectl -n data get netpol allow-from-prod -o go-template='{{range .spec.ingress}}{{range .from}}{{with .namespaceSelector}}{{range $k,$v := .matchLabels}}{{$k}}={{$v}} {{end}}{{end}}{{end}}{{end}}' 2>/dev/null)
check "allow-from-prod uses a namespaceSelector for prod" grep -qE 'env=prod|kubernetes.io/metadata.name=prod' <<<"$NSSEL"
wget_ok() { kubectl -n "$1" exec client -- wget -qO- -T 3 "http://$2" >/dev/null 2>&1; }
check "prod -> db.data is allowed" wget_ok prod db.data
check "dev  -> db.data is blocked" bash -c "! kubectl -n dev exec client -- wget -qO- -T 3 http://db.data"
check "dev  -> web.prod is blocked" bash -c "! kubectl -n dev exec client -- wget -qO- -T 3 http://web.prod"
summary
