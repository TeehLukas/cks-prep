# Solution 16
# vim /etc/kubernetes/manifests/kube-apiserver.yaml
#    - --anonymous-auth=false
#    - --authorization-mode=Node,RBAC
#    - --enable-admission-plugins=NodeRestriction
M=/etc/kubernetes/manifests/kube-apiserver.yaml
cp $M /root/kube-apiserver.yaml.q16.bak       # backup OUTSIDE the manifests dir!
sed -i 's/--anonymous-auth=true/--anonymous-auth=false/' $M
sed -i 's/--authorization-mode=AlwaysAllow/--authorization-mode=Node,RBAC/' $M
grep -q -- '--enable-admission-plugins' $M || sed -i '/- kube-apiserver$/a\    - --enable-admission-plugins=NodeRestriction' $M

sleep 45
until kubectl get --raw=/readyz >/dev/null 2>&1; do sleep 5; done
kubectl delete clusterrolebinding system:anonymous

# test
curl -sk https://localhost:6443/api/v1/namespaces     # 401 Unauthorized
