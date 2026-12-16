# Solution 01
# (the commands below can also be executed: bash SolutionNotes.bash)

# --- kubelet: edit /var/lib/kubelet/config.yaml --------------------------
# authentication:
#   anonymous:
#     enabled: false        # <- was true
#   webhook:
#     enabled: true
# authorization:
#   mode: Webhook           # <- was AlwaysAllow
sed -i '/^  anonymous:/,/enabled:/ s/enabled: true/enabled: false/' /var/lib/kubelet/config.yaml
sed -i 's/^  mode: AlwaysAllow/  mode: Webhook/' /var/lib/kubelet/config.yaml
systemctl daemon-reload
systemctl restart kubelet
systemctl status kubelet --no-pager | head -5

# --- etcd: edit /etc/kubernetes/manifests/etcd.yaml -------------------------
#    - --client-cert-auth=true      # <- was false
sed -i 's/--client-cert-auth=false/--client-cert-auth=true/' /etc/kubernetes/manifests/etcd.yaml

# wait until etcd + apiserver are back
sleep 30
kubectl get nodes
kubectl -n kube-system get pods

# Check:
# kubectl get --raw /api/v1/nodes/controlplane/proxy/configz | grep -o '"anonymous":{[^}]*}'
# curl -sk https://localhost:10250/pods        -> 401 Unauthorized
