# Question 07 - NetworkPolicy
#
# Namespaces prod, data and dev exist (each has the label env=<name>).
#
# 1. Create a NetworkPolicy named "deny-policy" in namespace "prod" that
#    denies ALL ingress traffic to all Pods in "prod".
#
# 2. Create a NetworkPolicy named "allow-from-prod" in namespace "data" that
#    allows ingress traffic to all Pods in "data" ONLY from Pods in
#    namespace "prod". Traffic from all other namespaces must be denied.
#
# Test pods: prod/client and dev/client (busybox), services db.data and web.prod
#   kubectl -n prod exec client -- wget -qO- -T2 http://db.data
