#!/bin/bash
PROGNAME=$0

(return 0 2>/dev/null) && sourced=1 || sourced=0
if [[ "$sourced" = "1" ]]; then
  echo -e "[ERROR] Please re-run this script without using either 'source' or by prefixing your command with '.'. "
  echo -e ""
  return 1
fi

usage() {
  cat << EOF >&2

USAGE: 
  $PROGNAME -t token -r region [-c mesh_cp_name] [-f name of zone 1] [-s name of zone 2]" 
  Defaults:
    -c demo_mesh_cp 
    -f zone1
    -s zone2

Example: $PROGNAME -t kpat_xxxxx -r us -c customerNameMesh -f gcp-us-east-1 -s eks-europe-central-1

EOF
  exit 1
}


while getopts t:r:c:f:s: parameter; do
  case $parameter in
    t) token=${OPTARG};;
    r) region=${OPTARG};;
    c) cp_name=${OPTARG};;
    f) first=${OPTARG};;
    s) second=${OPTARG};;
    *) usage;;
  esac
done

shift "$((OPTIND - 1))"

if [ -z "$cp_name" ]; then
  cp_name="demo_mesh_cp" 
fi
if [ -z "$first" ]; then
  first=zone1
fi
if [ -z "$second" ]; then
  second=zone2
fi

if [ -z "$token" ]; then
  echo "Token is missing"
  usage
  exit 1
fi
if [ -z "$region" ]; then
  echo "Region is missing"
  exit 1
fi
echo -e "Starting clusters"
echo -e "Zone 1: $first"
echo -e "Zone 2: $second"

echo -e ""


# fixes issues with AMD images being used on ARM machines -  echo "Node selector settings: $node_selector_full_string"

node_selector='[]'

if [[ $(uname -m) == 'arm64' ]]; then
  echo "Using ARM64 images"
  node_selector='kubernetes.io/arch=arm64'
else
  echo "Using AMD64 images"
  node_selector='kubernetes.io/arch=amd64'
fi



node_selector_full_string="--cni-node-selector $node_selector --control-plane-node-selector $node_selector --egress-node-selector $node_selector --hooks-node-selector $node_selector --ingress-node-selector $node_selector" 

###   Global control plane
echo -e "Setting up global control plane in Konnect"

echo -e "Creating control plane $cp_name"
control_plane_id=$(http POST https://$region.api.konghq.com/v1/mesh/control-planes \
  Authorization:"Bearer $token" \
  Content-Type:application/json \
  accept:application/json \
  name="$cp_name" \
  description="Control plane for local demo system" | jq -r '.id')

if [ -z "$control_plane_id" ]; then
  echo "Control plane creation failed"
  exit 1
fi

  #echo -e "Id: $control_plane_id"



  #echo -e "Token: $control_plane_return_token"

kumactl config control-planes add --address "https://$region.api.konghq.com/v0/mesh/control-planes/$control_plane_id/api" \
  --name "$cp_name" \
  --headers "authorization=Bearer $token" \
  --overwrite



### Zone 1 instance ###
echo -e "Starting first zone cluster: $first"

control_plane_token_zone_1=$( http POST https://$region.api.konghq.com/v0/mesh/control-planes/"$control_plane_id"/api/provision-zone \
  Authorization:"Bearer $token" \
  Content-Type:application/json \
  accept:application/json \
  name=$first| jq -r '.token' | base64)

if [ -z "$control_plane_token_zone_1" ]; then
  echo "Control plane token creation failed"
  exit 1
fi

k3d cluster create KongMeshZone1 -i rancher/k3s:v1.27.4-k3s1 --k3s-arg '--disable=traefik@server:0' -p '7681:31681@agent:0' -p '7699:31200@agent:0' --agents 1

kubectl apply -f demo_workspaces.yaml 
echo "
  apiVersion: v1
  kind: Secret
  metadata:
    name: cp-token
    namespace: kong-mesh-system
  type: Opaque
  data:
    token: $control_plane_token_zone_1
" | kubectl apply -f -

helm upgrade -f ./helm-mesh-zone-values.yaml --install \
  --create-namespace \
  -n kong-mesh-system kong-mesh \
  --set kuma.controlPlane.konnect.cpId=$control_plane_id,kuma.controlPlane.zone=$first,kuma.controlPlane.kdsGlobalAddress=grpcs://$region.mesh.sync.konghq.com:443,kuma.ingress.podAnnotations."kuma\.io\/ingress-public-address"=host.k3d.internal,kuma.ingress.podAnnotations."kuma\.io\/ingress-public-port"=7699 \
  kong-mesh/kong-mesh

echo "id: $control_plane_id"

# exposing the ingress
kubectl apply -f zone-control-plane-nodeport-services.yaml

### ----------------------------------------------------------------------------


### Zone 2 instance ###
echo -e "Starting second remote cluster"
control_plane_token_zone_2=$( http POST https://$region.api.konghq.com/v0/mesh/control-planes/"$control_plane_id"/api/provision-zone \
  Authorization:"Bearer $token" \
  Content-Type:application/json \
  accept:application/json \
  name=$second| jq -r '.token' | base64)

if [ -z "$control_plane_token_zone_2" ]; then
  echo "Control plane token creation failed"
  exit 1
fi
k3d cluster create KongMeshZone2 -i rancher/k3s:v1.27.4-k3s1 --k3s-arg '--disable=traefik@server:0' -p '9681:31681@agent:0' -p '9699:31200@agent:0' --agents 1

kubectl apply -f demo_workspaces.yaml 

echo "
  apiVersion: v1
  kind: Secret
  metadata:
    name: cp-token
    namespace: kong-mesh-system
  type: Opaque
  data:
    token: $control_plane_token_zone_2
" | kubectl apply -f -

helm upgrade -f ./helm-mesh-zone-values.yaml --install \
  --create-namespace \
  -n kong-mesh-system kong-mesh \
  --set kuma.controlPlane.konnect.cpId=$control_plane_id,kuma.controlPlane.zone=$second,kuma.controlPlane.kdsGlobalAddress=grpcs://$region.mesh.sync.konghq.com:443,kuma.ingress.podAnnotations."kuma\.io\/ingress-public-address"=host.k3d.internal,kuma.ingress.podAnnotations."kuma\.io\/ingress-public-port"=9699 \
  kong-mesh/kong-mesh

# exposing the ingress
kubectl apply -f zone-control-plane-nodeport-services.yaml

echo "Wait...."
read

k3d cluster delete KongMeshZone1
k3d cluster delete KongMeshZone2
http DELETE https://$region.api.konghq.com/v0/mesh/control-planes/$control_plane_id \
  Authorization:"Bearer $token" \
  Content-Type:application/json \
  accept:application/json
unset first
unset second
unset cp_name

exit 0

kubectl config use-context k3d-KongMeshRemote1
alias switch-to-global="kubectl config use-context k3d-KongMeshGlobal"
alias switch-to-$first="kubectl config use-context k3d-KongMeshRemote1"
alias switch-to-$second="kubectl config use-context k3d-KongMeshRemote2"

echo -e ""
echo -e "*********************************************"
echo -e "Kuma / Kong Mesh settings"
echo -e ""
echo -e "kumactl has been configured with a new zone called k3d-zones and has been switched to use it"
echo -e "Kuma API is available at http://localhost:6681"
echo -e "Kuma GUI is available at http://localhost:6681/gui"
echo -e ""
echo -e "*********************************************"
echo -e "Kubernetes / kubectl"
echo -e "Switch to global control plane: kubectl config use-context k3d-KongMeshGlobal"
#echo -e "  => alias \"switch-to-global\""
echo -e "Switch to $first control plane: kubectl config use-context k3d-KongMeshRemote1 (default)"
#echo -e "  => alias \"switch-to-$first\""
echo -e "Switch to $second control plane: kubectl config use-context k3d-KongMeshRemote2"
#echo -e "  => alias \"switch-to-second\""
echo
echo -e ""
