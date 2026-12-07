# GitOps content

Everything the cluster runs on top of RKE2 is declared here and synced by Argo CD.
The cluster is rebuilt often, so nothing in it may exist only in the cluster.

- `bootstrap/root-app.yaml`: the app-of-apps. Applied once by `infra/scripts/bootstrap-argocd.sh`.
- `apps/`: one Argo CD `Application` per component. Add a file here and it is deployed.

| App | What | Pinned version |
|---|---|---|
| `aws-ebs-csi-driver` | EBS volumes for PVCs, default StorageClass `gp3` | chart 2.69.0 |
| `krateo` | Krateo PlatformOps (installer chart, via an RKE2 `HelmChart` object) | installer 0.3.469 |

Argo CD itself is installed by the bootstrap script (chart `argo-cd` 10.20.4), not from here.

## Two modes

- `gitops_repo_url = ""` in `infra/live/demo/env.hcl`: the script applies `apps/*.yaml` directly.
  Works with no Git server, as long as the Applications point at Helm repositories.
  Files marked `# requires-git` (such as `krateo.yaml`) are skipped in this mode.
- `gitops_repo_url` set: the script applies the root app, and Argo CD follows Git from then on.
  For an SSH URL of a private repo, run `make deploy-key` once and add the printed public key as a
  read-only deploy key on the repository. The private key goes to SSM Parameter Store, never to the Git repo. Do not host this repo in Gitea: Gitea is lost on every rebuild.

## Publishing

This folder is its own Git repository (`https://github.com/RiCMasetti/krateo-aws-argocd`, public).
It must never contain secrets or account-specific values. Push changes from here, not from the parent folder:

```sh
cd gitops && git add -A && git commit -m "..." && git push
```
