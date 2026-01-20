#!/bin/bash
PROGNAME=$0

#---------- Check if script is being sourced or executed

(return 0 2>/dev/null) && sourced=1 || sourced=0
if [[ "$sourced" = "1" ]]; then
  echo -e "[ERROR] Please re-run this script without using either 'source' or by prefixing your command with '.'. "
  echo -e ""
  return 1
fi

#---------- Usage (shown when parameters are missing)

usage() {
  cat << EOF >&2

USAGE:
  $PROGNAME -t token -r region [-c mesh_cp_name] [-f name of zone 1] [-s name of zone 2] [-o install observability true/false]"
  Defaults:
    -c demo_mesh_cp
    -f zone1
    -s zone2
    -o false

Example: $PROGNAME -t kpat_xxxxx -r us -c customerNameMesh -f gcp-us-east-1 -s eks-europe-central-1 -o true

EOF
  exit 1
}

#---------- Get command line parameters

while getopts t:r:c:f:s:o: parameter; do
  case $parameter in
    t) token=${OPTARG};;
    r) region=${OPTARG};;
    c) cp_name=${OPTARG};;
    f) first=$(tr [A-Z] [a-z] <<< $OPTARG);;
    s) second=$(tr [A-Z] [a-z] <<< $OPTARG);;
    o) observability=${OPTARG};;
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

echo "" > startup.log

#---------- Validate required dependencies
echo -e "Validating dependencies..."
missing_deps=()
for cmd in kubectl k3d helm http jq kumactl; do
  if ! command -v $cmd &> /dev/null; then
    missing_deps+=($cmd)
  fi
done

if [ ${#missing_deps[@]} -gt 0 ]; then
  echo "Error: Missing required dependencies: ${missing_deps[*]}"
  echo "Please install: ${missing_deps[*]}"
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

#---------- Check for Colima and start if needed
if command -v colima &> /dev/null; then
  echo -e "Checking Colima status..."
  if ! colima status &> /dev/null; then
    echo -e "Starting Colima with 10 CPUs and 20GB memory..."
    colima start --cpu 10 --memory 20
  else
    echo -e "Colima is already running"
  fi
fi

echo -e "Creating control plane $cp_name with zones $first and $second"
echo -e "Logs are stored in startup.log"

# Add helm repos if not already present
helm repo list | grep -q kong-mesh || helm repo add kong-mesh https://kong.github.io/kong-mesh-charts
helm repo list | grep -q "kong" || helm repo add kong https://charts.konghq.com

echo -e ""
#----------  fixes issues with AMD images being used on ARM machines -  echo "Node selector settings: $node_selector_full_string"

node_selector='[]'

if [[ $(uname -m) == 'arm64' ]]; then
  echo "Using ARM64 images" >> startup.log
  node_selector='arm64'
else
  echo "Using AMD64 images" >> startup.log
  node_selector='amd64'
fi
node_selector_full_string="--cni-node-selector kubernetes.io/arch=$node_selector --control-plane-node-selector kubernetes.io/arch=$node_selector --egress-node-selector kubernetes.io/arch=$node_selector --hooks-node-selector kubernetes.io/arch=$node_selector --ingress-node-selector kubernetes.io/arch=$node_selector"

#----------    Global control plane in Konnect
echo -e "Setting up global control plane in Konnect"

echo -e "Creating control plane $cp_name"
# 1. First, add error checking for the HTTP request:
response=$(http POST https://$region.api.konghq.com/v0/mesh/control-planes \
  Authorization:"Bearer $token" \
  Content-Type:application/json \
  accept:application/json \
  name="$cp_name" \
  description="Control plane for local demo system")

# Check for 401 status
if echo "$response" | grep -q '"status":401'; then
    echo "Error: Unauthenticated - Please check your authentication token"
    exit 1
fi

# Extract the control plane ID
control_plane_id=$(echo "$response" | jq -r '.id')

if [ -z "$control_plane_id" ]; then
  echo "Control plane creation failed"
  exit 1
fi
kumactl config control-planes add --address "https://$region.api.konghq.com/v0/mesh/control-planes/$control_plane_id/api" \
  --name "$cp_name" \
  --headers "authorization=Bearer $token" \
  --overwrite
kumactl apply -f defaults/policies/mesh.yaml

#----------  Zone 1 instance creation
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

k3d cluster create KongMeshZone1 -i rancher/k3s:v1.27.4-k3s1 \
  --k3s-arg '--disable=traefik@server:0' \
  --k3s-arg '--kubelet-arg=max-open-files=65536@server:*' \
  --k3s-arg '--kubelet-arg=max-open-files=65536@agent:*' \
  -p '7681:31681@agent:0' -p '7699:31200@agent:0' -p '7745:31800@agent:0' \
  --agents 1 >> startup.log
kubectl apply -f demo_workspaces.yaml >> startup.log
echo "
  apiVersion: v1
  kind: Secret
  metadata:
    name: cp-token
    namespace: kong-mesh-system
  type: Opaque
  data:
    token: $control_plane_token_zone_1
" | kubectl apply -f - >> startup.log

helm upgrade -f ./helm-mesh-zone-values.yaml --install \
  --create-namespace \
  -n kong-mesh-system kong-mesh \
  --set kuma.controlPlane.konnect.cpId=$control_plane_id,kuma.controlPlane.zone=$first,kuma.controlPlane.kdsGlobalAddress=grpcs://$region.mesh.sync.konghq.com:443,kuma.ingress.podAnnotations."kuma\.io\/ingress-public-address"=host.k3d.internal,kuma.ingress.podAnnotations."kuma\.io\/ingress-public-port"=7699 \
  --set kuma.cni.nodeSelector."kubernetes\.io/arch"=$node_selector \
  --set kuma.controlPlane.nodeSelector."kubernetes\.io/arch"=$node_selector \
  --set kuma.egress.nodeSelector."kubernetes\.io/arch"=$node_selector \
  --set kuma.hooks.nodeSelector."kubernetes\.io/arch"=$node_selector \
  --set kuma.ingress.nodeSelector."kubernetes\.io/arch"=$node_selector \
  --timeout 10m \
  kong-mesh/kong-mesh --wait >> startup.log

# exposing the ingress (needed for cross zone routing using host.k3d.internal)
# delete the LoadBalancer service to avoid conflict with NodePort service
kubectl delete service kong-mesh-ingress -n kong-mesh-system >> startup.log 2>&1
kubectl apply -f zone-control-plane-nodeport-services.yaml >> startup.log

#----------  Zone 2 instance
echo -e "Starting second zone cluster: $second"
control_plane_token_zone_2=$( http POST https://$region.api.konghq.com/v0/mesh/control-planes/"$control_plane_id"/api/provision-zone \
  Authorization:"Bearer $token" \
  Content-Type:application/json \
  accept:application/json \
  name=$second| jq -r '.token' | base64)

if [ -z "$control_plane_token_zone_2" ]; then
  echo "Control plane token creation failed"
  exit 1
fi
k3d cluster create KongMeshZone2 -i rancher/k3s:v1.27.4-k3s1 \
  --k3s-arg '--disable=traefik@server:0' \
  --k3s-arg '--kubelet-arg=max-open-files=65536@server:*' \
  --k3s-arg '--kubelet-arg=max-open-files=65536@agent:*' \
  -p '9681:31681@agent:0' -p '9699:31200@agent:0' \
  --agents 1 >> startup.log

kubectl apply -f demo_workspaces.yaml >> startup.log

echo "
  apiVersion: v1
  kind: Secret
  metadata:
    name: cp-token
    namespace: kong-mesh-system
  type: Opaque
  data:
    token: $control_plane_token_zone_2
" | kubectl apply -f - >> startup.log

helm upgrade -f ./helm-mesh-zone-values.yaml --install \
  --create-namespace \
  -n kong-mesh-system kong-mesh \
  --set kuma.controlPlane.konnect.cpId=$control_plane_id,kuma.controlPlane.zone=$second,kuma.controlPlane.kdsGlobalAddress=grpcs://$region.mesh.sync.konghq.com:443,kuma.ingress.podAnnotations."kuma\.io\/ingress-public-address"=host.k3d.internal,kuma.ingress.podAnnotations."kuma\.io\/ingress-public-port"=9699 \
  --set kuma.cni.nodeSelector."kubernetes\.io/arch"=$node_selector \
  --set kuma.controlPlane.nodeSelector."kubernetes\.io/arch"=$node_selector \
  --set kuma.egress.nodeSelector."kubernetes\.io/arch"=$node_selector \
  --set kuma.hooks.nodeSelector."kubernetes\.io/arch"=$node_selector \
  --set kuma.ingress.nodeSelector."kubernetes\.io/arch"=$node_selector \
  --timeout 10m \
  kong-mesh/kong-mesh --wait >> startup.log

# exposing the ingress
# delete the LoadBalancer service to avoid conflict with NodePort service
kubectl delete service kong-mesh-ingress -n kong-mesh-system >> startup.log 2>&1
kubectl apply -f zone-control-plane-nodeport-services.yaml >> startup.log
kubectl config use-context k3d-KongMeshZone1 >> startup.log

#----------  Deploying the demo system
echo -e "Deploying the demo system"
./install_demo.sh $first $second

#----------  Adding Kong Gateway as ingress
echo -e "Adding Kong Gateway as ingress (see Gateway Control plane ${cp_name}-mesh-kic in Konnect)"
kic_create_response=$(http POST https://$region.api.konghq.com/v2/control-planes name="${cp_name}-mesh-kic" description="Ingress controller for mesh demo $cp_name" cluster_type="CLUSTER_TYPE_K8S_INGRESS_CONTROLLER" Authorization:"Bearer $token")
kic_cp_id=$(echo $kic_create_response | jq -r '.id')
kic_control_plane_endpoint=$(echo $kic_create_response | jq -r '.config.control_plane_endpoint')
kic_telemetry_endpoint=$(echo $kic_create_response | jq -r '.config.telemetry_endpoint')
kic_cluster_telemetry_endpoint="${kic_telemetry_endpoint:8}:443"
kic_cluster_telemetry_server_name="${kic_telemetry_endpoint:8}"
certificates_folder="$HOME/.demo-env/certificates/konnect/local-mesh-demo/$kic_cp_id"
mkdir -p $certificates_folder

if [[ -f $certificates_folder/tls.crt && -f $certificates_folder/tls.key ]]; then
  echo -e "Certificates already existing for this runtime group - will use them" >> startup.log
else
  echo -e "Generating certificates" >> startup.log
  openssl req -new -x509 -nodes -newkey rsa:2048 -subj "/CN=konnect-local-mesh-demo/C=US" -keyout $certificates_folder/tls.key -out $certificates_folder/tls.crt -days 10000 >> startup.log 2>&1
fi

echo -e "Registering certificate with Konnect" >> startup.log
cluster_crt_no_newlines=$(awk 'NF {sub(/\r/, ""); printf "%s\\n",$0;}' $certificates_folder/tls.crt)
echo "{ \"cert\": \"$cluster_crt_no_newlines\" }" | http --quiet POST https://$region.api.konghq.com/v2/runtime-groups/$kic_cp_id/dp-client-certificates \
  "Authorization: Bearer $token" \
  'Content-Type: application/json'

echo -e "\n*** Creating secret for hybrid certificates" >> startup.log
kubectl create secret tls konnect-client-tls -n kong-ingress-controller \
 --cert=$certificates_folder/tls.crt \
 --key=$certificates_folder/tls.key >> startup.log
helm install kong-konnect-kic-controller kong/ingress \
 -f ./helm-kic-values.yaml \
 -n kong-ingress-controller \
 --set controller.ingressController.konnect.controlPlaneID=$kic_cp_id \
 --set controller.ingressController.konnect.apiHostname=$region.kic.api.konghq.com \
 --set gateway.env.cluster_telemetry_endpoint=$kic_cluster_telemetry_endpoint \
 --set gateway.env.cluster_telemetry_server_name=$kic_cluster_telemetry_server_name --wait >> startup.log
# exposing the ingress
kubectl apply -f kic-proxy-nodeport-service.yaml >> startup.log
kubectl apply -f kic-ingresses/bankong.yaml >> startup.log
kubectl apply -f kic-ingresses/counter-app.yaml >> startup.log

#----------  Applying default traffic permissions policies
for policy in $(find defaults/policies/traffic-permissions -name '*.yaml'); do
  kumactl apply -f $policy >> startup.log
done
#----------  Show the results

echo -e ""
echo -e "*********************************************"
echo -e "Kong Mesh settings"
echo -e ""
echo -e "kumactl has been configured with CP $cp_name"
echo -e ""
echo -e "*********************************************"
echo -e "Kubernetes / kubectl"
echo -e ""
echo -e "Switch to $first K8s zone:  kubectl config use-context k3d-KongMeshZone1 (default)"
echo -e "Switch to $second K8s zone: kubectl config use-context k3d-KongMeshZone2"
echo -e ""
echo -e "*********************************************"
echo -e ""
echo -e "Mesh control plane id: $control_plane_id"
echo -e "Gateway / KIC control plane id: $kic_cp_id"
echo -e "Command for full stop:"
echo -e ""
echo -e "./stop_current_instance.sh"
echo "#!/bin/bash" > stop_current_instance.sh
echo "./stop.sh -t $token -r $region -m $control_plane_id -g $kic_cp_id" >> stop_current_instance.sh
chmod a+x stop_current_instance.sh
echo -e ""
echo -e "*********************************************"
echo -e "Accessing the systems:"
echo -e "BanKonG:  http://bankong.konnect.zone:7745"
echo -e "Counter:  http://counter.konnect.zone:7745"
echo -e ""
echo -e "*********************************************"
echo -e ""

if [[ "$observability" == "true" ]]; then
  echo -e "Setting up observability components..."
  ./setup-components/observability/start.sh
fi
