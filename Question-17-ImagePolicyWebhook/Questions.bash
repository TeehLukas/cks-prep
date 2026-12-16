# Question 17 - ImagePolicyWebhook
#
# An image policy backend (scanner) should decide which images may run.
# All needed files are in /etc/kubernetes/bouncer/ :
#   admission-config.yaml  (AdmissionConfiguration)
#   kubeconfig.yaml        (connection to the backend)
#   *.crt / *.key          (certificates)
#
# 1. Complete kubeconfig.yaml: the backend is reachable at
#        https://image-bouncer.cks.local:1323/image_policy
# 2. Change the configuration so that images are DENIED if the backend is
#    not available (implicit deny).
# 3. Reconfigure the kube-apiserver:
#      - enable the admission plugin ImagePolicyWebhook (keep NodeRestriction)
#      - use the provided AdmissionConfiguration file
# 4. Test: the backend does not run, so creating a Pod must be denied:
#        kubectl run test --image=nginx
#
# !!! Afterwards run ./scripts/cleanup-question.sh 17 - otherwise NO new Pods
#     can be created in the cluster (later labs would fail).
