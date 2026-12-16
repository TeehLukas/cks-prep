#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../scripts/lib.sh"
backup_once "$APISERVER_MANIFEST" q17-kube-apiserver.yaml
B=/etc/kubernetes/bouncer
mkdir -p $B && cd $B
# certificates for the (external) image policy backend
openssl req -x509 -nodes -newkey rsa:2048 -days 365 -keyout webhook-ca.key -out webhook-ca.crt -subj "/CN=image-bouncer-ca" >/dev/null 2>&1
openssl req -nodes -newkey rsa:2048 -keyout apiserver-client.key -out apiserver-client.csr -subj "/CN=kube-apiserver" >/dev/null 2>&1
openssl x509 -req -in apiserver-client.csr -CA webhook-ca.crt -CAkey webhook-ca.key -CAcreateserial -days 365 -out apiserver-client.crt >/dev/null 2>&1
rm -f apiserver-client.csr webhook-ca.key webhook-ca.srl

cat > $B/admission-config.yaml <<'YAML'
apiVersion: apiserver.config.k8s.io/v1
kind: AdmissionConfiguration
plugins:
- name: ImagePolicyWebhook
  configuration:
    imagePolicy:
      kubeConfigFile: /etc/kubernetes/bouncer/kubeconfig.yaml
      allowTTL: 50
      denyTTL: 50
      retryBackoff: 500
      defaultAllow: true
YAML
cat > $B/kubeconfig.yaml <<'YAML'
apiVersion: v1
kind: Config
clusters:
- name: image-bouncer
  cluster:
    certificate-authority: /etc/kubernetes/bouncer/webhook-ca.crt
    server:
contexts:
- name: image-bouncer
  context:
    cluster: image-bouncer
    user: kube-apiserver
current-context: image-bouncer
users:
- name: kube-apiserver
  user:
    client-certificate: /etc/kubernetes/bouncer/apiserver-client.crt
    client-key: /etc/kubernetes/bouncer/apiserver-client.key
YAML
echo "✅ Lab 17 ready"
