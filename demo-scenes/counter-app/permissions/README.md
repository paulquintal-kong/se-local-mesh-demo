# Scene traffic permissions

In this scenario we are going to demonstrate how we have a zero trust mesh in place and how to step b step enable for the BanKonG demo application.

```mermaid
  flowchart TD
    C[Customer] --> K[Kong Ingress Controller]
    subgraph Mesh
    K -->|Ingress counter.konnect.zone:7745| F(Frontend)
    F -->|:6379| R(Redis)
    end
```

# Step 1: Remove all traffic permissions for counter app

The setup script has already created a traffic permissions for the counter-app demo application. We are going to remove them now to start from scratch.

First show the BanKonG application at http://counter.konnect.zone:7745/ and show that it is working.

Now execute the shell script `0-disallow-all.sh` to remove all traffic permissions for the counter-app demo application. When this is completed try to access the counter-app again. It should not work anymore (not even the frontend).

Explain that even the connection from the ingress (KIC) to the frontend is not working anymore as it also falls under the traffic permissions.

# Step 2: Allow traffic from the KIC to the frontend

Now we are going to allow traffic from the KIC to the frontend. This is the first step to enable the BanKonG demo application again.

Execute the command `kumactl apply -f 1-allow-kic-to-counter-app-frontend.yaml` to allow traffic from the KIC to the frontend. When this is completed try to access the counter-app again. It should work again.

Try to increment the counter and show that it is not working yet. Explain that it is not working because the frontend is not allowed to connect to the Redis backend.

# Step 3: Allow traffic from the frontend to Redis backend

Execute the command `kumactl apply -f 2-allow-everything-within-counter-app.yaml` to allow traffic from the frontend to the Redis backend. When this is completed try to access the counter-app and increment there again. It should work again.

# Step 4: Reset to open defaults

Execute the script `./99-clean-up.sh` to reset the traffic permissions to the initial state. This is done to avoid any issues with the other scenes which might expect the default settings.
