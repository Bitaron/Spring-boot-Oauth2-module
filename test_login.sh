#!/bin/bash

# Test users
declare -A users=(
    ["admin"]="Password123!"
    ["user"]="Password123!"
    ["client_manager"]="Password123!"
    ["invalid_user"]="WrongPassword"
)

# Function to test login
test_login() {
    local username="$1"
    local password="$2"
    
    echo "Testing login for user: $username"
    
    # Perform login request
    response=$(curl -s -c /tmp/cookies.txt -b /tmp/cookies.txt -L -X POST http://localhost:8080/login \
      -H "Content-Type: application/x-www-form-urlencoded" \
      -d "username=$username&password=$password")
    
    # Check login status
    if [[ $? -eq 0 ]]; then
        if [[ "$response" == *"Dashboard"* ]]; then
            echo " Login successful for $username"
            return 0
        else
            echo " Login failed for $username"
            return 1
        fi
    else
        echo " Network error during login for $username"
        return 1
    fi
}

# Test all users
main() {
    local total_tests=0
    local passed_tests=0
    
    for username in "${!users[@]}"; do
        password="${users[$username]}"
        ((total_tests++))
        
        if test_login "$username" "$password"; then
            ((passed_tests++))
        fi
    done
    
    echo "Test Summary:"
    echo "Total Tests: $total_tests"
    echo "Passed Tests: $passed_tests"
    echo "Failed Tests: $((total_tests - passed_tests))"
}

# Run tests
main
