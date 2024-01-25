#!/bin/bash
kubectl config use-context k3d-KongMeshZone1
kubectl scale --replicas=0 deployment/backend-transactions -n bankong
sleep 5
kubectl get pods -n bankong