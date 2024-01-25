# Local multi-zone mesh demo system

This system spins up two K8s clusters (k3d) and creates a multi-zone mesh between them using Kong Mesh / Konnect

# Prerequisites

* Docker needs to have >= 6GB of memory allocated to it
* k3d needs to be installed (tested with 5.6)
* httpie
* jq
* Helm
* kubectl
* kumactl (the one for Kong Mesh, not the one for Kuma!) - latest release
* An own Konnect organization with availability for creating a mesh and a gateway control plane (e. g. think about the default number of CP limit)
 * admin token for the organization
* Some /etc/hosts entries - see at the end of this README

# Start

```
./start.sh -c nameOfMeshCP -f nameOfZone1 -s nameOfZone2 -t kpat_YOUR_ADMIN_TOKEN -r eu/us/au
```

After everything is running you will have two K8s clusters running in Docker, one in each zone. You can switch between them using

* kubectl config use-context k3d-KongMeshZone1
* kubectl config use-context k3d-KongMeshZone2

Next to the multi-zone mesh on Zone1 a Kong Gateway is also created (as KIC in Konnect with the CP name nameOfMeshCP-mesh-kic).

# Demo system

Find at http://localhost:7745/ a BanKonG demo application running, the transaction page already load-balances between the two zones.

# Stopping

At the end of the start script (see above) it will print also the full stop command in the output - like for example

```
./stop.sh -t kpat_YOUR_TOKEN -r eu -m 177f213a-52e5-487e-a34f-5d8b65443xxx -g c88b0002-96c2-44b8-95e1-43df3af4dxxx
```

# Current state

Treat this system as beta - everything is working reliable on Sven's machine, but it is not tested on other machines yet. Also the script is not yet optimized for usability and error checking, but it is working.

# TODO

* Add more documentation
* Add more error checking
* Add more pre-defined mesh polices
* Add ability to add more data to the transaction page (right now flag and similar are hardcoded))
* Add other options for demo system (counter, shop, bookstore)
* Add more pre-defined gateway plugins

# /etc/hosts entries

In order to have the ability to access the demo systems and the observabiltiy systems you need to add the following entries to your /etc/hosts file:

```
# local mesh demo
127.0.0.1 bankong counter books blog shop grafana jaeger
```