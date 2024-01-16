#!/bin/bash
k3d cluster delete KongMeshGlobal
k3d cluster delete KongMeshRemote1
k3d cluster delete KongMeshRemote2
rm -f client-tls.crt
rm -f client-tls.key
rm -f server-tls.key
rm -f server-tls.crt
