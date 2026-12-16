# Question 05 - Container security context / immutability
#
# Modify the Deployment "immutable-app" in namespace "team-green" so that its
# container is immutable and hardened:
#
#   runAsUser: 30000
#   readOnlyRootFilesystem: true
#   allowPrivilegeEscalation: false
#
# (set these in the container's securityContext)
# The Deployment must be running afterwards.
