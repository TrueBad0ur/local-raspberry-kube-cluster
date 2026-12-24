#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

kubectl apply -f nginx-app.yml
kubectl apply -f hpa.yml
./load.sh
