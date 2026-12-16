# Solution 14

# 1. sidecar injection
kubectl label ns payment istio-injection=enabled
kubectl -n payment rollout restart deploy payment-api   # existing Pods only get the sidecar when re-created
kubectl -n payment rollout status deploy payment-api
kubectl -n payment get pods                             # READY 2/2

# 2. mTLS STRICT for the whole namespace
cat <<'YAML' | kubectl apply -f -
apiVersion: security.istio.io/v1
kind: PeerAuthentication
metadata:
  name: default
  namespace: payment
spec:
  mtls:
    mode: STRICT
YAML
kubectl -n payment get peerauthentication

# test: plaintext from outside the mesh is rejected
sleep 5
kubectl -n legacy exec client -- wget -qO- -T2 http://payment-api.payment || echo "blocked -> OK"
