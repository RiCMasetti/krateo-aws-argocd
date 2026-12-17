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

## What is not in this repo

The domain, the hosted zone and anything account-specific. `infra/scripts/bootstrap-argocd.sh` applies those
objects from `infra/manifests/` (Gateway, TLS store, ClusterIssuer, Certificate) and creates the Secret
`krateo-installer-values` (the hostnames) that the Krateo `HelmChart` reads through `valuesSecrets`.

## Two modes

- `gitops_repo_url = ""` in `infra/live/demo/env.hcl`: the script applies `apps/*.yaml` directly.
  Works with no Git server, as long as the Applications point at Helm repositories.
  Files marked `# requires-git` (such as `krateo.yaml`) are skipped in this mode.
- `gitops_repo_url` set: the script applies the root app, and Argo CD follows Git from then on.
  The URL must be a public `https://` repository (private repositories are not supported).
  Do not host this repo in Gitea: Gitea is lost on every rebuild.

## Publishing

This folder is its own Git repository (`https://github.com/RiCMasetti/krateo-aws-argocd`, public).
It must never contain secrets or account-specific values. Push changes from here, not from the parent folder:

```sh
cd gitops && git add -A && git commit -m "..." && git push
```

## Helm charts (`charts/`)

`charts/app-environment/` is the "App Environment" product that Krateo offers
to developers (a chart with a `values.schema.json`, which drives the portal
form). `charts/publish.sh` packages it into `charts/repo/`, which GitHub serves
as a Helm repository:

```
https://raw.githubusercontent.com/RiCMasetti/krateo-aws-argocd/main/charts/repo
```

A Krateo `CompositionDefinition` points at that repository, chart name and
version. To release a new version: bump `version` in `Chart.yaml`, run
`charts/publish.sh`, commit and push. The root Argo CD app only reads `apps/`,
so `charts/` does not affect the cluster by itself.
