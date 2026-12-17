#!/usr/bin/env bash
# Packages every chart under charts/*/ into charts/repo/ and rebuilds index.yaml.
# The repo is served as a Helm repository from raw.githubusercontent.com:
#   https://raw.githubusercontent.com/<owner>/<repo>/main/charts/repo
# Run it after changing a chart (and bumping its version), then commit and push.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
BASE_URL="${BASE_URL:-https://raw.githubusercontent.com/RiCMasetti/krateo-aws-argocd/main/charts/repo}"
mkdir -p repo
for chart in */Chart.yaml; do
  dir="$(dirname "$chart")"
  [ "$dir" = repo ] && continue
  helm lint "$dir"
  helm package "$dir" --destination repo
done
helm repo index repo --url "$BASE_URL"
echo "Published: $(ls repo/*.tgz | xargs -n1 basename | tr '\n' ' ')"
