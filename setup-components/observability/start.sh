#!/bin/bash
kubectl config use-context k3d-KongMeshZone1 >> startup.log
kumactl install observability | kubectl apply -f - >> startup.log
kubectl annotate service grafana ingress.kubernetes.io/service-upstream="true" -n mesh-observability >> startup.log
kubectl apply -f kic-ingresses/mesh-observability-grafana.yaml >> startup.log
kubectl apply -f kic-ingresses/mesh-observability-jaeger.yaml >> startup.log
kumactl apply -f setup-components/observability/traffic-trace-jaeger.yaml >> startup.log
kumactl apply -f setup-components/observability/traffic-log-loki.yaml >> startup.log

echo -e "Grafana:  http://grafana.konnect.zone:7745 (admin/admin)"
echo -e "Jaeger:   http://jaeger.konnect.zone:7745"
echo -e "Tracing (Jaeger) and Logging (Loki) are visualized in Grafana - use Explore and then the data source"
