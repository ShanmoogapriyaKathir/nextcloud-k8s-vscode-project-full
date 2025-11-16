#!/usr/bin/env bash
# ============================================
# Nextcloud Kubernetes Full Deployment Script
# Works on Windows Git Bash with Minikube
# Auto-opens browser after deployment
# ============================================

set -euo pipefail

NAMESPACE="nextcloud"
NEXTCLOUD_HOST="nextcloud.local"  # Change if using a different hostname
NODEPORT_HTTP=30080               # NodePort from nextcloud service
USE_INGRESS=true                  # Set to false if you want NodePort instead

echo "🛠  Applying namespace..."
kubectl apply -f k8s/namespace.yaml

echo "🔑 Applying secrets..."
kubectl apply -n $NAMESPACE -f k8s/secrets.yaml

# -------------------
# PostgreSQL
# -------------------
echo "🐘 Deploying PostgreSQL..."
kubectl apply -n $NAMESPACE -f k8s/postgres/postgres-service.yaml
kubectl apply -n $NAMESPACE -f k8s/postgres/postgres-statefulset.yaml

# -------------------
# Redis — clean old data first
# -------------------
echo "🧹 Cleaning old Redis StatefulSet and PVC..."
kubectl delete statefulset redis -n $NAMESPACE --ignore-not-found
kubectl delete pvc -l app=redis -n $NAMESPACE --ignore-not-found

echo "🟢 Deploying fresh Redis..."
kubectl apply -n $NAMESPACE -f k8s/redis/redis-service.yaml
kubectl apply -n $NAMESPACE -f k8s/redis/redis-deployment.yaml

# -------------------
# Nextcloud
# -------------------
echo "☁️ Deploying Nextcloud..."
kubectl apply -n $NAMESPACE -f k8s/nextcloud/nextcloud-service.yaml
kubectl apply -n $NAMESPACE -f k8s/nextcloud/nextcloud-deployment.yaml
kubectl apply -n $NAMESPACE -f k8s/nextcloud/nextcloud-ingress.yaml

# -------------------
# Wait for pods to be ready
# -------------------
echo "⏳ Waiting for all pods to be running..."
kubectl wait --for=condition=Ready pod -l app=postgres -n $NAMESPACE --timeout=180s
kubectl wait --for=condition=Ready pod -l app=redis -n $NAMESPACE --timeout=180s
kubectl wait --for=condition=Ready pod -l app=nextcloud -n $NAMESPACE --timeout=180s

echo "✅ All pods are running!"
kubectl get pods -n $NAMESPACE
kubectl get svc -n $NAMESPACE

# -------------------
# Open Nextcloud in browser
# -------------------
if [ "$USE_INGRESS" = true ]; then
    echo "🌐 Opening Nextcloud via Ingress: http://$NEXTCLOUD_HOST"
    # Start Minikube tunnel in background if not already running
    (minikube tunnel &)
    # Wait a few seconds to let tunnel start
    sleep 5
    # Open browser
    start http://$NEXTCLOUD_HOST
else
    echo "🌐 Opening Nextcloud via NodePort: http://localhost:$NODEPORT_HTTP"
    start http://localhost:$NODEPORT_HTTP
fi
