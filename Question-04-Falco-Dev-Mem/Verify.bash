#!/usr/bin/env bash
source "$(dirname "$0")/../scripts/lib.sh"
info "Verifying Q04 (Falco node: $WORKER_NODE)"
check "custom rule for /dev/mem in /etc/falco/falco_rules.local.yaml" on_node "$WORKER_NODE" "grep -q '/dev/mem' /etc/falco/falco_rules.local.yaml"
check "rules file is valid (falco -V)" on_node "$WORKER_NODE" "falco -V /etc/falco/falco_rules.local.yaml"
check_eq "deployment backend (accesses /dev/mem) scaled to 0" "0" "$(kubectl -n team-purple get deploy backend -o jsonpath='{.spec.replicas}' 2>/dev/null)"
check_eq "deployment frontend untouched" "1" "$(kubectl -n team-purple get deploy frontend -o jsonpath='{.spec.replicas}' 2>/dev/null)"
check_eq "deployment monitor untouched" "1" "$(kubectl -n team-purple get deploy monitor -o jsonpath='{.spec.replicas}' 2>/dev/null)"
summary
