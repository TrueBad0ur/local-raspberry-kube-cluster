# High availability and node tuning

Current cluster: kubeadm, single control plane (`master`, 10.10.10.70), Cilium (kube-proxy
replacement), MetalLB L2 pool `10.10.10.105-10.10.10.110`, Longhorn (1 replica per volume).
Workload HA is done with multiple replicas; control plane is a single point until more
control-plane nodes are added.

## HA control plane with kubeadm

`kubeadm` HA uses stacked etcd (one etcd member per control-plane node) and a virtual IP /
load balancer in front of the API server. `kube-vip` provides the VIP for bare metal:

```bash
# on the first control-plane node, generate a static kube-vip manifest (ARP, control-plane + services)
export VIP=10.10.10.10
export INTERFACE=eth0
KVVERSION=$(curl -sL https://api.github.com/repos/kube-vip/kube-vip/releases/latest | jq -r .tag_name)
sudo docker run --network host --rm ghcr.io/kube-vip/kube-vip:$KVVERSION \
  manifest daemonset --interface "$INTERFACE" --address "$VIP" --inCluster \
  --controlplane --services --arp --leaderElection > /etc/kubernetes/manifests/kube-vip.yaml
```

Use the VIP as the API endpoint when initialising the cluster (see `cluster/ansible/install.yml`,
which currently uses `10.10.10.70:6443` as `control_plane_endpoint`):

```bash
sudo kubeadm init --control-plane-endpoint=10.10.10.10:6443 --upload-certs \
  --service-cidr=10.96.0.0/12 --skip-phases=addon/kube-proxy
```

Additional control-plane nodes join with the certificate key printed by `kubeadm init`:

```bash
sudo kubeadm join 10.10.10.10:6443 \
  --token <token> \
  --discovery-token-ca-cert-hash sha256:<hash> \
  --control-plane --certificate-key <certificate-key>
```

Workers join with the command from `kubeadm token create --print-join-command`:

```bash
sudo kubeadm join 10.10.10.10:6443 --token <token> \
  --discovery-token-ca-cert-hash sha256:<hash>
```

## Load balancing

- MetalLB L2 pool (`configs/metallb/metallb.yaml`): `10.10.10.105-10.10.10.110`; the
  kgateway `http` service receives `10.10.10.105`.
- L2 mode announces the service IP from one node; it fails over to another speaker when the
  announcing node goes down. Use BGP (`BGPPeer`) if the network supports it.
- Gateway API routes are exposed through `configs/gateway-api/kgateway/gateway.yml`.

## Node hardening

Raise file/inotify limits (e.g. for Prometheus, Loki, tracee and many containers):

```bash
cat <<'EOF' | sudo tee /etc/sysctl.d/99-k8s-limits.conf
fs.inotify.max_user_instances=8192
fs.inotify.max_user_watches=524288
fs.file-max=2097152
EOF
sudo sysctl --system
```

Kubelet systemd limits and max pods (Debian/kubeadm install):

```bash
cat <<'EOF' | sudo tee /etc/systemd/system/kubelet.service.d/10-limits.conf
[Service]
LimitNOFILE=infinity
LimitNPROC=infinity
EOF
# set maxPods: 1000 in /var/lib/kubelet/config.yaml, then:
sudo systemctl daemon-reload
sudo systemctl restart kubelet
```

Keep swap disabled (see `cluster/ansible/install.yml`).

## Examples

- `healthProbes.yml`: deployment with startup/liveness/readiness probes
  (`truebad0ur/healthprobes:v1`).
- `hpa/`: nginx deployment + HPA manifest, `load.sh` load generator and helper commands.
