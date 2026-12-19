# gitops/ — Week 19: Advanced CI/CD & GitOps

GitOps and progressive-delivery config for the Paystream platform. Read and apply it with
the Week 19 lab guide.

## argocd/
- `paystream-app.yaml` — an Argo CD **Application** that syncs the Helm chart at
  `helm/paystream` from git into the `paystream` namespace, with automated sync, self-heal
  and prune. **Edit `repoURL`** to your own PUBLIC GitHub repo before applying.

  ```bash
  kubectl create namespace argocd
  kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
  kubectl apply -f gitops/argocd/paystream-app.yaml
  ```

## rollouts/
Install the Argo Rollouts controller once:

```bash
kubectl create namespace argo-rollouts
kubectl apply -n argo-rollouts -f https://github.com/argoproj/argo-rollouts/releases/latest/download/install.yaml
```

- `demo-bluegreen.yaml` — a colourful demo (argoproj/rollouts-demo) to *see* a **blue-green**
  release: active + preview Services, manual promote. (Lab 3)
- `demo-canary.yaml` — the same demo as a **canary**: stepped weights with pauses. (Lab 4)
- `transfer-rollout.yaml` — the **real transfer service** (paystream-backend) as a canary
  Rollout, reusing the chart's ConfigMap and Secret. Used in the Capstone to release v4 to a
  slice first and to catch a bad deploy on the canary and roll it back. Needs the Helm release
  deployed (for `paystream-config` and `paystream-secrets`).

Drive any rollout with the kubectl plugin:

```bash
kubectl argo rollouts get rollout <name> -n <ns> --watch
kubectl argo rollouts set image <name> <container>=<image>
kubectl argo rollouts promote <name>        # advance a step
kubectl argo rollouts promote <name> --full # jump to 100%
kubectl argo rollouts abort <name>          # stop and revert to stable
```

> Consumed by Weeks 20–22: when the Kenya estate is rebuilt from an empty AWS account, the
> transfer service goes in as a canary Rollout under Argo CD, so the first deploy of the
> rebuilt platform is already a safe, hands-off, git-driven release.
