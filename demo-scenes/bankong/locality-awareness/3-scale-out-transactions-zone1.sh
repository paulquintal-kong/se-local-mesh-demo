#!/bin/bash
kubectl config use-context k3d-KongMeshZone1
kubectl scale --replicas=1 deployment/zone-1-transactions -n bankong
sleep 5
kubectl get pods -n bankong
