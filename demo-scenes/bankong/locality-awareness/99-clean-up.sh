#!/bin/bash
echo "Removing the MeshLoadBalancingStrategy"
kumactl delete meshloadbalancingstrategy locality-aware-transctions > /dev/null 2>&1
