#!/bin/bash
echo "Installing BanKonG on first zone"
kubectl config use-context k3d-KongMeshZone1
kubectl apply -f demo-systems/bankong/frontend.yaml -f demo-systems/bankong/orders.yaml -f demo-systems/bankong/transactions-zone1.yaml -n bankong

echo "Installing BanKonG on second zone"
kubectl config use-context k3d-KongMeshZone2
kubectl apply -f demo-systems/bankong/transactions-zone2.yaml -n bankong

kubectl config use-context k3d-KongMeshZone1
