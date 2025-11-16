#!/usr/bin/env bash
# ============================================
# Fully Automated Nextcloud Kubernetes Deployment
# Windows Git Bash + Minikube
# ============================================

set -euo pipefail

NAMESPACE="nextcloud"
NEXTCLOUD_HOST="nextcloud.local"  # Ingress host
NODEPORT_HTTP=30080               # NodePort fallback
USE_INGRESS=true                  # Set false to use NodePort

echo "🟢 Checking Minikube status..."
if ! minikube status &> /dev/null; then
    echo "🚀 Starting Minikube..."
    minikube start
    echo "✨ Enabling Ingress addon..."
    minikube addons enable ingress
else
    echo "✅ Minikube is already running"
fi

# Apply all manifests using existing apply-all.sh
echo "📦 Running apply-all.sh..."
chmod +x scripts/apply-all.sh
./scripts/apply-all.sh

# Open Nextcloud in browser
if [ "$USE_INGRESS" = true ]; then
    echo "🌐 Opening Nextcloud via Ingress: http://$NEXTCLOUD_HOST"
    # Start minikube tunnel if not already running
    if ! pgrep -f "minikube tunnel" > /dev/null; then
        (minikube tunnel &) 
        sleep 5
    fi
    start http://$NEXTCLOUD_HOST
else
    echo "🌐 Opening Nextcloud via NodePort: http://localhost:$NODEPORT_HTTP"
    start http://localhost:$NODEPORT_HTTP
fi

echo "✅ Deployment complete! All pods should be running."
kubectl get pods -n $NAMESPACE
kubectl get svc -n $NAMESPACE
