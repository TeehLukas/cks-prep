#!/usr/bin/env bash
source "$(dirname "$0")/../scripts/lib.sh"
info "Verifying Q15"
M=$APISERVER_MANIFEST; B=/etc/kubernetes/bouncer
wait_apiserver >/dev/null 2>&1
check "kubeconfig points to the backend" grep -qE '^\s*server:\s*https://image-bouncer.cks.local:1323/image_policy\s*$' $B/kubeconfig.yaml
check "AdmissionConfiguration: defaultAllow false" grep -qE '^\s*defaultAllow:\s*false' $B/admission-config.yaml
check "manifest: ImagePolicyWebhook enabled" bash -c "grep -E -- '- --enable-admission-plugins=' $M | grep -q ImagePolicyWebhook"
check "manifest: NodeRestriction still enabled" bash -c "grep -E -- '- --enable-admission-plugins=' $M | grep -q NodeRestriction"
check_eq "manifest: --admission-control-config-file" "$B/admission-config.yaml" "$(get_flag $M admission-control-config-file)"
check "running kube-apiserver has ImagePolicyWebhook" bash -c "ps -o args= -C kube-apiserver | grep -q ImagePolicyWebhook"
check "kube-apiserver is healthy" kubectl get --raw=/readyz
OUT=$(kubectl run q15-test --image=nginx --dry-run=server 2>&1)
check "new Pods are denied (backend unavailable)" grep -qi 'forbidden' <<<"$OUT"
echo
warn "When you are done run: ./scripts/cleanup-question.sh 15   (otherwise no new Pods can be created)"
summary
