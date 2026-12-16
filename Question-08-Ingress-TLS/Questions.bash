# Question 08 - Expose HTTPS via Ingress
#
# In namespace "web" there is a Deployment "web" with a Service "web" (port 80)
# and a TLS secret "web-cert" for the host web.cks.local.
# An ingress-nginx controller (IngressClass "nginx") is installed.
#
# Create an Ingress named "web" in namespace "web" that:
#   - routes https://web.cks.local/ (path /, pathType Prefix) to service web:80
#   - terminates TLS for host web.cks.local with secret "web-cert"
#   - redirects HTTP to HTTPS using the annotation:
#        nginx.ingress.kubernetes.io/ssl-redirect: "true"
#
# Test (NodePorts of the controller service):
#   kubectl -n ingress-nginx get svc ingress-nginx-controller
#   curl -kv --resolve web.cks.local:<https-nodeport>:<node-ip> https://web.cks.local:<https-nodeport>/
