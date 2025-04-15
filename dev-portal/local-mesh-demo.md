---
title: Mesh
description: Setup of multi zone mesh system
---

::page-section

# Kong Mesh multi-zone system

  ::page-toc
  ---
  title: "Table of contents"
  depth: 2
  ---
  ::

## Setup overview

```mermaid
architecture-beta
group konnect(cloud)[Konnect]
group MeshManager(cloud)[Mesh Manager] in konnect
group GatewayManager(cloud)[Gateway Manager] in konnect

service globalCP(database)[Global Control Plane] in MeshManager
service gwCP(database)[Control Plane] in GatewayManager
globalCP:B --> T:zoneCP1
globalCP:B --> T:zoneCP2
gwCP:B -- T:ingress

group zone1(cloud)[Zone1]
service zoneCP1(database)[Zone Control Plane] in zone1
service ingress(server)[Ingress Gateway] in zone1
ingress:B -- T:srv_frontend
group frontend(internet)[Frontend Pod] in zone1
service srv_frontend(server)[Frontend] in frontend
service dp_frontend(disk)[Pata plane] in frontend
zoneCP1:L --> R:dp_frontend

group transactions1(internet)[Transactions pod] in zone1
service srv_transactions1(server)[Transactions] in transactions1
service dp_transactions1(disk)[Data plane] in transactions1
zoneCP1:L --> R:dp_transactions1

group orders(internet)[Orders pod] in zone1
service srv_orders(server)[Orders] in orders
service dp_orders(disk)[Pata plane] in orders
zoneCP1:L --> R:dp_orders

group zone2(cloud)[Zone2]
service zoneCP2(database)[Zone Control Plane] in zone2
group transactions2(internet)[Transactions pod] in zone2
service srv_transactions2(server)[Transactions] in transactions2
service dp_transactions2(disk)[Data plane] in transactions2
zoneCP2:R --> L:dp_transactions2
```

::

