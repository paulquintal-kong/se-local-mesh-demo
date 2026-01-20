#!/bin/bash

#---------- Get command line parameters
while getopts t:r:m:g: parameter; do
  case $parameter in
    t) token=${OPTARG};;
    r) region=${OPTARG};;
    m) mesh_cp_id=${OPTARG};;
    g) kic_cp_id=${OPTARG};;
    *) usage;;
  esac
done

shift "$((OPTIND - 1))"

if [ -z "$mesh_cp_id" ]; then
  echo "Mesh CP id is missing"
  usage
  exit 1
fi

if [ -z "$kic_cp_id" ]; then
  echo "KIC CP id is missing"
  usage
  exit 1
fi

if [ -z "$token" ]; then
  echo "Token is missing"
  usage
  exit 1
fi
if [ -z "$region" ]; then
  echo "Region is missing"
  usage
  exit 1
fi

echo -e "*** Shutting down k3d ***"
k3d cluster delete KongMeshZone1
k3d cluster delete KongMeshZone2

echo -e "*** Deleting mesh control plane $mesh_cp_id ***"
http --quiet DELETE https://$region.api.konghq.com/v0/mesh/control-planes/$mesh_cp_id \
  Authorization:"Bearer $token" \
  Content-Type:application/json \
  accept:application/json

if [ "$kic_cp_id" != "null" ] && [ ! -z "$kic_cp_id" ]; then
  echo -e "*** Deleting KIC control plane $kic_cp_id ***"
  http --quiet DELETE https://$region.api.konghq.com/v2/control-planes/$kic_cp_id \
    Authorization:"Bearer $token" \
    Content-Type:application/json \
    accept:application/json
else
  echo "No KIC control plane to delete"
fi

rm -f stop_current_instance.sh
