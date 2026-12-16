# Question 12 - Pod Security Standards (restricted)
#
# Namespace "team-red" enforces the "restricted" Pod Security Standard.
# The Deployment "restricted-app" in this namespace cannot create any Pods.
#
# Fix the Deployment so that its Pods comply with the restricted standard
# and both replicas are Running.
#   - do NOT change the namespace labels
#   - do NOT change image or command of the container
#
# Hint: kubectl -n team-red describe rs   /   kubectl -n team-red get events
