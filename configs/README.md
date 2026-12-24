# Cluster configuration

Active applications are deployed by Argo CD from `configs/argocd/configs/apps/`; each app
manifest points at the matching folder here for Helm values, extra manifests and bootstrap
prerequisites:

| App | Config |
| --- | --- |
| anime | `configs/anime/website-chart` |
| argocd | `configs/argocd` |
| argocd-image-updater | `configs/argocd-image-updater` (pinned to chart 0.14.x, annotation-based) |
| keycloak | `configs/keycloak` |
| kgateway | `configs/gateway-api/kgateway` (Gateway API CRDs v1.6.1 prerequisite) |
| kubevalet | external repo `TrueBad0ur/kubevalet` |
| loki | `configs/loki` |
| longhorn | `configs/longhorn` |
| metallb | `configs/metallb` |
| monitoring | `configs/monitoring/kube-prometheus-stack` |
| promtail | `configs/promtail` |
| tracee | `configs/tracee` (needs BTF + `CONFIG_UPROBE_EVENTS` kernel) |

Bootstrap secrets are not stored in git; see the comments in `configs/argocd/configs/apps/*.yaml`
and `install.sh` scripts. `configs/*` folders not listed above are legacy/experimental configs
kept for reference.

![Current scheme](../pics/scheme.jpg)
