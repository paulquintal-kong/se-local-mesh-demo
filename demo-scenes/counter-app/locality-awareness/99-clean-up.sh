#!/bin/bash
echo "Removing the MeshLoadBalancingStrategy"
kumactl delete meshloadbalancingstrategy locality-aware-redis > /dev/null 2>&1
