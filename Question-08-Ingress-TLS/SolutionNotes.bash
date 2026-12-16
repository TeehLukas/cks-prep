# Solution 08
cat <<'YAML' | kubectl apply -f -
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: web
  namespace: web
  annotations:
    nginx.ingress.kubernetes.io/ssl-redirect: "true"
spec:
  ingressClassName: nginx
  tls:
  - hosts:
    - web.cks.local
    secretName: web-cert
  rules:
  - host: web.cks.local
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: web
            port:
              number: 80
YAML
# (imperative: kubectl -n web create ingress web --class=nginx \
#    --rule="web.cks.local/*=web:80,tls=web-cert" \
#    --annotation nginx.ingress.kubernetes.io/ssl-redirect=true)

IP=$(kubectl get nodes -o jsonpath='{.items[0].status.addresses[?(@.type=="InternalIP")].address}')
HTTP=$(kubectl -n ingress-nginx get svc ingress-nginx-controller -o jsonpath='{.spec.ports[?(@.name=="http")].nodePort}')
HTTPS=$(kubectl -n ingress-nginx get svc ingress-nginx-controller -o jsonpath='{.spec.ports[?(@.name=="https")].nodePort}')
sleep 10
curl -s -o /dev/null -w '%{http_code}\n' -H 'Host: web.cks.local' http://$IP:$HTTP/              # 308 redirect
curl -sk -o /dev/null -w '%{http_code}\n' --resolve web.cks.local:$HTTPS:$IP https://web.cks.local:$HTTPS/  # 200
