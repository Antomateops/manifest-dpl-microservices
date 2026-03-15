#!/bin/bash

set -e

MANIFEST_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "========================================"
echo "  🚀  Deploying Microservices to K8s"
echo "========================================"

# 1. Namespace
echo ""
echo "📦 [1/7] Applying namespace..."
kubectl apply -f "$MANIFEST_DIR/namespace.yaml"

# 2. Database (PostgreSQL)
echo ""
echo "🐘 [2/7] Applying PostgreSQL databases..."
kubectl apply -f "$MANIFEST_DIR/database/"

# 3. Config Service
echo ""
echo "⚙️  [3/7] Applying config-service..."
kubectl apply -f "$MANIFEST_DIR/config-service/"

# Wait for config-service to be ready before proceeding
echo ""
echo "⏳ Waiting for config-service pod to be Ready (timeout: 90s)..."
kubectl wait --for=condition=Ready pod \
  -l app=config-service \
  -n microservices \
  --timeout=90s

# 4. User Service
echo ""
echo "👤 [4/7] Applying user-service..."
kubectl apply -f "$MANIFEST_DIR/user-service/"

# 5. Product Service
echo ""
echo "📦 [5/7] Applying product-service..."
kubectl apply -f "$MANIFEST_DIR/product-service/"

# 6. API Gateway
echo ""
echo "🌐 [6/7] Applying api-gateway..."
kubectl apply -f "$MANIFEST_DIR/api-geteway/"

# 7. Vault
echo ""
echo "🔐 [7/7] Applying vault..."
kubectl apply -f "$MANIFEST_DIR/vault/"

echo ""
echo "========================================"
echo "  ✅  All resources applied!"
echo "========================================"
echo ""
echo "Check pod status:"
echo "  kubectl get pods -n microservices"
echo ""
echo "Watch until all Running:"
echo "  kubectl get pods -n microservices -w"
