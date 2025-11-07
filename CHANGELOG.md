# CHANGELOG

## 2025-11-07

Added hint on README on possible DNS issues

## 2025-01-10

Major overhaul, everything adopted to current 2.9 releases, added more demo scenes, added demo-scenes also for counter-app

* Update everything to 2.9
* Moved all demo policies to Mesh*-Policies and the new matching logic
* Re-worked the OPA demo
* Duplicated and documentated all demo scenes also for the counter-app 

## 2024-02-26

* Finalized and added README.md for the multi-zone-fail-over scene using BanKonG
* Finalized and added README.md for the observability scene using BanKonG
* Finalized and added README.md for the multi-zone locality awareness scene using BanKonG
* Finalized and added README.md for the OPA scene using BanKonG
* start.sh now auto-generates a stop script called stop_current_instance.sh

## 2024-02-24

* Finalized and added README.md for the permissions scene using BanKonG

## 2024-02-23

* Added counter demo-app as second demo option
* Startup script: embedded Helm installs now all wait so when script finishes everything is ready
* Auto-fixing zone names (only lowercase allowed) - thanks to Steffen
* Many small fixes and improvements

## 2024-02-20

* BanKonG installation now Helm based for more flexibility

## 2024-02-09

* Removed need for hosts-file entries by levaraging the new domain `konnect.zone`
* Added start script option to auto-install observability
* Startup text outputs are now sent to startup-log file

## 2024-01-25

* Added observability
  * Grafana
  * Prometheus
  * Jaeger
  * Loki
* Added demo policies for traffic permissions
* Added scaling scripts for load balancing / failover demo

## 2024-01-24

* Added traffic permissions YAML files for BanKonG demo
* Added changelog
* Removed some unused files and folders

## 2024-01-20

* Initital release
* Mutli-zone mesh with two zones
* BanKonG demo application
