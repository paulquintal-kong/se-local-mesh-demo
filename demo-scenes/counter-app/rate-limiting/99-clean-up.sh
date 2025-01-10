#!/bin/bash
echo "Removing the MeshRateLimit"
kumactl delete meshratelimit rate-limit-redis > /dev/null 2>&1
