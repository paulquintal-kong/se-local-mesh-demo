#!/bin/bash
echo "Deleting the MeshTrafficPermissions from KIC to counter-app and within counter-app namespace"
kumactl delete meshtrafficpermission kic-to-counter-app > /dev/null 2>&1
kumactl delete meshtrafficpermission everything-within-counter-app > /dev/null 2>&1
echo "Recreating the default allow-all policies for counter-app"
kumactl apply -f ../../../defaults/policies/traffic-permissions/allow-kic-to-counter-app.yaml > /dev/null 2>&1
kumactl apply -f ../../../defaults/policies/traffic-permissions/allow-everything-within-counter-app.yaml > /dev/null 2>&1
