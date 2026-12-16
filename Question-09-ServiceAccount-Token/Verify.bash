#!/usr/bin/env bash
source "$(dirname "$0")/../scripts/lib.sh"
info "Verifying Q09"
check_eq "ServiceAccount automountServiceAccountToken" "false" "$(kubectl -n monitoring get sa stats-monitor-sa -o jsonpath='{.automountServiceAccountToken}' 2>/dev/null)"
D() { kubectl -n monitoring get deploy stats-monitor -o jsonpath="$1"; }
SAT=$(D '{.spec.template.spec.volumes[?(@.name=="token")].projected.sources[*].serviceAccountToken}' 2>/dev/null)
check "projected volume 'token' with serviceAccountToken" test -n "$SAT"
TPATH=$(D '{.spec.template.spec.volumes[?(@.name=="token")].projected.sources[*].serviceAccountToken.path}' 2>/dev/null)
MPATH=$(D '{.spec.template.spec.containers[0].volumeMounts[?(@.name=="token")].mountPath}' 2>/dev/null)
SUB=$(D '{.spec.template.spec.containers[0].volumeMounts[?(@.name=="token")].subPath}' 2>/dev/null)
if [ -n "$SUB" ]; then FULL="$MPATH"; else FULL="${MPATH%/}/$TPATH"; fi
check_eq "token file location" "/var/run/secrets/kubernetes.io/serviceaccount/token" "$FULL"
check_eq "volume mounted readOnly" "true" "$(D '{.spec.template.spec.containers[0].volumeMounts[?(@.name=="token")].readOnly}' 2>/dev/null)"
check "Deployment is available" wait_rollout monitoring stats-monitor 60s
POD=$(kubectl -n monitoring get pod -l app=stats-monitor -o go-template='{{range .items}}{{if not .metadata.deletionTimestamp}}{{.metadata.name}}{{"\n"}}{{end}}{{end}}' 2>/dev/null | head -1)
check "pod has no auto-mounted kube-api-access volume" bash -c "! kubectl -n monitoring get pod $POD -o jsonpath='{.spec.volumes[*].name}' | grep -q kube-api-access"
check "token is readable inside the pod" bash -c "kubectl -n monitoring exec $POD -- cat /var/run/secrets/kubernetes.io/serviceaccount/token | grep -q '^eyJ'"
summary
