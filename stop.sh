#!/bin/bash
#---------- Get command line parameters

while getopts t:r:c: parameter; do
  case $parameter in
    t) token=${OPTARG};;
    r) region=${OPTARG};;
    c) cp_name=${OPTARG};;
    *) usage;;
  esac
done

shift "$((OPTIND - 1))"

if [ -z "$cp_name" ]; then
  cp_name="demo_mesh_cp" 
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
k3d cluster delete KongMeshZone1
k3d cluster delete KongMeshZone2
http DELETE https://$region.api.konghq.com/v0/mesh/control-planes/$control_plane_id \
  Authorization:"Bearer $token" \
  Content-Type:application/json \
  accept:application/json

