# Question 09 - Disable API credential auto-mounting
#
# 1. Modify the ServiceAccount "stats-monitor-sa" in namespace "monitoring"
#    so that API credentials are NOT automatically mounted.
#
# 2. Modify the Deployment "stats-monitor" (namespace "monitoring") to inject
#    the ServiceAccount token manually:
#      - use a projected volume named "token"
#      - the token must be available at
#            /var/run/secrets/kubernetes.io/serviceaccount/token
#      - the volume must be mounted read-only
