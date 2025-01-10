# Scene rate limiting

In this scenario we are going to demonstrate a rate limit between the frontend and Redis.

# Step 1: Show counter app

* Show at http://counter.konnect.zone:7745/ using the auto-increment button that Redis is available and responding.

# Step 2: Apply rate limiting policy

* Enable the rate limit using `1-enable-rate-limiting-redis.yaml`
* Show at http://counter.konnect.zone:7745/ that after some calls (more than 20) the rate limit is reached and counter is not working anymore.

# Step 3: Clean-up

Execute `./99-clean-up.sh` to remove the rate limit
