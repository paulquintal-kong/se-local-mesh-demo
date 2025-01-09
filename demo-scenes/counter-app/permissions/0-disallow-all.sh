#!/bin/bash
echo "Deleting the MeshTrafficPermissions from KIC to counter-app frontned and within the counter-app namespace"
kumactl delete traffic-permission allow-all-default > /dev/null 2>&1
kumactl delete meshtrafficpermission everything-within-counter-app > /dev/null 2>&1
kumactl delete meshtrafficpermission kic-to-counter-app > /dev/null 2>&1
