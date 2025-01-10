# Scene rate limiting

In this scenario we are going to demonstrate a rate limit between the frontend and the transactions backend.

# Step 1: Show transactions page

* Show at http://bankong.konnect.zone:7745/transactions using the auto-refresh button that the transactions backend is available and responding.

# Step 2: Apply rate limiting policy

* Enable the rate limit using `kumactl apply -f 1-enable-rate-limiting-transactions.yaml`
 * Show at http://bankong.konnect.zone:7745/transactions that after some calls (more than 10) the rate limit is reached and the transactions are not working anymore.

# Step 3: Clean-up

Execute `./99-clean-up.sh` to remove the rate limit
