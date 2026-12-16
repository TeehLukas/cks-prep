#!/usr/bin/env bash
# Q10 setup: downgrade kubeadm/kubelet/kubectl on the worker by one version
set -euo pipefail
source "$(dirname "$0")/../scripts/lib.sh"
NODE="$WORKER_NODE"
kubectl get node "$NODE" >/dev/null 2>&1 || die "worker node $NODE not found (this lab needs 2 nodes)"
CP_VER=$(kubectl get node "$CP_NODE" -o jsonpath='{.status.nodeInfo.kubeletVersion}')
VER=${CP_VER#v}; MINOR=${VER%.*}; PATCH=${VER##*.}
info "Control plane runs $CP_VER - downgrading $NODE (takes ~1-2 minutes) ..."
on_node "$NODE" "MINOR=$MINOR PATCH=$PATCH bash -s" <<'EOS'
set -e
export DEBIAN_FRONTEND=noninteractive
mkdir -p /etc/apt/keyrings
# repo of the current minor version (needed for the upgrade)
if ! grep -rqs "pkgs.k8s.io/core:/stable:/v$MINOR/" /etc/apt/sources.list /etc/apt/sources.list.d/; then
  curl -fsSL "https://pkgs.k8s.io/core:/stable:/v$MINOR/deb/Release.key" | gpg --batch --yes --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
  echo "deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v$MINOR/deb/ /" > /etc/apt/sources.list.d/kubernetes.list
fi
apt-get update -qq
if [ "$PATCH" -gt 0 ]; then
  TARGET=$(apt-cache madison kubeadm | awk '{print $3}' | grep "^$MINOR\.$((PATCH-1))-" | head -1)
else
  # x.y.0 -> take the newest patch of the previous minor from a temporary repo
  PREV="${MINOR%.*}.$(( ${MINOR#*.} - 1 ))"
  curl -fsSL "https://pkgs.k8s.io/core:/stable:/v$PREV/deb/Release.key" | gpg --batch --yes --dearmor -o /etc/apt/keyrings/kubernetes-prev.gpg
  echo "deb [signed-by=/etc/apt/keyrings/kubernetes-prev.gpg] https://pkgs.k8s.io/core:/stable:/v$PREV/deb/ /" > /etc/apt/sources.list.d/kubernetes-prev.list
  apt-get update -qq
  TARGET=$(apt-cache madison kubeadm | awk '{print $3}' | grep "^$PREV\." | sort -V | tail -1)
fi
[ -n "$TARGET" ] || { echo "ERROR: no older kubeadm package found"; exit 1; }
echo "installing kubeadm/kubelet/kubectl $TARGET on $(hostname)"
apt-mark unhold kubeadm kubelet kubectl >/dev/null
apt-get install -y -qq --allow-downgrades --allow-change-held-packages \
  kubeadm="$TARGET" kubelet="$TARGET" kubectl="$TARGET" >/dev/null
apt-mark hold kubeadm kubelet kubectl >/dev/null
if [ -f /etc/apt/sources.list.d/kubernetes-prev.list ]; then rm -f /etc/apt/sources.list.d/kubernetes-prev.list; apt-get update -qq || true; fi
systemctl daemon-reload
systemctl restart kubelet
EOS
sleep 15
kubectl get nodes
echo "✅ Lab 10 ready"
