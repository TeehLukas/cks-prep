# Question 16 - API server authentication / authorization
#
# The kubeadm cluster was set up insecurely: it allows unauthenticated and
# unauthorized access to the API server.
#
# Reconfigure the kube-apiserver so that:
#   1. anonymous authentication is forbidden
#   2. the authorization modes Node and RBAC are used (--authorization-mode=Node,RBAC)
#   3. the admission controller NodeRestriction is enabled
#
# Also delete the ClusterRoleBinding "system:anonymous".
#
# kubectl on controlplane uses an admin certificate and keeps working.
# Note: with --anonymous-auth=false the (unauthenticated) liveness probes of
# the kube-apiserver get 401 -> the kubelet restarts it every few minutes.
# Run ./scripts/cleanup-question.sh 16 when you are done.
