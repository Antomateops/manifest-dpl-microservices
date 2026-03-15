# Spring Boot Microservices Deployment Guide

This repository contains the Kubernetes deployment configuration for a Spring Boot microservices architecture. It includes an API Gateway, an externalized Config Server, PostgreSQL databases, and multiple backend services (Product and User services).

## Architecture Overview

The deployment consists of the following components running in the `microservices` namespace:

1.  **API Gateway**: Acts as the single entry point for all client requests and routes them to the appropriate microservice.
2.  **Config Server**: Centralized configuration management. It fetches configuration properties (like database credentials, server ports, and Hibernate DDL settings) from a remote Git repository (`https://github.com/tochratana/config-server`).
3.  **Databases**: Dedicated PostgreSQL instances for each microservice (`postgres-product` and `postgres-user`).
4.  **Microservices**:
    *   **Product Service**: Manages product data.
    *   **User Service**: Manages user data.
5.  **Vault** (Optional/Pending): Secret management (currently in ImagePullBackOff).

## How Routing Works (API Gateway)

The API Gateway is exposed externally via a `NodePort` service on port `30080`. It uses Spring Cloud Gateway routing rules defined via environment variables in `gateway-deployment.yaml`.

The services handle base paths differently to demonstrate two different routing techniques:

### 1. Product Service: Direct Routing
*   **External Request**: `GET http://<NodeIP>:30080/api/v1/products`
*   **Gateway Rule**: Matches `Path=/api/v1/products/**`
*   **Internal Forwarding**: Forwards the exact path directly to the `product-service` pod on port 80.
*   **Service Controller**: The Spring `@RestController` is mapped to `/api/v1/products`.

### 2. User Service: Rewrite Path Routing
*   **External Request**: `GET http://<NodeIP>:30080/users`
*   **Gateway Rule**: Matches `Path=/users` or `Path=/users/**`
*   **Rewrite Filter**: Applies a `RewritePath` filter. It strips the `/users` prefix and rewrites it to `/api/v1/users` internally.
*   **Internal Forwarding**: Forwards the rewritten request to the `user-service` pod on port 80.
*   **Service Controller**: The Spring `@RestController` is mapped to `/api/v1/users`.

This means the outside world sees the concise `/users` URL, while the internal application code consistently uses the `/api/v1/users` convention.

## Available Endpoints

Based on the current controller implementations, the following endpoints are available:

**Product Endpoints:**
*   `GET /api/v1/products`: List all products
*   `POST /api/v1/products`: Create a new product

**User Endpoints:**
*   `GET /users`: List all users
*   `POST /users`: Create a new user

*(Note: Get by ID, PUT, and DELETE operations are not currently implemented in the controller source code).*

## Application Configuration Lifecycle

1.  The `config-service` starts and pulls configuration YAML files from the GitHub repository (`https://github.com/tochratana/config-server`).
2.  When `product-service` or `user-service` starts, their deployment YAMLs define `SPRING_APPLICATION_NAME`.
3.  The service contacts the `config-service` (`http://config-service:8888`) and requests the configuration matching its application name.
4.  Crucially, we set specific environment variables in the Kubernetes deployment YAMLs to **override** conflicting or dangerous settings coming from the Git config server:
    *   `SPRING_DATASOURCE_URL`: Overrides `localhost` URLs from Git to point to the correct in-cluster Kubernetes DNS names (e.g., `postgres-product`).
    *   `SERVER_PORT`: Ensures the application binds to the correct container port (e.g., 8383 or 8181) instead of the config server's default port.
    *   `SPRING_JPA_HIBERNATE_DDL_AUTO`: Set to `update` to safely create/update database tables without dropping data, overriding the dangerous `create-drop` setting in the Git config.

## Deployment Instructions

To deploy the entire stack, apply the manifests in the following order:

```bash
# 1. Create the namespace
kubectl apply -f namespace.yaml
# (Optionally run apply.sh to apply everything)

# 2. Deploy Databases
kubectl apply -f database/postgres-product-deployment.yaml
kubectl apply -f database/postgres-user-deployment.yaml
kubectl apply -f database/postgres-product-service.yaml
# ... (apply other DB services)

# 3. Deploy Config Server
kubectl apply -f config-service/deployment.yaml
kubectl apply -f config-service/service.yaml

# 4. Deploy Microservices
kubectl apply -f product-service/product-deployment.yaml
kubectl apply -f product-service/product-service.yaml
kubectl apply -f user-service/user-deployment.yaml
kubectl apply -f user-service/user-service.yaml

# 5. Deploy API Gateway
kubectl apply -f api-geteway/gateway-deployment.yaml
kubectl apply -f api-geteway/geteway-service.yaml
```

Check the status with:
```bash
kubectl get pods,svc -n microservices
```
