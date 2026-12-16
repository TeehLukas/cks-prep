# Solution 11
kubectl -n alpine get deploy alpine -o jsonpath='{range .spec.template.spec.containers[*]}{.name}{"  "}{.image}{"\n"}{end}'

# check the package version in every container
for c in alpine-a alpine-b alpine-c; do
  echo "$c: $(kubectl -n alpine exec deploy/alpine -c $c -- apk info -v 2>/dev/null | grep libcrypto)"
done
# (alternative: bom generate --image alpine:3.19.1 | grep -A2 libcrypto3)
# -> alpine-b uses alpine:3.19.1 with libcrypto3-3.1.4-r5

bom generate --image alpine:3.19.1 --output /opt/course/11/alpine.spdx
# (bom >= 0.7 writes JSON by default, --format tag-value for the classic format)
grep -A1 '"name": "libcrypto3"' /opt/course/11/alpine.spdx | head -2

# remove container alpine-b (kubectl -n alpine edit deploy alpine  -> delete the alpine-b block)
IDX=$(kubectl -n alpine get deploy alpine -o jsonpath='{range .spec.template.spec.containers[*]}{.name}{"\n"}{end}' | grep -n '^alpine-b$' | cut -d: -f1)
kubectl -n alpine patch deploy alpine --type=json -p="[{\"op\":\"remove\",\"path\":\"/spec/template/spec/containers/$((IDX-1))\"}]"
kubectl -n alpine rollout status deploy alpine
