# Kubernetes Cluster with Vagrant + VirtualBox

A fully automated setup to provision a **multi-node Kubernetes cluster** on your local machine using Vagrant and VirtualBox. Designed for learning and experimenting with Kubernetes without needing a cloud provider.

---

## What You Get

- 1 Control plane node
- 2 Worker nodes
- Flannel CNI for pod networking
- containerd as the container runtime
- All nodes on a private host-only network

---

## Prerequisites

Make sure you have the following installed on your host machine (Windows, macOS, or Linux):

| Tool | Version | Download |
|------|---------|----------|
| VirtualBox | 7.0+ | https://www.virtualbox.org/wiki/Downloads |
| Vagrant | 2.3+ | https://developer.hashicorp.com/vagrant/downloads |

> **Note for Windows users:** Do not run your terminal as Administrator. VirtualBox registers VMs per user, and mixing elevated/non-elevated sessions causes permission errors.

---

## Project Structure

```
.
├── Vagrantfile
└── scripts/
    ├── common.sh      # Runs on every node (containerd, kubeadm, kubelet, kubectl)
    ├── control.sh     # Runs on control plane only (kubeadm init, Flannel, join token)
    └── worker.sh      # Runs on workers only (kubeadm join)
```

---

## Quick Start

### 1. Clone the repository

```bash
git clone https://github.com/YOUR_USERNAME/YOUR_REPO_NAME.git
cd YOUR_REPO_NAME
```

### 2. Add the Ubuntu base box

Before downloading the base image that will be used for your cluster VMs, its a good idea to choose a custom folder where Vagrant will put the nodes config - this will be helpful if you have a second drive with more storage.. in this case you can run the following powershell command (it's optional !!)

```bash
cmd /c setx VAGRANT_HOME "D:\Vagrant\.vagrant.d" /M
```
```bash
vagrant box add bento/ubuntu-22.04
```

### 3. Start the cluster
In order to use VirtualBox as your VMs providers, you should disable Microsoft HyberV by running this command on Powershell (Admin mode)


```bash
Disable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All
```


Before starting the cluster, you have to disable 



```bash
vagrant up
```

This will:
1. Create 3 VMs (control, worker1, worker2)
2. Install containerd, kubeadm, kubelet, and kubectl on each
3. Initialize the control plane with `kubeadm init`
4. Install Flannel for pod networking
5. Automatically join both workers to the cluster

Total time: **~10–15 minutes** depending on your internet speed.

---

## Accessing the Cluster

### SSH into any node

```bash
vagrant ssh control
vagrant ssh worker1
vagrant ssh worker2
```

### Verify the cluster is up

```bash
vagrant ssh control
kubectl get nodes
```

Expected output:

```
NAME      STATUS   ROLES           AGE   VERSION
control   Ready    control-plane   10m   v1.29.x
worker1   Ready    <none>          8m    v1.29.x
worker2   Ready    <none>          8m    v1.29.x
```

> If nodes show `NotReady`, wait 1–2 minutes for Flannel to finish initializing.

### Use kubectl from your host machine

The kubeconfig is automatically exported to the project folder:

```bash
export KUBECONFIG=./admin.conf
kubectl get nodes
```

---

## Node Configuration

| Node | IP | CPUs | RAM |
|------|----|------|-----|
| control | 192.168.56.10 | 2 | 2048 MB |
| worker1 | 192.168.56.11 | 2 | 2048 MB |
| worker2 | 192.168.56.12 | 2 | 2048 MB |

---

## Common Commands

### Managing the cluster

```bash
# Start all VMs
vagrant up

# Check VM status
vagrant status

# Shut down (can restart later)
vagrant halt

# Suspend (saves state, faster resume)
vagrant suspend

# Resume after halt or suspend
vagrant up / vagrant resume

# Destroy everything (full reset)
vagrant destroy -f
```

### Reprovisioning a specific node

```bash
# Re-run scripts without recreating the VM
vagrant provision worker1

# Reboot and re-run scripts
vagrant reload worker1 --provision

# Full reset of one node
vagrant destroy worker1 -f && vagrant up worker1
```

---

## Troubleshooting

### kubectl returns "connection refused" on localhost:8080

kubectl has no kubeconfig loaded. Run:

```bash
mkdir -p ~/.kube
cp /etc/kubernetes/admin.conf ~/.kube/config
```

### Worker failed to join the cluster

The join token may have expired (tokens last 24 hours). Generate a new one from the control plane and re-provision:

```bash
vagrant ssh control
kubeadm token create --print-join-command > /vagrant/join.sh
exit
vagrant provision worker1
```

### VBoxManage E_ACCESSDENIED error on Windows

This is a VirtualBox lock/permissions issue. Fix:

```powershell
taskkill /F /IM VBoxSVC.exe
taskkill /F /IM VBoxHeadless.exe
```

Then retry `vagrant up`. Make sure you are **not** running as Administrator.

### sysctl warnings during provisioning

```
sysctl: setting key "net.ipv4.conf.all.accept_source_route": Invalid argument
```

These are harmless. VirtualBox does not support those kernel parameters, but Kubernetes does not require them.

---

## Scaling Workers

To add more worker nodes, edit the `Vagrantfile`:

```ruby
NUM_WORKERS = 3  # Change this number
```

Then:

```bash
vagrant up worker3
```

---

## How It Works

```
Your Machine
└── Vagrantfile + shell scripts → vagrant up
    └── VirtualBox (private network 192.168.56.0/24)
        ├── control  (kubeadm init → API server, etcd, scheduler, controller)
        ├── worker1  (kubeadm join)
        └── worker2  (kubeadm join)
```

Each node goes through the same base provisioning (`common.sh`):
- Swap is disabled (required by kubelet)
- Kernel modules `overlay` and `br_netfilter` are loaded
- containerd is installed and configured with systemd cgroup driver
- kubeadm, kubelet, and kubectl are installed at a pinned version

The control plane then runs `kubeadm init`, installs Flannel, and writes the join command to `/vagrant/join.sh` (a shared folder visible to all VMs). Workers wait for that file and run it automatically.

---

## Requirements Summary

- 6+ GB of free RAM (2 GB × 3 nodes)
- 20+ GB of free disk space
- A 64-bit CPU with virtualization enabled in BIOS (Intel VT-x / AMD-V)

---

## License
Author: Soufiane Rouas

2026

MIT — free to use, modify, and share.
