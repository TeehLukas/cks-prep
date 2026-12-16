# Solution 02
kubectl -n secure-web create secret tls web-tls \
  --cert=/opt/course/2/web.crt --key=/opt/course/2/web.key

kubectl -n secure-web get secret web-tls        # TYPE kubernetes.io/tls
kubectl -n secure-web rollout status deploy web
kubectl -n secure-web get pods
