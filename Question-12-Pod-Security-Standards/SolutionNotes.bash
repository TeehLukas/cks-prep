# Solution 12
kubectl -n team-red get events --sort-by=.lastTimestamp | tail -3
# violations: privileged, hostPath volume, allowPrivilegeEscalation != false,
#             capabilities not dropped, runAsNonRoot != true, seccompProfile missing
#
# kubectl -n team-red edit deploy restricted-app
#   spec:
#     template:
#       spec:
#         securityContext:
#           runAsNonRoot: true
#           runAsUser: 1000            # busybox image runs as root by default
#           seccompProfile:
#             type: RuntimeDefault
#         containers:
#         - name: app
#           securityContext:
#             privileged: false
#             allowPrivilegeEscalation: false
#             capabilities:
#               drop: ["ALL"]
#           (remove volumeMounts)
#         (remove the hostPath volume)
kubectl -n team-red patch deploy restricted-app --type=json -p='[
 {"op":"remove","path":"/spec/template/spec/volumes"},
 {"op":"remove","path":"/spec/template/spec/containers/0/volumeMounts"},
 {"op":"replace","path":"/spec/template/spec/containers/0/securityContext","value":
   {"privileged":false,"allowPrivilegeEscalation":false,"capabilities":{"drop":["ALL"]}}},
 {"op":"add","path":"/spec/template/spec/securityContext","value":
   {"runAsNonRoot":true,"runAsUser":1000,"seccompProfile":{"type":"RuntimeDefault"}}}
]'
kubectl -n team-red rollout status deploy restricted-app
kubectl -n team-red get pods
