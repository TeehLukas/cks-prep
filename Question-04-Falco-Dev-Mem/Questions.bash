# Question 04 - Falco: Pod accessing /dev/mem
#
# Falco is installed on node node01 (systemd service falco-modern-bpf,
# alerts are also written to /var/log/falco.log).
#
# One of the Pods in namespace "team-purple" is reading /dev/mem.
#
# 1. On node01 write a custom Falco rule in /etc/falco/falco_rules.local.yaml
#    that detects any access (open) to /dev/mem. The output should contain at
#    least the Pod name and namespace.
# 2. Use Falco to identify the Pod that accesses /dev/mem.
# 3. Scale the Deployment of that Pod to 0 replicas.
#    Do not modify the other Deployments.
#
# ssh node01  (use "sudo -i" if needed)
