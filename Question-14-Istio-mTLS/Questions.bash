# Question 14 - Istio: sidecar injection + mTLS STRICT
#
# Istio is installed in the cluster. Namespace "payment" runs the Deployment
# "payment-api" (Service payment-api:80) - currently WITHOUT Istio sidecars.
#
# 1. Enable automatic Istio sidecar injection for namespace "payment".
#    Make sure the existing Pods of "payment-api" get the sidecar
#    (Pods must show 2/2 Ready).
#
# 2. Enforce mutual TLS in STRICT mode for all workloads in namespace
#    "payment" (PeerAuthentication named "default").
#
# Test: a Pod outside the mesh must no longer reach the service:
#   kubectl -n legacy exec client -- wget -qO- -T2 http://payment-api.payment
