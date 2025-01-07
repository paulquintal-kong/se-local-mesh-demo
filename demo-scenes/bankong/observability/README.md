# Scene observability

In this scene we will show observibility with analytics, logging and tracing

# Step 1: Generating some traffic

Navigate to http://bankong.konnect.zone:7745/transactions and http://bankong.konnect.zone:7745s/orders and generate some traffic.
Ideally this demo scene is shown after some of the other scenes so traffic has been generated already anyway.

# Step 2: Analytics

Open Grafana at http://grafana.konnect.zone:7745/ (login is admin/admin) and in the dashboards section show multiple dashboards (typically "Kuma Mesh" and "Kuma Service to service" are the best to show the major analytics which are general overview and detailled service-2-service analytics)

# Step 3: Logging

1. Open Grafana at http://grafana.konnect.zone:7745/ (login is admin/admin) and choose "Explore" from the main menu.
2. At the dropdown at the top change from "Prometheus" to "Loki".
3. Click at "Log browser"
4. Select "container" from the provided list
5. Select "kuma-sidecar" from the list of containers
6. Click "Show logs"
7. Show some logs (especially look at some BanKonG frontent to transactions or orders calls).

# Step 4: Show tracing

## Option 1: Grafana

1. Open Grafana at http://grafana.konnect.zone:7745/ (login is admin/admin) and choose "Explore" from the main menu.
2. At the dropdown at the top change from "Prometheus" to "Jaeger".
3. Change "Query type" to "Search"
4. Select the "kuma-sidecar"
5. Hit "Run query" (upper right)

## Option 2: Jaeger UI

1. Open Jaeger UI at http://jaeger.konnect.zone:7745/
2. Show some traces
