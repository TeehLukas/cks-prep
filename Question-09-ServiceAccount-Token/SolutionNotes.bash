# Solution 09
# 1. ServiceAccount
kubectl -n monitoring patch sa stats-monitor-sa -p '{"automountServiceAccountToken": false}'
#    (or kubectl edit sa ... and add on top level:  automountServiceAccountToken: false)

# 2. Deployment (kubectl -n monitoring edit deploy stats-monitor)
#    spec.template.spec:
#      volumes:
#      - name: token
#        projected:
#          sources:
#          - serviceAccountToken:
#              path: token
#              expirationSeconds: 3600
#      containers:
#      - name: monitor
#        volumeMounts:
#        - name: token
#          mountPath: /var/run/secrets/kubernetes.io/serviceaccount
#          readOnly: true
kubectl -n monitoring patch deploy stats-monitor --type=strategic -p '
spec:
  template:
    spec:
      volumes:
      - name: token
        projected:
          sources:
          - serviceAccountToken:
              path: token
              expirationSeconds: 3600
      containers:
      - name: monitor
        volumeMounts:
        - name: token
          mountPath: /var/run/secrets/kubernetes.io/serviceaccount
          readOnly: true
'
kubectl -n monitoring rollout status deploy stats-monitor
kubectl -n monitoring exec deploy/stats-monitor -- cat /var/run/secrets/kubernetes.io/serviceaccount/token
