#!/usr/bin/env bash
source "$(dirname "$0")/../scripts/lib.sh"
N="$WORKER_NODE"
info "Verifying Q13 (node: $N)"
check "user developer still exists" on_node "$N" "id developer"
check "developer is not in group docker" on_node "$N" "! id -nG developer | tr ' ' '\n' | grep -qx docker"
check_eq "owner of /var/run/docker.sock" "root:root" "$(on_node "$N" 'stat -c %U:%G /var/run/docker.sock' 2>/dev/null)"
check "docker daemon is running" on_node "$N" "docker info"
check "dockerd does not listen on TCP" on_node "$N" "! ss -ltnp | grep -q dockerd"
check "developer cannot use docker" on_node "$N" "! su - developer -c 'docker ps'"
summary
