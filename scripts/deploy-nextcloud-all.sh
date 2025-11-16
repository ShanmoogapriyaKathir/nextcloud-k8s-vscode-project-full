#!/usr/bin/env bash
set -euo pipefail

# Namespace and hostname
NAMESPACE="nextcloud"
HOSTNAME="nextcloud.local"

echo "🔹 Checking Minikube..."
if ! minikube status &> /dev/null; then
    echo "⚡ Starting Minikube..."
    minikube start --driver=docker
    echo "⚡ Enabling Ingress addon..."
    minikube addons enable ingress
else
    echo "✅ Minikube already running"
fi

MINIKUBE_IP=$(minikube ip)
echo "Minikube IP: $MINIKUBE_IP"

# Apply namespace and secrets
echo "🔹 Applying namespace and secrets..."
kubectl apply -f k8s/namespace.yaml
kubectl apply -n "$NAMESPACE" -f k8s/secrets.yaml

# Deploy PostgreSQL
echo "🐘 Deploying PostgreSQL..."
kubectl apply -n "$NAMESPACE" -f k8s/postgres/

# Clean old Redis pods and PVCs
echo "🧹 Cleaning old Redis pods and PVCs..."
kubectl delete statefulset redis -n "$NAMESPACE" --ignore-not-found
kubectl delete pvc -l app=redis -n "$NAMESPACE" --ignore-not-found || true

# Deploy Redis
echo "🟢 Deploying Redis..."
kubectl apply -n "$NAMESPACE" -f k8s/redis/

# Deploy Nextcloud
echo "☁️ Deploying Nextcloud..."
kubectl apply -n "$NAMESPACE" -f k8s/nextcloud/

# Wait for pods to be ready
echo "⏳ Waiting for pods to be ready (up to 300s)..."
kubectl wait --for=condition=Ready pod -l app=postgres -n "$NAMESPACE" --timeout=300s
kubectl wait --for=condition=Ready pod -l app=redis -n "$NAMESPACE" --timeout=300s
kubectl wait --for=condition=Ready pod -l app=nextcloud -n "$NAMESPACE" --timeout=300s || true

# Show pods and services
echo "📦 Pods status:"
kubectl get pods -n "$NAMESPACE"

echo "🔌 Services status:"
kubectl get svc -n "$NAMESPACE"

# Login info
echo "🚀 Deployment complete!"
echo "🌐 Access Nextcloud at: http://$MINIKUBE_IP:30080"
echo "🔑 Default login: Username=admin | Password=shanadmin-123"
