# Scene OPA / layer 7 security

In this scenario we are going to demonstrate layer 7 based security by leveraging OPA (OpenPolicyAgent) for JWT based authorization on the connection from the BanKonG frontend to the backends

# Step 1: Secure the frontend using OpenID Connect

Note: this is an API Gateway / KIC step but it also highlights the importance of north-south security

* Switch to the zone 1 cluster `kubectl config use-context k3d-KongMeshZone1`
* Enable the ingress for the BanKonG frontend using OpenID Connect using `kubectl apply -f 1-kic-frontend-ingress-oidc.yaml`
* Navigate to the profile page of the BanKong frontend at http://bankong.konnect.zone:7745/profile using the credentials `customer@bankong.cloud`/`KongRul3z!`
* Show the token on that page and decode it using tools like Boop or jwt.io
* Highlight that in the groups section the user has transactions but not orders enabled

```json
{
 (...)
  "payload": {
    (...)
    "email_verified": true,
    "name": "Carl Customer",
    "groups": [
      "Frontend Users",
      "transactions"
    ],
    "preferred_username": "customer@bankong.cloud",
    (...)
  },
  (...)
}
```

* Show that the orders page at http://bankong.konnect.zone:7745/orders is still working

# Step 2: Enable OPA policy

* Apply the OPA policy using `kumactl apply -f 2-opa-role-needed-for-orders.yaml`
* Show that access to the orders at http://bankong.konnect.zone:7745/orders is not available anymore to this user

# Step 3: Show another user still having access

* Open a new private browser windows or use a different browser and log in as `orders@bankong.cloud`/`KongRul3z!`
* Once again show the token at the profile page and decode it using Boop or jwt.io
* Show the groups membership

```json
{
 (...)
  "payload": {
    (...)
    "email_verified": true,
    "name": "Oliver Orders",
    "groups": [
      "Frontend Users",
      "orders",
      "transactions"
    ],
    "preferred_username": "orders@bankong.cloud",
    (...)
  },
  (...)
}
```

* Show for this user the page http://bankong.konnect.zone:7745/orders is working

# Step 4: clean up

Execute `./99-clean-up.sh` to revert the settings
