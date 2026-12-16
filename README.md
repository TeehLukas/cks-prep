# CKS Practice Labs (Killercoda Edition)

17 hands-on CKS practice tasks. Every question lives in its own folder:

| File | Purpose |
|------|---------|
| `LabSetUp.bash` | prepares the (broken / insecure) scenario in the cluster |
| `Questions.bash` | the task text |
| `SolutionNotes.bash` | step-by-step solution (readable notes, can also be executed) |
| `Verify.bash` | checks your solution and prints ✔ / ✘ per requirement |
| `Cleanup.bash` | (only labs 01, 06, 16, 17) restores the control plane |

## How to use

1. Open the Killercoda Kubernetes playground (2 nodes: `controlplane` + `node01`):
   https://killercoda.com/playgrounds/scenario/kubernetes
2. Clone the repo on `controlplane` (you are root there):
   ```bash
   git clone https://github.com/TeehLukas/cks-prep.git
   cd cks-prep
   ```
3. Start a question (runs the setup and prints the task):
   ```bash
   ./scripts/run-question.sh 1
   ```
4. Solve it, then check your work:
   ```bash
   ./scripts/verify-question.sh 1
   ```
5. Stuck? `cat Question-01-*/SolutionNotes.bash`
6. Labs that change the API server: revert with `./scripts/cleanup-question.sh <nr>`.
   **Always run it after Question 17** (ImagePolicyWebhook blocks all new Pods - that is why it is the last lab).

Each lab is independent - you can do them in any order. A setup can be re-run
to reset the lab.

## Questions

| # | Topic | Where |
|---|-------|-------|
| 01 | Fix insecure kubelet (`anonymous-auth=false`, `authorization-mode=Webhook`) and etcd (`--client-cert-auth=true`) | controlplane |
| 02 | Create a TLS secret that is already referenced by a Deployment | cluster |
| 03 | Dockerfile (`USER nobody`) + Deployment securityContext (`runAsUser: 65535`, `readOnlyRootFilesystem`, `privileged: false`) | files + cluster |
| 04 | Custom Falco rule for `/dev/mem`, find the Pod, scale its Deployment to 0 | node01 (Falco) |
| 05 | Container securityContext (`runAsUser: 30000`, read-only root fs, no privilege escalation) | cluster |
| 06 | Audit logging: base policy + extra rules, log path, maxage, maxbackup | controlplane |
| 07 | NetworkPolicy: deny all ingress / allow only from one namespace | cluster |
| 08 | Ingress with TLS termination + `nginx.ingress.kubernetes.io/ssl-redirect: "true"` | cluster (ingress-nginx) |
| 09 | Disable SA token automount, mount the token via projected volume (read-only) | cluster |
| 10 | Upgrade worker node01 to the control plane version (drain/kubeadm/kubelet/uncordon) | node01 |
| 11 | `bom`: find the alpine image with libcrypto3 3.1.4-r5, create SPDX, remove container | cluster + bom |
| 12 | Pod Security Standard `restricted`: fix the Deployment | cluster |
| 13 | Secure Docker: remove user from `docker` group, socket `root:root`, no TCP | node01 (Docker) |
| 14 | Istio: enable sidecar injection (`istio-injection=enabled`) + PeerAuthentication mTLS `STRICT` (asked instead of Cilium in some exams) | cluster (Istio) |
| 15 | CiliumNetworkPolicy with mutual authentication + host access without auth | cluster (CRD only) |
| 16 | API server: no anonymous auth, `Node,RBAC`, `NodeRestriction`, delete `system:anonymous` binding | controlplane |
| 17 | ImagePolicyWebhook: admission plugin, AdmissionConfiguration, implicit deny | controlplane |

## Notes

- The setup scripts install what the exam environment would already have
  (Falco and Docker on node01, `bom`, ingress-nginx, Istio, the Cilium CRD). This
  needs internet access and can take 1-3 minutes.
- Killercoda does not use Cilium as CNI - in lab 15 only the CRD is installed,
  so policies are validated by the API server but not enforced.
- Backups of modified control-plane files are stored in `/root/.cks-prep-backup`
  (never keep backups inside `/etc/kubernetes/manifests/`!).
- Paths follow the killer.sh style: `/opt/course/<nr>/...`.
