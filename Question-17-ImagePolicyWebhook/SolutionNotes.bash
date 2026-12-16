# Solution 17
B=/etc/kubernetes/bouncer

# 1. kubeconfig: set the server
sed -i 's#^    server:.*#    server: https://image-bouncer.cks.local:1323/image_policy#' $B/kubeconfig.yaml

# 2. implicit deny
sed -i 's/defaultAllow: true/defaultAllow: false/' $B/admission-config.yaml

# 3. vim /etc/kubernetes/manifests/kube-apiserver.yaml
#    - --enable-admission-plugins=NodeRestriction,ImagePolicyWebhook
#    - --admission-control-config-file=/etc/kubernetes/bouncer/admission-config.yaml
#    volumeMounts:
#    - mountPath: /etc/kubernetes/bouncer
#      name: bouncer
#      readOnly: true
#    volumes:
#    - name: bouncer
#      hostPath:
#        path: /etc/kubernetes/bouncer
#        type: DirectoryOrCreate
M=/etc/kubernetes/manifests/kube-apiserver.yaml
cp $M /root/kube-apiserver.yaml.q17.bak       # backup OUTSIDE the manifests dir!
grep -q -- '--enable-admission-plugins=.*ImagePolicyWebhook' $M || sed -i -E 's/(--enable-admission-plugins=[^ ]*)$/\1,ImagePolicyWebhook/' $M
sed -i '/- kube-apiserver$/a\    - --admission-control-config-file=/etc/kubernetes/bouncer/admission-config.yaml' $M
sed -i '/^    volumeMounts:/a\    - mountPath: /etc/kubernetes/bouncer\n      name: bouncer\n      readOnly: true' $M
sed -i '/^  volumes:/a\  - name: bouncer\n    hostPath:\n      path: /etc/kubernetes/bouncer\n      type: DirectoryOrCreate' $M

# 4. wait and test
sleep 45
until kubectl get --raw=/readyz >/dev/null 2>&1; do sleep 5; done
kubectl run test --image=nginx || true   # Error from server (Forbidden): ... image-bouncer.cks.local ...
