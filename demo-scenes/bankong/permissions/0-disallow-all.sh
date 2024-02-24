#!/bin/bash
echo "Deleting the MeshTrafficPermissions from KIC to BanKonG and within BanKonG"
kumactl delete traffic-permission allow-all-default > /dev/null 2>&1
kumactl delete meshtrafficpermission everything-within-bankong > /dev/null 2>&1
kumactl delete meshtrafficpermission kic-to-bankong > /dev/null 2>&1
