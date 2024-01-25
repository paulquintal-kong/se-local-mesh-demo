#!/bin/bash
kubectl config use-context k3d-KongMeshZone1
kumactl install observability | kubectl apply -f -
kubectl annotate service grafana ingress.kubernetes.io/service-upstream="true" -n mesh-observability
kubectl apply -f kic-ingresses/mesh-observability-grafana.yaml
kubectl apply -f kic-ingresses/mesh-observability-jaeger.yaml
kumactl apply -f setup-components/observability/traffic-trace-jaeger.yaml
kumactl apply -f setup-components/observability/traffic-log-loki.yaml

echo -e "*** Observability user interfaces *********"
echo -e "Grafana:  http://grafana:7745 (admin/admin)"
echo -e "Jaeger:   http://jaeger:7745"
echo -e "Tracing (Jaeger) and Logging (Loki) are visualized in Grafana - use Explore and then the data source"