#!/bin/bash
echo "Deleting the MeshTrafficPermissions from KIC to BanKonG and within BanKonG"
kumactl delete meshtrafficpermission kic-to-bankong-frontend > /dev/null 2>&1
kumactl delete meshtrafficpermission bankong-frontend-to-transactions > /dev/null 2>&1
kumactl delete meshtrafficpermission bankong-frontend-to-orders > /dev/null 2>&1
echo "Recreating the default allow-all policies for BanKong"
kumactl apply -f ../../../defaults/policies/traffic-permissions/allow-kic-to-bankong.yaml > /dev/null 2>&1
kumactl apply -f ../../../defaults/policies/traffic-permissions/allow-everything-within-bankong.yaml > /dev/null 2>&1
