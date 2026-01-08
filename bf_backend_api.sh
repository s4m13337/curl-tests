#!/usr/bin/env bash

# This script is designed to do end to end tests for BikeFixUp API.
# This script depends on a private key which is used for signing the requests to the server.

API_URL="https://ff5f7c.bikefixup.com/api/v2/hashed-route"

# Configuration related to request headers.
# The header must include a message along with a signature. This is used by the server to
# verify that the request originates from an authentic client.
MESSAGE="bf-hello"
X_SIGNED_REQUEST="X-Signed-Request: $MESSAGE"
X_SIGNATURE="X-Signature: $(echo -n "$MESSAGE" | openssl dgst -sha256 -sign private.pem | base64 -w 0)"
X_CONTENT_TYPE="Content-Type: application/x-www-form-urlencoded"

# The server exposes a single catch-all endpoint called hashed-route.
# A route name must be included in request body.
# The route name must also be hashed using a secret key.
ROUTE_SECRET_KEY="secret"
hash_route() {
    echo -n $1 | openssl dgst -sha256 -hmac $ROUTE_SECRET_KEY | sed 's/^.*= //'
}

echo
echo "----- Register -----"
ROUTE="register"
HASH=$(hash_route $ROUTE)
curl -s -X POST "$API_URL" \
     -H "$X_SIGNED_REQUEST" \
     -H "$X_SIGNATURE" \
     -H "$X_CONTENT_TYPE" \
     -d "route=$ROUTE" \
     -d "hash=$HASH" \
     -d "name=random_new_user" \
     -d "email=random_email@gmail.com" \
     -d "phone=9818979825" \
     -d "state_id=6" \
     -d "city_id=6" | jq

echo
echo "----- Verify -----"
ROUTE="verify"
HASH=$(hash_route $ROUTE)
curl -s -X POST "$API_URL" \
     -H "$X_SIGNED_REQUEST" \
     -H "$X_SIGNATURE" \
     -H "$X_CONTENT_TYPE" \
     -d "route=$ROUTE" \
     -d "hash=$HASH" \
     -d "phone=9818979825" \
     -d "otp=123456" | jq
