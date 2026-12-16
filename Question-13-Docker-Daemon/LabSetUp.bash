#!/usr/bin/env bash
# Q13 setup: Docker on the worker node with insecure settings
set -euo pipefail
source "$(dirname "$0")/../scripts/lib.sh"
NODE="$WORKER_NODE"
info "Installing/configuring Docker on $NODE (can take 1-2 minutes) ..."
on_node "$NODE" "bash -s" <<'EOS'
set -e
export DEBIAN_FRONTEND=noninteractive
if ! command -v dockerd >/dev/null 2>&1; then
  mkdir -p /etc/docker
  # keep Docker away from the Kubernetes networking of this node
  echo '{ "iptables": false, "ip-forward": false, "bridge": "none" }' > /etc/docker/daemon.json
  apt-get update -qq
  if apt-get install -s docker.io 2>/dev/null | grep -q '^Remv'; then
    # containerd.io from the Docker repo is installed -> use docker-ce from the same repo
    install -m 0755 -d /etc/apt/keyrings
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
    echo "deb [signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "$VERSION_CODENAME") stable" > /etc/apt/sources.list.d/docker.list
    apt-get update -qq
    apt-get install -y -qq docker-ce docker-ce-cli >/dev/null
  else
    apt-get install -y -qq docker.io >/dev/null
  fi
fi
id developer >/dev/null 2>&1 || useradd -m -s /bin/bash developer
groupadd -f docker
usermod -aG docker developer
# make sure the socket uses group "docker" (package default)
UNIT=$(systemctl show -p FragmentPath docker.socket | cut -d= -f2)
sed -i 's/^SocketGroup=.*/SocketGroup=docker/' "$UNIT"
rm -rf /etc/systemd/system/docker.socket.d
# expose the daemon on TCP (insecure!)
mkdir -p /etc/systemd/system/docker.service.d
cat > /etc/systemd/system/docker.service.d/override.conf <<'X'
[Service]
ExecStart=
ExecStart=/usr/bin/dockerd -H fd:// -H tcp://0.0.0.0:2375 --containerd=/run/containerd/containerd.sock
X
systemctl daemon-reload
systemctl stop docker.service docker.socket 2>/dev/null || true
systemctl start docker.socket docker.service
EOS
echo "✅ Lab 13 ready (Docker runs on node $NODE)"
