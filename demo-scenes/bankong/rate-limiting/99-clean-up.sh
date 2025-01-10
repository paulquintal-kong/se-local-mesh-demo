#!/bin/bash
echo "Removing the MeshRateLimit"
kumactl delete meshratelimit rate-limit-transactions > /dev/null 2>&1
