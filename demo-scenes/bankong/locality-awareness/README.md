# Scene Multi zone locality awareness

In this scenario we are going to demonstrate that the mesh is able to dynamically route traffic to the closest instances

# Step 1: Show round robin default

* Show at http://bankong.konnect.zone:7745/transactions using the auto-refresh button that the transactions backend is enabled in two different zone which are serving 50:50 (round-robbin).

# Step 2: Apply locality aware load balancer

* Enable the locality awareness using `kumactl apply -f 1-enable-locality-aware-load-balancing.yaml`
* Show at http://bankong.konnect.zone:7745/transactions that only the first zone is being used

# Step 3: Clean-up

Execute `./99-clean-up.sh` to remove the locality awareness
