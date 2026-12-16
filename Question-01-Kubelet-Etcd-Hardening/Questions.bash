# Question 01 - Fix insecure kubelet and etcd
#
# A CIS Benchmark run against the kubeadm cluster found the following
# violations on node controlplane. Fix all of them:
#
# kubelet (node controlplane):
#   1. Ensure that anonymous authentication is disabled   (anonymous-auth=false)
#   2. Ensure that the authorization mode is Webhook       (--authorization-mode=Webhook)
#
# etcd:
#   3. Ensure that --client-cert-auth is set to true
#
# Make sure the kubelet and the cluster are running/healthy afterwards.
#
# Hints:
#   kubelet config : /var/lib/kubelet/config.yaml
#   etcd manifest  : /etc/kubernetes/manifests/etcd.yaml
