# Solution 10
kubectl get nodes                                    # e.g. controlplane v1.34.1 / node01 v1.34.0
VER=$(kubectl get node controlplane -o jsonpath='{.status.nodeInfo.kubeletVersion}' | sed 's/^v//')

kubectl drain node01 --ignore-daemonsets --delete-emptydir-data --force

# Manually:  ssh node01 ; sudo -i ; then the commands inside the heredoc
ssh node01 "VER=$VER bash -s" <<'EOS'
apt-get update
apt-cache madison kubeadm | grep "$VER"               # package version e.g. 1.34.1-1.1
PKG=$(apt-cache madison kubeadm | awk '{print $3}' | grep "^$VER-" | head -1)

apt-mark unhold kubeadm
apt-get install -y kubeadm=$PKG
apt-mark hold kubeadm
kubeadm version -o short

kubeadm upgrade node

apt-mark unhold kubelet kubectl
apt-get install -y kubelet=$PKG kubectl=$PKG
apt-mark hold kubelet kubectl

systemctl daemon-reload
systemctl restart kubelet
EOS

kubectl uncordon node01
sleep 10
kubectl get nodes
