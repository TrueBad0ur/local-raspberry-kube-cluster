helm repo add codecentric https://codecentric.github.io/helm-charts
helm repo update

kubectl create namespace keycloak --dry-run=client -o yaml | kubectl apply -f -

# admin bootstrap creds, generated once, kept out of git:
kubectl create secret generic keycloak-admin-credentials -n keycloak \
  --from-literal=KC_BOOTSTRAP_ADMIN_USERNAME=admin \
  --from-literal=KC_BOOTSTRAP_ADMIN_PASSWORD="$(openssl rand -base64 18 | tr -d '=+/' | cut -c1-20)" \
  --dry-run=client -o yaml | kubectl apply -f -

# OIDC client secrets for the "homelab" realm import, mirroring the Secrets that
# argocd/monitoring already use (create after argocd-oidc-secret and grafana-oidc-secret exist):
#   kubectl create secret generic keycloak-realm-secrets -n keycloak \
#     --from-literal=ARGOCD_CLIENT_SECRET="$(kubectl get secret argocd-oidc-secret -n argo-cd -o jsonpath='{.data.oidc\.keycloak\.clientSecret}' | base64 -d)" \
#     --from-literal=GRAFANA_CLIENT_SECRET="$(kubectl get secret grafana-oidc-secret -n monitoring -o jsonpath='{.data.GF_AUTH_GENERIC_OAUTH_CLIENT_SECRET}' | base64 -d)"

helm upgrade -i --namespace keycloak --version 7.2.3 keycloak codecentric/keycloakx -f values.yml

# these creds only work on first boot (fresh/empty DB) - once the master realm exists,
# Keycloak ignores them; reset the "data" PVC to re-bootstrap.
