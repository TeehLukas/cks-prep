#!/usr/bin/env bash
# Q04 setup: install Falco on the worker node + 3 Deployments, one of them reads /dev/mem
set -euo pipefail
source "$(dirname "$0")/../scripts/lib.sh"
NODE="$WORKER_NODE"

info "Installing Falco on $NODE (can take 1-3 minutes) ..."
on_node "$NODE" "bash -s" <<'EOS'
set -e
if ! command -v falco >/dev/null 2>&1; then
  curl -fsSL https://falco.org/repo/falcosecurity-packages.asc | gpg --batch --yes --dearmor -o /usr/share/keyrings/falco-archive-keyring.gpg
  echo "deb [signed-by=/usr/share/keyrings/falco-archive-keyring.gpg] https://download.falco.org/packages/deb stable main" > /etc/apt/sources.list.d/falcosecurity.list
  apt-get update -qq
  FALCO_FRONTEND=noninteractive FALCO_DRIVER_CHOICE=modern_ebpf FALCOCTL_ENABLED=no DEBIAN_FRONTEND=noninteractive \
    apt-get install -y -qq falco >/dev/null
fi
mkdir -p /etc/falco/config.d
cat > /etc/falco/config.d/zz-cks-lab.yaml <<'Y'
# alerts are also written to /var/log/falco.log
file_output:
  enabled: true
  keep_alive: false
  filename: /var/log/falco.log
Y
touch /etc/falco/falco_rules.local.yaml
systemctl enable falco-modern-bpf.service >/dev/null 2>&1 || true
systemctl restart falco-modern-bpf.service || echo "WARNING: Falco service could not be started (driver?)"
EOS

kubectl create ns team-purple --dry-run=client -o yaml | kubectl apply -f -
deploy() {  # name command
cat <<YAML | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: $1
  namespace: team-purple
spec:
  replicas: 1
  selector:
    matchLabels: {app: $1}
  template:
    metadata:
      labels: {app: $1}
    spec:
      nodeSelector:
        kubernetes.io/hostname: $NODE
      containers:
      - name: $1
        image: busybox:1.36
        command: ["sh", "-c", "while true; do $2 >/dev/null 2>&1; sleep 5; done"]
        securityContext:
          privileged: true
YAML
}
deploy frontend "cat /etc/hostname"
deploy backend  "head -c 32 /dev/mem"
deploy monitor  "ls /dev"
echo "✅ Lab 04 ready (Falco runs on node $NODE)"
