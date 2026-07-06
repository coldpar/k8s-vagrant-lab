#!/bin/bash
set -e

CONTROL_IP="192.168.56.10"
POD_CIDR="10.244.0.0/16"  # matches Flannel defaults

kubeadm init \
  --apiserver-advertise-address=$CONTROL_IP \
  --pod-network-cidr=$POD_CIDR \
  --node-name control

# Set up kubeconfig for vagrant user
mkdir -p /home/vagrant/.kube
cp /etc/kubernetes/admin.conf /home/vagrant/.kube/config
chown vagrant:vagrant /home/vagrant/.kube/config

# Also expose kubeconfig on the host via shared folder
cp /etc/kubernetes/admin.conf /vagrant/admin.conf

# Install Flannel CNI
kubectl --kubeconfig=/etc/kubernetes/admin.conf \
  apply -f https://github.com/flannel-io/flannel/releases/latest/download/kube-flannel.yml

# Save the join command for workers
kubeadm token create --print-join-command > /vagrant/join.sh
chmod +x /vagrant/join.sh