# Scene traffic permissions

In this scenario we are going to demonstrate how we have a zero trust mesh in place and how to step b step enable for the BanKonG demo application.

```mermaid
  flowchart TD
    C[Customer] --> K[Kong Ingress Controller]
    subgraph Mesh
    K -->|Ingress bankong.konnect.zone:7745| F(Frontend)
    F -->|/transactions| T(Transactions Backend)
    F -->|/orders| O(Orders Backend)
    end
```

# Step 1: Remove all traffic permissions for BanKong

The setup script has already created a traffic permissions for the BanKonG demo application. We are going to remove them now to start from scratch.

First show the BanKonG application at http://bankong.konnect.zone:7745/ and show that it is working.

Now execute the shell script `0-disallow-all.sh` to remove all traffic permissions for the BanKonG demo application. When this is completed try to access the BanKonG application again. It should not work anymore (not even the frontend).

Explain that even the connection from the ingress (KIC) to the frontend is not working anymore as it also falls under the traffic permissions.

# Step 2: Allow traffic from the KIC to the frontend

Now we are going to allow traffic from the KIC to the frontend. This is the first step to enable the BanKonG demo application again.

Execute the command `kumactl apply -f 1-allow-kic-to-bankong-frontend.yaml` to allow traffic from the KIC to the frontend. When this is completed try to access the BanKonG application again. It should work again.

Now navigate to the transaction page and show that it is not working yet. Explain that the transaction page is not working because the frontend is not allowed to connect to the transactions backend.

# Step 3: Allow traffic from the frontend to the transactions backend

Execute the command `kumactl apply -f 2-allow-bankong-frontend-to-transactions.yaml` to allow traffic from the frontend to the transactions backend. When this is completed try to access the BanKonG application's transaction page again. It should work again.

Now navigate to the orders page and show that it is not working yet. Explain that permissions can be set on a very granular level and that the frontend is not allowed to connect to the orders backend.

# Step 4 (optional): Allow traffic from the frontend to the orders backend

Execute the command `kumactl apply -f 3-allow-bankong-frontend-to-orders.yaml` to allow traffic from the frontend to the orders backend. When this is completed try to access the BanKonG application's orders page again. It should work again.

# Step 5: Reset to open defaults

Execute the script `./99-cleam-up.sh` to reset the traffic permissions to the initial state. This is done to avoid any issues with the other scenes which might expect the default settings.
