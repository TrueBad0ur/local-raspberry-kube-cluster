#!/bin/bash
# Standalone bootstrap; Argo CD deployment can be added later.
set -e

helm repo add argo https://argoproj.github.io/argo-helm
helm repo update argo
helm upgrade --install argo-rollouts argo/argo-rollouts \
  --namespace argo-rollouts --create-namespace \
  --version 2.44.2 \
  -f values.yml
