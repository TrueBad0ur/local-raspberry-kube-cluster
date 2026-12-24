#!/bin/bash
# Standalone bootstrap; Argo CD deployment can be added later.
set -euo pipefail

CHART_VERSION="2.8.10"

helm repo add chaos-mesh https://charts.chaos-mesh.org
helm repo update chaos-mesh

# Chaos Mesh ships 23 CRDs; on slow/small control planes Helm's built-in CRD
# install + immediate wait can time out while the API server is still crunching.
# Install CRDs explicitly and wait for them to be Established before the release.
CRDS_FILE="$(mktemp)"
trap 'rm -f "$CRDS_FILE"' EXIT
helm show crds chaos-mesh/chaos-mesh --version "$CHART_VERSION" > "$CRDS_FILE"
kubectl apply --server-side --force-conflicts -f "$CRDS_FILE"

for crd in $(kubectl get crd -o name | grep '\.chaos-mesh\.org$'); do
  kubectl wait --for=condition=Established "$crd" --timeout=180s
done

helm upgrade --install chaos-mesh chaos-mesh/chaos-mesh \
  --namespace chaos-mesh --create-namespace \
  --version "$CHART_VERSION" \
  --skip-crds \
  --timeout 10m \
  -f values.yml
