#!/bin/bash
kubectl config use-context k3d-KongMeshZone1
kubectl scale --replicas=1 deployment/redis-master -n counter-app
sleep 5
kubectl get pods -n counter-app
