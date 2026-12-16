# Solution 03

# 1. Dockerfile: replace "USER root" with "USER nobody"
sed -i 's/^USER root/USER nobody/' /opt/course/3/Dockerfile
grep USER /opt/course/3/Dockerfile

# 2. deployment.yaml (vim /opt/course/3/deployment.yaml):
#        securityContext:
#          runAsUser: 65535
#          readOnlyRootFilesystem: true
#          privileged: false
sed -i -e 's/runAsUser: 0/runAsUser: 65535/' \
       -e 's/readOnlyRootFilesystem: false/readOnlyRootFilesystem: true/' \
       -e 's/privileged: true/privileged: false/' /opt/course/3/deployment.yaml

# 3. apply
kubectl apply -f /opt/course/3/deployment.yaml
kubectl -n app-team rollout status deploy legacy-app
