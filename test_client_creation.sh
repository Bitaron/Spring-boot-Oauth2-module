#!/bin/bash

# Base URL for the authorization server
BASE_URL="http://localhost:8080"

# Prepare client registration payload
create_client_payload() {
    local client_name="$1"
    cat <<EOF
{
    "id": "$(uuidgen)",
    "clientId": "client-$(date +%s)",
    "clientIdIssuedAt": "$(date -u +"%Y-%m-%dT%H:%M:%SZ")",
    "clientSecret": "client-secret-$(uuidgen)",
    "clientName": "$client_name",
    "clientAuthenticationMethods": "client_secret_basic",
    "authorizationGrantTypes": "authorization_code,refresh_token",
    "redirectUris": "http://localhost:9000/callback,http://localhost:9000/login/oauth2/code/custom-client",
    "scopes": "openid,profile,email",
    "clientSettings": "{\"@class\":\"org.springframework.security.oauth2.server.authorization.settings.ClientSettings\",\"requireAuthorizationConsent\":true}",
    "tokenSettings": "{\"@class\":\"org.springframework.security.oauth2.server.authorization.settings.TokenSettings\",\"accessTokenTimeToLive\":\"PT1H\",\"refreshTokenTimeToLive\":\"P7D\"}"
}
EOF
}

# Test client creation
test_client_creation() {
    local client_name="$1"
    local payload=$(create_client_payload "$client_name")

    echo "Creating client: $client_name"
    
    # Perform client creation
    client_response=$(curl -s -X POST "$BASE_URL/api/clients" \
        -H "Content-Type: application/json" \
        -d "$payload")

    # Check registration response
    if echo "$client_response" | grep -q "clientId"; then
        echo "✅ Client creation successful for $client_name"
        echo "$client_response" | jq .
    else
        echo "❌ Client creation failed for $client_name"
        echo "Response: $client_response"
    fi
}

# Main test function
main() {
    # Test client creation with different names
    test_client_creation "Test Client 1"
    test_client_creation "Test Client 2"
}

# Run tests
main
