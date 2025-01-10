# Scene OPA / layer 7 security

In this scenario we are going to demonstrate layer 7 based security by leveraging OPA (OpenPolicyAgent) for JWT based authorization on the connection from the BanKonG frontend to the backends

# Step 1: Secure the frontend using OpenID Connect

Note: this is an API Gateway / KIC step but it also highlights the importance of north-south security

* Switch to the zone 1 cluster `kubectl config use-context k3d-KongMeshZone1`
* Enable the ingress for the counter-app using OpenID Connect using `kubectl apply -f 1-kic-frontend-ingress-oidc.yaml`
* Open http://counter.konnect.zone:7745/ using the credentials `customer@bankong.cloud`/`KongRul3z!`
* Open the browser inspector and reload the page. On the response headers there is a header `x-token` which contains the JWT token
* Decode the token using tools like Boop or jwt.io
* Highlight that in the groups section the user hashas multiple groups but not counter-users enabled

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

# Step 2: Enable OPA policy

* Apply the OPA policy using `kumactl apply -f 2-opa-role-needed-for-counter-app.yaml`
* Show that access to http://counter.konnect.zone:7745/ is not available anymore to this user

# Step 3: Show another user still having access

* Open a new private browser windows or use a different browser and log in as `counter@bankong.cloud`/`KongRul3z!`
* Show for this user the page http://counter.konnect.zone:7745/ is working
* Once again extract the token using the browser inspect function and decode it using Boop or jwt.io
* Show the groups membership

```json
{
 (...)
  "payload": {
    (...)
    "email_verified": true,
    "name": "Counter App User",
    "groups": [
      "counter-users"
    ],
    "preferred_username": "counter@bankong.cloud",
    (...)
  },
  (...)
}
```

# Step 4: clean up

Execute `./99-clean-up.sh` to revert the settings
