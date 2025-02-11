#!/bin/bash

# Configuration
BASE_URL="http://localhost:8080"
INTERNAL_CLIENT_ID="internal-client"
INTERNAL_CLIENT_SECRET="secret"

# Color codes
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to get access token for internal client
get_internal_client_token() {
    echo -e "${YELLOW}[TEST] Obtaining access token for internal client${NC}"
    token_response=$(curl -s -X POST "$BASE_URL/oauth2/token" \
        -H "Content-Type: application/x-www-form-urlencoded" \
        -u "$INTERNAL_CLIENT_ID:$INTERNAL_CLIENT_SECRET" \
        -d "grant_type=client_credentials&scope=client.create")

    access_token=$(echo "$token_response" | grep -o '"access_token":"[^"]*' | cut -d'"' -f4)
    
    if [ -z "$access_token" ]; then
        echo -e "${RED}[ERROR] Failed to obtain access token${NC}"
        echo "$token_response"
        exit 1
    fi
    
    echo "$access_token"
}

# Function to create a dynamic client
create_dynamic_client() {
    local access_token="$1"
    local client_name="$2"
    local client_type="${3:-web}"

    # Prepare client registration payload based on type
    case "$client_type" in
        web)
            payload=$(cat <<EOF
{
    "client_name": "$client_name",
    "redirect_uris": [
        "http://localhost:9000/callback",
        "http://localhost:9000/login/oauth2/code/custom-client"
    ],
    "grant_types": ["authorization_code", "refresh_token"],
    "response_types": ["code"],
    "scope": "openid profile email",
    "token_endpoint_auth_method": "client_secret_basic"
}
EOF
)
            ;;
        machine)
            payload=$(cat <<EOF
{
    "client_name": "$client_name",
    "grant_types": ["client_credentials"],
    "scope": "service.read service.write",
    "token_endpoint_auth_method": "client_secret_basic"
}
EOF
)
            ;;
        *)
            echo -e "${RED}[ERROR] Invalid client type: $client_type${NC}"
            return 1
            ;;
    esac

    echo -e "${YELLOW}[TEST] Creating dynamic client: $client_name${NC}"
    
    # Perform client registration
    registration_response=$(curl -s -X POST "$BASE_URL/register" \
        -H "Content-Type: application/json" \
        -H "Authorization: Bearer $access_token" \
        -d "$payload")

    # Validate registration response
    client_id=$(echo "$registration_response" | grep -o '"client_id":"[^"]*' | cut -d'"' -f4)
    client_secret=$(echo "$registration_response" | grep -o '"client_secret":"[^"]*' | cut -d'"' -f4)

    if [ -n "$client_id" ] && [ -n "$client_secret" ]; then
        echo -e "${GREEN}[SUCCESS] Client registration successful for $client_name${NC}"
        echo "Client ID: $client_id"
        echo "Client Secret: $client_secret"
        echo "$registration_response"
        
        # Return client details
        echo "$client_id|$client_secret"
    else
        echo -e "${RED}[ERROR] Client registration failed for $client_name${NC}"
        echo "Response: $registration_response"
        return 1
    fi
}

# Function to test client authentication
test_client_authentication() {
    local client_id="$1"
    local client_secret="$2"
    local grant_type="${3:-client_credentials}"
    local scope="${4:-service.read}"

    echo -e "${YELLOW}[TEST] Testing client authentication for $client_id${NC}"

    # Attempt to get token
    token_response=$(curl -s -X POST "$BASE_URL/oauth2/token" \
        -H "Content-Type: application/x-www-form-urlencoded" \
        -u "$client_id:$client_secret" \
        -d "grant_type=$grant_type&scope=$scope")

    access_token=$(echo "$token_response" | grep -o '"access_token":"[^"]*' | cut -d'"' -f4)

    if [ -n "$access_token" ]; then
        echo -e "${GREEN}[SUCCESS] Client authentication successful for $client_id${NC}"
        echo "$token_response"
    else
        echo -e "${RED}[ERROR] Client authentication failed for $client_id${NC}"
        echo "Response: $token_response"
        return 1
    fi
}

# Main test function
main() {
    # Get internal client access token
    access_token=$(get_internal_client_token)

    # Test web application client creation
    web_client=$(create_dynamic_client "$access_token" "WebApp Test Client" "web")
    IFS='|' read -r web_client_id web_client_secret <<< "$web_client"

    # Test machine-to-machine client creation
    machine_client=$(create_dynamic_client "$access_token" "M2M Test Client" "machine")
    IFS='|' read -r machine_client_id machine_client_secret <<< "$machine_client"

    # Test client authentication
    test_client_authentication "$web_client_id" "$web_client_secret" "authorization_code" "openid profile"
    test_client_authentication "$machine_client_id" "$machine_client_secret" "client_credentials" "service.read"
}

# Run tests
main
