# Question 06 - Audit logging
#
# Enable audit logging in the cluster (kube-apiserver, log backend):
#
# 1. Use the base policy /etc/kubernetes/logpolicy/sample-policy.yaml
# 2. Write the logs to /var/log/kubernetes/audit-logs.txt
# 3. Retain old log files for 10 days
# 4. Keep at most 2 old (rotated) log files
#
# The base policy only specifies what NOT to log. Extend it so that it logs:
#   - namespace changes at level RequestResponse
#   - the request body of deployments changes in namespace "front-apps"
#   - ConfigMap and Secret changes in all namespaces at level Metadata
#   - a catch-all rule that logs all other requests at level Metadata
#
# Make sure the kube-apiserver is running and writes the log file.
