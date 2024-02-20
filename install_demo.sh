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
helm install zone-1 demo-systems/bankong/bankong-helm-chart -f demo-systems/bankong/values-zone1.yaml -n bankong --set transactions.configuration.region="$zone1"

echo "Installing BanKonG on second zone: $zone2"
kubectl config use-context k3d-KongMeshZone2
helm install zone-2 demo-systems/bankong/bankong-helm-chart -f demo-systems/bankong/values-zone2.yaml -n bankong --set frontend.enabled=false --set orders.enabled=false --set transactions.configuration.region="$zone2"

kubectl config use-context k3d-KongMeshZone1
