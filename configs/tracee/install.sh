# Tracee needs eBPF CO-RE support: CONFIG_DEBUG_INFO_BTF and CONFIG_UPROBE_EVENTS on every
# node kernel (Raspberry Pi nodes use the custom kernel built per "Kernel recompilation" in
# the root README, otherwise /sys/kernel/btf/vmlinux is missing and Tracee crashes).
#
# Standalone bootstrap; normally deployed by Argo CD (configs/argocd/configs/apps/tracee.yaml).

helm repo add aqua-tracee https://aquasecurity.github.io/helm-charts
helm repo update aqua-tracee
helm upgrade --install my-tracee aqua-tracee/tracee --version 0.24.1 -n tracee --create-namespace -f values.yml
kubectl apply -f policy.yml -f service.yml -f servicemonitor.yml -f dashboard-configmap.yml
