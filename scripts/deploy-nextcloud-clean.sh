#!/usr/bin/env bash
set -euo pipefail

NAMESPACE="nextcloud"
HOSTNAME="nextcloud.local"

echo "🛠 Checking Minikube..."
if ! minikube status &> /dev/null; then
    echo "Starting Minikube..."
    minikube start
fi

echo "Enabling ingress..."
minikube addons enable ingress

MINIKUBE_IP=$(minikube ip)
echo "Minikube IP: $MINIKUBE_IP"

echo "💧 Creating namespace..."
kubectl apply -f k8s/namespace.yaml

echo "🔑 Applying secrets..."
kubectl apply -n $NAMESPACE -f k8s/secrets.yaml

echo "🗑 Cleaning old PVCs and pods..."
kubectl delete statefulset redis -n $NAMESPACE --ignore-not-found
kubectl delete pvc -l app=redis -n $NAMESPACE --ignore-not-found
kubectl delete pvc -l app=postgres -n $NAMESPACE --ignore-not-found
kubectl delete pvc -l app=nextcloud -n $NAMESPACE --ignore-not-found

echo "🐘 Deploying PostgreSQL..."
kubectl apply -n $NAMESPACE -f k8s/postgres/

echo "🧹 Deploying Redis..."
kubectl apply -n $NAMESPACE -f k8s/redis/

echo "☁️ Deploying Nextcloud..."
kubectl apply -n $NAMESPACE -f k8s/nextcloud/

echo "⏳ Waiting for all pods to be ready..."
kubectl wait --for=condition=Ready pod -l app=postgres -n $NAMESPACE --timeout=180s
kubectl wait --for=condition=Ready pod -l app=redis -n $NAMESPACE --timeout=180s
kubectl wait --for=condition=Ready pod -l app=nextcloud -n $NAMESPACE --timeout=180s

echo "✅ Pods are ready!"
kubectl get pods -n $NAMESPACE
kubectl get svc -n $NAMESPACE
kubectl get ingress -n $NAMESPACE

echo "🖥 Adding $HOSTNAME to hosts file (requires admin privileges)..."
if [[ "$OSTYPE" == "msys" || "$OSTYPE" == "win32" ]]; then
    powershell.exe -Command "Add-Content -Path C:\Windows\System32\drivers\etc\hosts -Value '$MINIKUBE_IP $HOSTNAME'"
fi

echo "🚀 Nextcloud should be available at http://$HOSTNAME"
echo "Login: admin / shanadmin-123"
