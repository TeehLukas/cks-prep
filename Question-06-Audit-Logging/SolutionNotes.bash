# Solution 06

# 1) extend the policy (rules are evaluated top-down, first match wins -> catch-all LAST)
cat >> /etc/kubernetes/logpolicy/sample-policy.yaml <<'YAML'
  - level: RequestResponse
    resources:
    - group: ""
      resources: ["namespaces"]
  - level: Request
    resources:
    - group: "apps"
      resources: ["deployments"]
    namespaces: ["front-apps"]
  - level: Metadata
    resources:
    - group: ""
      resources: ["secrets", "configmaps"]
  - level: Metadata
YAML

# 2) vim /etc/kubernetes/manifests/kube-apiserver.yaml
#   - command:
#     - kube-apiserver
#     - --audit-policy-file=/etc/kubernetes/logpolicy/sample-policy.yaml
#     - --audit-log-path=/var/log/kubernetes/audit-logs.txt
#     - --audit-log-maxage=10
#     - --audit-log-maxbackup=2
#   ...
#     volumeMounts:
#     - mountPath: /etc/kubernetes/logpolicy/sample-policy.yaml
#       name: audit-policy
#       readOnly: true
#     - mountPath: /var/log/kubernetes/
#       name: audit-logs
#   ...
#   volumes:
#   - name: audit-policy
#     hostPath:
#       path: /etc/kubernetes/logpolicy/sample-policy.yaml
#       type: File
#   - name: audit-logs
#     hostPath:
#       path: /var/log/kubernetes/
#       type: DirectoryOrCreate
M=/etc/kubernetes/manifests/kube-apiserver.yaml
cp $M /root/kube-apiserver.yaml.bak          # backup OUTSIDE the manifests dir!
sed -i '/- kube-apiserver$/a\    - --audit-policy-file=/etc/kubernetes/logpolicy/sample-policy.yaml\n    - --audit-log-path=/var/log/kubernetes/audit-logs.txt\n    - --audit-log-maxage=10\n    - --audit-log-maxbackup=2' $M
sed -i '/^    volumeMounts:/a\    - mountPath: /etc/kubernetes/logpolicy/sample-policy.yaml\n      name: audit-policy\n      readOnly: true\n    - mountPath: /var/log/kubernetes/\n      name: audit-logs' $M
sed -i '/^  volumes:/a\  - name: audit-policy\n    hostPath:\n      path: /etc/kubernetes/logpolicy/sample-policy.yaml\n      type: File\n  - name: audit-logs\n    hostPath:\n      path: /var/log/kubernetes/\n      type: DirectoryOrCreate' $M

# 3) wait for the apiserver and check
sleep 45
until kubectl get --raw=/readyz >/dev/null 2>&1; do sleep 5; done
tail -2 /var/log/kubernetes/audit-logs.txt
# if the apiserver does not come back: crictl ps -a | grep apiserver ; crictl logs <id>
#                                       or: cat /var/log/pods/kube-system_kube-apiserver-*/*/*
