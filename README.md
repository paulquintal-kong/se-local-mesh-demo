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

# Observability

If you have chosen to also install observability (with the `-o true` option) you will also have a Grafana, Prometheus, Jaeger and Loki running. You can access them at

* Grafana:  http://grafana.konnect.zone:7745 (admin/admin)
* Jaeger:   http://jaeger.konnect.zone:7745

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
