#!/bin/bash

MANIFEST_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "========================================"
echo "  🗑️   Deleting Microservices from K8s"
echo "========================================"

# Delete in reverse order (apps first, then infra, then namespace)
echo ""
echo "🔐 Deleting vault..."
kubectl delete -f "$MANIFEST_DIR/vault/" --ignore-not-found

echo ""
echo "🌐 Deleting api-gateway..."
kubectl delete -f "$MANIFEST_DIR/api-geteway/" --ignore-not-found

echo ""
echo "📦 Deleting product-service..."
kubectl delete -f "$MANIFEST_DIR/product-service/" --ignore-not-found

echo ""
echo "👤 Deleting user-service..."
kubectl delete -f "$MANIFEST_DIR/user-service/" --ignore-not-found

echo ""
echo "⚙️  Deleting config-service..."
kubectl delete -f "$MANIFEST_DIR/config-service/" --ignore-not-found

echo ""
echo "🐘 Deleting PostgreSQL databases..."
kubectl delete -f "$MANIFEST_DIR/database/" --ignore-not-found

# Delete PVCs left behind by StatefulSets (not auto-deleted)
echo ""
echo "💾 Deleting PersistentVolumeClaims..."
kubectl delete pvc \
  postgres-user-data-postgres-user-0 \
  postgres-product-data-postgres-product-0 \
  -n microservices \
  --ignore-not-found

echo ""
echo "📦 Deleting namespace (this removes everything remaining)..."
kubectl delete -f "$MANIFEST_DIR/namespace.yaml" --ignore-not-found

echo ""
echo "========================================"
echo "  ✅  All resources deleted!"
echo "========================================"
