#!/bin/bash
export zone1=$1
export zone2=$2
if [ -z "$zone1" ]; then
  zone1=zone1
fi
if [ -z "$zone2" ]; then
  zone2=zone2
fi

echo "Installing BanKonG on first zone: $zone1"
kubectl config use-context k3d-KongMeshZone1
kubectl apply -f demo-systems/bankong/frontend.yaml -f demo-systems/bankong/orders.yaml -n bankong
envsubst < demo-systems/bankong/transactions-zone1.yaml | kubectl apply -n bankong -f -

echo "Installing BanKonG on second zone: $zone2"
kubectl config use-context k3d-KongMeshZone2
envsubst < demo-systems/bankong/transactions-zone2.yaml | kubectl apply -n bankong -f -

kubectl config use-context k3d-KongMeshZone1
