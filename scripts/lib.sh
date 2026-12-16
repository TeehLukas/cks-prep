#!/usr/bin/env bash
# Shared helpers for all labs (sourced by LabSetUp.bash / Verify.bash / Cleanup.bash)

if [ -t 1 ]; then G='\033[32m'; R='\033[31m'; Y='\033[33m'; B='\033[1m'; N='\033[0m'; else G=''; R=''; Y=''; B=''; N=''; fi
PASS=0; FAIL=0

info()  { echo -e "${B}==>${N} $*"; }
warn()  { echo -e "${Y}WARN:${N} $*"; }
die()   { echo -e "${R}ERROR:${N} $*" >&2; exit 1; }
pass()  { echo -e "  ${G}✔${N} $*"; PASS=$((PASS+1)); }
nok()   { echo -e "  ${R}✘${N} $*"; FAIL=$((FAIL+1)); }

# check "description" <command...>   -> passes if command exits 0
check() { local d="$1"; shift; if "$@" >/dev/null 2>&1; then pass "$d"; else nok "$d"; fi; }
# check_eq "description" expected actual
check_eq() { if [ "$2" = "$3" ]; then pass "$1"; else nok "$1 (expected '$2', got '${3:-<empty>}')"; fi; }

summary() {
  echo
  if [ "$FAIL" -eq 0 ]; then echo -e "${G}${B}PASSED${N} - all $PASS checks OK"; exit 0
  else echo -e "${R}${B}FAILED${N} - $FAIL of $((PASS+FAIL)) checks failed"; exit 1; fi
}

[ "$(id -u)" -eq 0 ] || die "please run as root (sudo -i)"

# ---- nodes -----------------------------------------------------------------
CP_NODE="${CP_NODE:-$(kubectl get nodes -l node-role.kubernetes.io/control-plane -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)}"
CP_NODE="${CP_NODE:-$(hostname)}"
WORKER_NODE="${WORKER_NODE:-$(kubectl get nodes -l '!node-role.kubernetes.io/control-plane' -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)}"
WORKER_NODE="${WORKER_NODE:-node01}"

# run a command on a node (local if it is this host, otherwise via ssh)
on_node() {
  local n="$1"; shift
  if [ "$n" = "$(hostname)" ]; then bash -c "$*"
  else ssh -o StrictHostKeyChecking=no -o LogLevel=ERROR "$n" "$*"; fi
}

# ---- backups (never inside /etc/kubernetes/manifests!) ----------------------
BACKUP_DIR=/root/.cks-prep-backup
backup_once()    { mkdir -p "$BACKUP_DIR"; [ -f "$BACKUP_DIR/$2" ] || cp "$1" "$BACKUP_DIR/$2"; }
restore_backup() { if [ -f "$BACKUP_DIR/$2" ]; then cp "$BACKUP_DIR/$2" "$1" && rm -f "$BACKUP_DIR/$2"; else warn "no backup $2 found"; return 1; fi; }

# ---- static pod manifest flags ---------------------------------------------
APISERVER_MANIFEST=/etc/kubernetes/manifests/kube-apiserver.yaml
ETCD_MANIFEST=/etc/kubernetes/manifests/etcd.yaml

# get_flag FILE FLAG  -> value of "- --FLAG=value"
get_flag() { grep -E -- "^\s*- --$2=" "$1" | head -1 | sed -E "s|^\s*- --$2=||"; }
# set_flag FILE FLAG VALUE -> replace the flag or add it right after the binary name
set_flag() {
  local f="$1" flag="$2" val="$3" bin
  bin=$(basename "$f" .yaml)
  if grep -qE -- "^\s*- --${flag}(=|\s*$)" "$f"; then
    sed -i -E "s|^(\s*)- --${flag}(=.*)?\s*$|\1- --${flag}=${val}|" "$f"
  else
    sed -i -E "0,/^(\s*)- ${bin}\s*$/s||\1- ${bin}\n\1- --${flag}=${val}|" "$f"
  fi
}
del_flag() { sed -i -E "/^\s*- --$2(=.*)?\s*$/d" "$1"; }
# running_flag PROCESS FLAG -> value from the running process (e.g. kube-apiserver)
running_flag() { ps -o args= -C "$1" 2>/dev/null | tr ' ' '\n' | grep -E -- "^--$2=" | head -1 | cut -d= -f2-; }

apiserver_pid() { pgrep -o -x kube-apiserver 2>/dev/null; }

# wait until the API server answers (optionally until its PID changed)
wait_apiserver() {
  local old_pid="${1:-}" t=0
  if [ -n "$old_pid" ]; then
    info "waiting for kube-apiserver to restart ..."
    while [ "$(apiserver_pid)" = "$old_pid" ] && [ $t -lt 120 ]; do sleep 3; t=$((t+3)); done
  fi
  info "waiting for kube-apiserver to become ready ..."
  t=0
  until kubectl get --raw=/readyz >/dev/null 2>&1; do
    sleep 5; t=$((t+5))
    [ $t -ge 240 ] && { warn "kube-apiserver not ready after 240s"; return 1; }
  done
  sleep 3
}

wait_rollout() { kubectl -n "$1" rollout status deploy/"$2" --timeout="${3:-90s}" >/dev/null 2>&1; }
