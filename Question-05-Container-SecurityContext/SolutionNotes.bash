# Solution 05
# kubectl -n team-green edit deploy immutable-app
#   containers:
#   - name: app
#     securityContext:
#       runAsUser: 30000
#       readOnlyRootFilesystem: true
#       allowPrivilegeEscalation: false
kubectl -n team-green patch deploy immutable-app --type=json -p='[
 {"op":"replace","path":"/spec/template/spec/containers/0/securityContext","value":
   {"runAsUser":30000,"readOnlyRootFilesystem":true,"allowPrivilegeEscalation":false}}]'
kubectl -n team-green rollout status deploy immutable-app

# test
kubectl -n team-green exec deploy/immutable-app -- id            # uid=30000
kubectl -n team-green exec deploy/immutable-app -- touch /x || true   # Read-only file system
