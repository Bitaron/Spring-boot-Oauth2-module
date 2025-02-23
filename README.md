# Spring Cloud API Gateway with Eureka Server

## Overview
This is a combined Spring Cloud API Gateway and Eureka Server with the following features:
- Embedded Netflix Eureka Server
- API Gateway Routing
- OAuth2 Resource Server Authentication
- Dynamic Routing Configuration
- Centralized Security Configuration

## Prerequisites
- Java 17+
- Maven
- Running OAuth Server

## Configuration
- Update `application.yml` with your specific OAuth and Eureka server details
- Modify `DynamicRoutingConfig` to add/modify service routes

## Key Components
- `SecurityConfig`: Handles OAuth2 Resource Server security
- `DynamicRoutingConfig`: Configures dynamic routing rules
- `ApiGatewayApplication`: Main Spring Boot application

## Running the Application
```bash
mvn spring-boot:run
```

## Security
- Requires JWT token for accessing protected routes
- Uses Resource Owner Password Credentials Grant
- Configurable authentication via `application.yml`

## Routing
Routes are configured based on URL prefixes:
- `/users/**` → user-service
- `/products/**` → product-service
- `/orders/**` → order-service

Customize routes in `DynamicRoutingConfig`.
