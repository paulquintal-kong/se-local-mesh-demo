#!/bin/bash
echo "Deleting the OPA policy "
kumactl delete meshopa enforce-group-on-counter-app > /dev/null 2>&1
echo "Removing OIDC plugin from ingress"
kubectl apply -f ../../../kic-ingresses/counter-app.yaml
