#!/bin/bash
# Standalone bootstrap; normally deployed by Argo CD (configs/argocd/configs/apps/metallb.yaml).
set -e

helm repo add metallb https://metallb.github.io/metallb
helm repo update metallb
helm upgrade -i --create-namespace --namespace metallb-system --version 0.16.2 metallb metallb/metallb
kubectl apply -f metallb.yaml
