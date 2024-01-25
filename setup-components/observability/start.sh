#!/bin/bash
kubectl config use-context k3d-KongMeshZone1
kumactl install observability | kubectl apply -f -
kubectl annotate service grafana ingress.kubernetes.io/service-upstream="true" -n mesh-observability
kubectl apply -f kic-ingresses/mesh-observability-grafana.yaml
kubectl apply -f kic-ingresses/mesh-observability-jaeger.yaml
kumactl apply -f setup-components/observability/traffic-trace-jaeger.yaml

echo -e "*** Observability user interfaces *********"
echo -e "Grafana:  http://grafana:7745 (admin/admin)"
echo -e "Jaeger:   http://jaeger:7745"