# Question 03 - Dockerfile & Deployment security best practices
#
# Analyse and fix the following files (do not add new instructions/fields,
# only modify the existing insecure ones):
#
# 1. /opt/course/3/Dockerfile
#    The container must not run as root -> use "USER nobody".
#
# 2. /opt/course/3/deployment.yaml  (Deployment "legacy-app", namespace "app-team")
#    The container securityContext must use:
#       runAsUser: 65535
#       readOnlyRootFilesystem: true
#       privileged: false
#
# 3. Apply the fixed manifest so the running Deployment uses the new settings.
#    (Building the image is NOT required.)
