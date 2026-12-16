# Solution 04
# (runnable: bash SolutionNotes.bash  - expects the worker to be node01)

ssh node01 'bash -s' <<'EOS'
cat >> /etc/falco/falco_rules.local.yaml <<'RULE'
- rule: Dev Mem Access
  desc: Detect any process opening /dev/mem
  condition: evt.type in (open, openat, openat2) and fd.name = /dev/mem
  output: "/dev/mem opened (pod=%k8s.pod.name ns=%k8s.ns.name container=%container.name cmd=%proc.cmdline)"
  priority: WARNING
RULE
falco -V /etc/falco/falco_rules.local.yaml          # validate the rule file
systemctl restart falco-modern-bpf                   # (Falco also reloads rules automatically)
sleep 20
grep '/dev/mem' /var/log/falco.log | tail -3         # or: journalctl -u falco-modern-bpf | grep /dev/mem
EOS

# Alternative without the service: stop it and run Falco in the foreground
#   systemctl stop falco-modern-bpf ; falco -U   (Ctrl+C when you see the alert)

# Falco shows pod=backend-xxxxx ns=team-purple -> scale its deployment
kubectl -n team-purple get pods
kubectl -n team-purple scale deploy backend --replicas=0
kubectl -n team-purple get deploy
