#!/usr/bin/env bash
set -euo pipefail

echo ">> Crear el cluster"
kubeadm init --kubernetes-version=v1.36.8 --apiserver-advertise-address=192.168.56.10 --pod-network-cidr=10.244.0.0/16 --ignore-preflight-errors=NumCPU

echo ">> Permisos de kubectl"
export KUBECONFIG=/etc/kubernetes/admin.conf
mkdir -p /home/vagrant/.kube
cp /etc/kubernetes/admin.conf /home/vagrant/.kube/config
chown -R vagrant:vagrant /home/vagrant/.kube

echo ">> Calico (CNI)"
URL=https://raw.githubusercontent.com/projectcalico/calico/v3.33.1/manifests
kubectl create -f $URL/v3_projectcalico_org.yaml
kubectl create -f $URL/tigera-operator.yaml
until kubectl create -f /vagrant/config/calico.yaml; do sleep 5; done

echo ">> Invitacion para los workers"
kubeadm token create --print-join-command > /vagrant/join.sh

echo ">> Cluster creado"
