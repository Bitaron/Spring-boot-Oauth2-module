#!/bin/bash

# Configuration
BASE_URL="http://localhost:8080"
CLIENT_ID="internal-client"
CLIENT_SECRET="secret"

# Function to get access token for internal client
get_client_credentials_token() {
    token_response=$(curl -s -X POST "$BASE_URL/oauth2/token" \
        -H "Content-Type: application/x-www-form-urlencoded" \
        -u "$CLIENT_ID:$CLIENT_SECRET" \
        -d "grant_type=client_credentials&scope=client.create")

    echo "$token_response" | jq -r '.access_token'
}

# Function to register a new client
register_new_client() {
    local access_token="$1"
    local client_name="$2"

    # Dynamic Client Registration Payload
    payload=$(cat <<EOF
{
    "client_name": "$client_name",
    "redirect_uris": [
        "http://localhost:9000/callback",
        "http://localhost:9000/login/oauth2/code/custom-client"
    ],
    "grant_types": [
        "authorization_code",
        "refresh_token"
    ],
    "response_types": ["code"],
    "scope": "openid profile email",
    "token_endpoint_auth_method": "client_secret_basic"
}
EOF
)

    # Perform client registration
    registration_response=$(curl -s -X POST "$BASE_URL/register" \
        -H "Content-Type: application/json" \
        -H "Authorization: Bearer $access_token" \
        -d "$payload")

    # Check registration response
    if echo "$registration_response" | grep -q "client_id"; then
        echo "✅ Client Registration Successful for $client_name"
        echo "$registration_response" | jq .
    else
        echo "❌ Client Registration Failed for $client_name"
        echo "Response: $registration_response"
    fi
}

# Main test function
main() {
    # Get client credentials token
    access_token=$(get_client_credentials_token)

    if [ -z "$access_token" ]; then
        echo "❌ Failed to obtain access token"
        exit 1
    fi

    # Test client registration
    register_new_client "$access_token" "Test Dynamic Client 1"
    register_new_client "$access_token" "Test Dynamic Client 2"
}

# Run tests
main
