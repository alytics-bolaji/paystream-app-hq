# security/ — Paystream DevSecOps (Week 18)

Security moved from an afterthought into the build. This folder holds the four
controls that answer the incident of the week: a penetration test found a
critical CVE in a base image already running in Kenya production, and the
Central Bank asked who can read wallet data.

| Control | What it does | Files |
|---------|--------------|-------|
| **Scan images** | Trivy fails the build on HIGH/CRITICAL image or dependency CVEs | `.github/workflows/security.yml`, `.trivyignore` |
| **Scan secrets** | gitleaks fails the build if a credential is committed | `.github/workflows/security.yml`, `.gitleaks.toml` |
| **Vault secrets** | the DB password lives in AWS Secrets Manager, pulled in by External Secrets, not in git | `secrets/`, `external-secrets/` |
| **RBAC** | developers can debug but cannot read the wallet Secret | `rbac.yaml` |

## The pipeline gate

`.github/workflows/security.yml` runs on every pull request to `main`:
secret scan, image scan, and a dependency/manifest scan. A finding fails the PR,
so a vulnerable image or a leaked key never reaches production. (A SonarQube
static-analysis job is included but disabled until you add a SonarCloud token.)

## Secrets: out of git, into a manager

1. `secrets/` is Terraform that stores the DB credentials in AWS Secrets Manager.
2. `external-secrets/` wires the cluster to that manager with the External
   Secrets Operator: a `SecretStore` (where to look) and an `ExternalSecret`
   (what to fetch). The operator creates the `paystream-secrets` Kubernetes
   Secret the app already reads — so nothing in the app changes, but the
   password is no longer in `k8s/secret.yaml` or git.

These manifests use the `external-secrets.io/v1` API, which current operators
serve. If `kubectl apply` reports 'no matches for kind', first make sure the
operator is installed (Week 18 lab, Lab 3). If it is installed and only serves
`v1beta1` (an older operator), change the `apiVersion` in the two files.

## RBAC: who can read wallet data

`rbac.yaml` gives the API its own ServiceAccount, a developer Role that can see
pods and logs but **not** Secrets, and a secret-reader Role scoped to the single
`paystream-secrets` Secret. Prove it with `kubectl auth can-i`.
