# k8s-platform-from-scratch

A three-node Kubernetes cluster built with kubeadm on local virtual machines and created entirely from code.

It is the base of a larger platform that will run an application with GitOps, monitoring and documented failure recovery, all on a single PC.

## Architecture

```mermaid
flowchart TB
  subgraph PC["Windows PC - VirtualBox private network 192.168.56.0/24"]
    CP["control-plane<br/>192.168.56.10"]
    W1["worker-1<br/>192.168.56.11"]
    W2["worker-2<br/>192.168.56.12"]
    CP --- W1
    CP --- W2
  end
```

| Component | Choice |
|---|---|
| Virtual machines | Vagrant + VirtualBox, Ubuntu 24.04 |
| Kubernetes | 1.36, installed with kubeadm |
| Container runtime | containerd 2 |
| Pod network | Calico 3.33 (VXLAN), `10.244.0.0/16` |

## Quick start

Requirements: VirtualBox, Vagrant and about 7 GB of free RAM.

```powershell
cd cluster
vagrant up
vagrant ssh control-plane -c "kubectl get nodes -o wide"
```

The three nodes should be `Ready` after a few minutes. `vagrant destroy` removes everything.

## How it works

| File | What it does |
|---|---|
| `cluster/Vagrantfile` | Defines the three machines and runs the scripts |
| `cluster/scripts/01-common.sh` | Prepares every node: swap, kernel modules, containerd, kubeadm |
| `cluster/scripts/02-control-plane.sh` | Creates the cluster and installs Calico |
| `cluster/scripts/03-worker.sh` | Joins a worker to the cluster |
| `cluster/config/calico.yaml` | Pod network configuration |

## Design decisions

**kubeadm instead of k3s.** k3s is easier, but it hides most of the setup. I wanted to understand each part of the cluster and practise for the CKA exam.

**Calico as the network plugin.** It is widely used and supports Network Policies, which I will use to restrict access to the database.

**One CPU for the control plane.** kubeadm asks for two, but the VM kept hanging at boot with two (see below). I skip only that check. This is fine for a lab, not for production.

## Problems I solved

**Virtual machines hanging at boot.** Vagrant timed out while VirtualBox showed the VM as running. The VM console showed that Ubuntu had stopped at `Loading essential drivers`. VirtualBox was running on top of Hyper-V, and the machines with two CPUs were the ones that hung. With one CPU they boot normally.

**A node that was `Ready` with the wrong IP.** `worker-2` had registered with `10.0.2.15`, the NAT address that VirtualBox gives to every machine. I found it with `kubectl get nodes -o wide`. The kubelet settings file had been written before installing the package and was then replaced by an empty one. The script now installs first and configures afterwards.
