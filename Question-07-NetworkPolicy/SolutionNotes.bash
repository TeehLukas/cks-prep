# Solution 07
cat <<'YAML' | kubectl apply -f -
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: deny-policy
  namespace: prod
spec:
  podSelector: {}
  policyTypes:
  - Ingress
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-from-prod
  namespace: data
spec:
  podSelector: {}
  policyTypes:
  - Ingress
  ingress:
  - from:
    - namespaceSelector:
        matchLabels:
          env: prod          # or: kubernetes.io/metadata.name: prod
YAML

kubectl -n prod exec client -- wget -qO- -T2 http://db.data | head -2   # works
kubectl -n dev  exec client -- wget -qO- -T2 http://db.data              # times out
kubectl -n dev  exec client -- wget -qO- -T2 http://web.prod             # times out
