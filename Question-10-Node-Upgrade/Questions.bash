# Question 10 - Upgrade a worker node
#
# The worker node node01 runs an older Kubernetes version than the
# control plane (kubectl get nodes).
#
# Upgrade kubeadm, kubelet and kubectl on node01 to exactly the version of
# the control plane node. Drain the node before and make it schedulable
# again afterwards.
