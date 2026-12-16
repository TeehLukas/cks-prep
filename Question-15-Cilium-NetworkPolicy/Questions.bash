# Question 15 - CiliumNetworkPolicy with mutual authentication
#
# Namespace "payments" runs the Deployment "payments-api" (Pod label app=payments-api).
#
# 1. Create a CiliumNetworkPolicy named "allow-checkout-mtls" in namespace
#    "payments" that allows ingress to the Pods of Deployment "payments-api"
#    from all Pods in namespace "checkout". Mutual authentication must be
#    required for this traffic.
#
# 2. Create a CiliumNetworkPolicy named "allow-host" in namespace "payments"
#    that allows the host (node) to reach the Pods of Deployment
#    "payments-api" WITHOUT mutual authentication (e.g. health checks).
#
# Note: on Killercoda Cilium is not the CNI - only the CRD is installed,
#       so the policies are validated by the API server but not enforced.
