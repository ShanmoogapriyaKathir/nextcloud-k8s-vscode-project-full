#!/usr/bin/env bash
set -euo pipefail

NAMESPACE="nextcloud"

echo "🛠  Checking Minikube..."
if ! minikube status &>/dev/null; then
    echo "⚡ Starting Minikube..."
    minikube start --driver=docker
    echo "⚡ Enabling Ingress addon..."
    minikube addons enable ingress
else
    echo "✅ Minikube already running"
fi

MINIKUBE_IP=$(minikube ip)
echo "Minikube IP: $MINIKUBE_IP"

echo "✅ Creating namespace and secrets..."
kubectl apply -f k8s/namespace.yaml
kubectl apply -n "$NAMESPACE" -f k8s/secrets.yaml

echo "🐘 Deploying PostgreSQL..."
kubectl apply -n "$NAMESPACE" -f k8s/postgres/

echo "🧹 Cleaning old Redis pods and PVCs..."
kubectl delete statefulset redis -n "$NAMESPACE" --ignore-not-found
kubectl delete pvc -l app=redis -n "$NAMESPACE" --ignore-not-found || true

echo "🟢 Deploying Redis..."
kubectl apply -n "$NAMESPACE" -f k8s/redis/

echo "☁️ Deploying Nextcloud..."
kubectl delete deployment nextcloud -n "$NAMESPACE" --ignore-not-found
kubectl apply -n "$NAMESPACE" -f k8s/nextcloud/

echo "⏳ Waiting for all pods to be ready (up to 300s)..."
kubectl wait --for=condition=Ready pod -l app=postgres -n "$NAMESPACE" --timeout=300s
kubectl wait --for=condition=Ready pod -l app=redis -n "$NAMESPACE" --timeout=300s
kubectl wait --for=condition=Ready pod -l app=nextcloud -n "$NAMESPACE" --timeout=300s || true

echo "📦 Pods status:"
kubectl get pods -n "$NAMESPACE"

echo "🔌 Services status:"
kubectl get svc -n "$NAMESPACE"

# Final login info
NEXTCLOUD_URL="http://${MINIKUBE_IP}:30080"
echo "🚀 Deployment complete!"
echo "🌐 Access Nextcloud at: $NEXTCLOUD_URL"
echo "🔑 Login credentials: Username=admin | Password=shanadmin-123"

# Attempt to open in default browser automatically
if command -v xdg-open >/dev/null 2>&1; then
    xdg-open "$NEXTCLOUD_URL"
elif command -v start >/dev/null 2>&1; then
    cmd.exe /C start "$NEXTCLOUD_URL"
elif command -v open >/dev/null 2>&1; then
    open "$NEXTCLOUD_URL"
else
    echo "⚠️ Could not open browser automatically. Please open the URL manually."
fi
