# Cluster bootstrap (Ansible)

Debian 13 nodes, containerd + kubeadm, Cilium CNI, no kube-proxy (Cilium kube-proxy replacement).
Kubernetes packages come from the local Nexus APT proxy (`k8s-v1.38-proxy`), matching the rest
of the cluster configs.

## Requirements

- Ansible on the control machine (`ansible-playbook`), SSH key `~/.ssh/id_rsa_private`
- `user` account with sudo on every node (`--ask-become-pass` asks for its password)
- Nexus APT proxy `k8s-v1.38-proxy` (`http://10.10.10.20:8093/repository/k8s-v1.38-proxy/`)
- Internet access on the control plane for Helm/Cilium/Gateway API install

## Usage

```bash
./run.sh install   # prepare nodes, kubeadm init on master, Cilium, join workers
./run.sh clear     # kubeadm reset + remove Kubernetes state on all nodes
```

`install` writes `config.yaml` (admin kubeconfig) next to this directory:

```bash
export KUBECONFIG=$PWD/cluster/ansible/config.yaml
kubectl get nodes
```

Versions are defined in `install.yml` (`kubernetes_version`, `kubernetes_package_version`,
`cilium_version`, `gateway_api_version`).
