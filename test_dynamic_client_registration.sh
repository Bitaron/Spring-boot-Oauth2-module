#!/bin/bash

# Configuration
BASE_URL="http://localhost:8080"
ADMIN_USERNAME="client_manager"
ADMIN_PASSWORD="Password123!"

# Function to get access token
get_access_token() {
    local username="$1"
    local password="$2"

    token_response=$(curl -s -X POST "$BASE_URL/oauth2/token" \
        -H "Content-Type: application/x-www-form-urlencoded" \
        -d "grant_type=password&username=$username&password=$password&scope=openid profile" \
        -u "internal-client:secret")

    echo "$token_response" | jq -r '.access_token'
}

# Function to register a dynamic client
register_dynamic_client() {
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

    # Perform dynamic client registration
    registration_response=$(curl -s -X POST "$BASE_URL/register" \
        -H "Content-Type: application/json" \
        -H "Authorization: Bearer $access_token" \
        -d "$payload")

    # Check registration response
    if echo "$registration_response" | grep -q "client_id"; then
        echo "✅ Dynamic Client Registration Successful for $client_name"
        echo "$registration_response" | jq .
    else
        echo "❌ Dynamic Client Registration Failed for $client_name"
        echo "Response: $registration_response"
    fi
}

# Main test function
main() {
    # Get access token for client manager
    access_token=$(get_access_token "$ADMIN_USERNAME" "$ADMIN_PASSWORD")

    if [ -z "$access_token" ]; then
        echo "❌ Failed to obtain access token"
        exit 1
    fi

    # Test dynamic client registration
    register_dynamic_client "$access_token" "Test Dynamic Client 1"
    register_dynamic_client "$access_token" "Test Dynamic Client 2"
}

# Run tests
main
