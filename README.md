# Local multi-zone mesh demo system

This system spins up two K8s clusters (k3d) and creates a multi-zone mesh between them using Kong Mesh / Konnect

# Prerequisites

* Docker needs to have >= 6GB of memory allocated to it
* k3d needs to be installed (tested with >=5.6)
* httpie
* jq
* Helm
* kubectl
* kumactl (the one for Kong Mesh, not the one for Kuma!) - latest release
* An own Konnect organization with availability for creating a mesh and a gateway control plane (e. g. think about the default number of CP limit)
* admin token for the organization

# Start

```
./start.sh -c nameOfMeshCP -f nameOfZone1 -s nameOfZone2 -t kpat_YOUR_ADMIN_TOKEN -r us -o true
```

`-r` is the region (can be eu, us or au)
`-o` is for observability (true or false)

All logs from startup can be found in `startup.log`

After everything is running you will have two K8s clusters running in Docker, one in each zone. You can switch between them using

* `kubectl config use-context k3d-KongMeshZone1`
* `kubectl config use-context k3d-KongMeshZone2`

Next to the multi-zone mesh on Zone1 a Kong Gateway is also created (as KIC in Konnect with the Gateway control plane name `nameOfMeshCP-mesh-kic` in Konnect).

# Demo systems

* BanKonG: Find at http://bankong.konnect.zone:7745/ a BanKonG demo application running, the transaction page already load-balances between the two zones.
* Counter App: Find at http://counter.konnect.zone:7745/ the counter/redis demo-app running, the counter is load-balancing between the two zones.

# Demo scenes

There is a and growing collection of demo scenes available in the demo-scenes folder. Every scene has a README.md to explain the use case as well as the steps in the demo

# Observability

If you have chosen to also install observability (with the `-o true` option) you will also have a Grafana, Prometheus, Jaeger and Loki running. You can access them at

* Grafana:  http://grafana.konnect.zone:7745 (admin/admin)
* Jaeger:   http://jaeger.konnect.zone:7745

# Stopping

```
./stop_current_instance.sh
```

# Current state

Treat this system as first release candidate - everything is working reliable on Sven's machine, but not tested extensively on other machines yet.

# Ideas for future

* Add more pre-defined mesh polices
* Add ability to add more customization to the transaction page (right now flag and similar are hardcoded in the YAML)
* Add other options for demo systems (shop, bookstore)
* Add more pre-defined gateway plugins
* Documentation at the developer portal located at https://developer.bankong.cloud/
