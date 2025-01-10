# Scene Multi zone fail over

In this scenario we are going to demonstrate a backend service being available in multiple zones. When one instance in a zone breaks down the other instance keeps working and the customer has a seamless no-downtine-experience.

# Step 1: Show healthy state

* Show at http://bankong.konnect.zone:7745/transactions using the auto-refresh button that the transactions backend is enabled in two different zone.
* SHow in the Mesh Manger in the services section that two instances are known to the mesh.
* You might also want to show the running pods in the two clusters with tools like k9s oder (Open)Lens

# Step 2: Bring down an instance

* Execute the script `1-scale-in-transactions-zone1.sh` which scale in the transactions backend in zone 1 to zero simulating an outage.
* If you are quick enough you can show in Mesh Manager in the services section that the transactions backend first becomes partially available (1/2) before it falls back to only one instance.
* Show at http://bankong.konnect.zone:7745/transactions that the page still works (auto-refresh still in place) but only zone 2 is answering the backend calls.

# Step 3: Bring back the second instace.

* Execute the script `2-scale-out-transactions-zone1.sh`
* Show in Mesh Manager in the services section that the transactions backend gets back to two instances (2/2).
* Show at http://bankong.konnect.zone:7745/transactions both instances are again answering the backend calls.
