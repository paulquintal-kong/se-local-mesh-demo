#!/bin/bash
export zone1=$1
export zone2=$2
if [ -z "$zone1" ]; then
  zone1=zone1
fi
if [ -z "$zone2" ]; then
  zone2=zone2
fi

echo "Installing demos on first zone: $zone1"
kubectl config use-context k3d-KongMeshZone1 >> startup.log
echo " - Installing BanKonG"
helm install zone-1 demo-systems/bankong/bankong-helm-chart -f demo-systems/bankong/values-zone1.yaml -n bankong --set transactions.configuration.region="$zone1" --wait >> startup.log
echo " - Installing Counter App and Redis"
helm install counter-app demo-systems/counter-app/counter-app-helm-chart -n counter-app -f demo-systems/counter-app/counter-app-values.yaml --wait >> startup.log
kubectl apply -f demo-systems/counter-app/redis-simple.yaml >> startup.log
echo "Installing demos on second zone: $zone2"
kubectl config use-context k3d-KongMeshZone2 >> startup.log
echo " - Installing BanKonG (transactions only)"
helm install zone-2 demo-systems/bankong/bankong-helm-chart -f demo-systems/bankong/values-zone2.yaml -n bankong --set frontend.enabled=false --set orders.enabled=false --set transactions.configuration.region="$zone2" --wait >> startup.log
echo " - Installing Counter App (Redis only)"
kubectl apply -f demo-systems/counter-app/redis-simple.yaml >> startup.log

kubectl config use-context k3d-KongMeshZone1 >> startup.log