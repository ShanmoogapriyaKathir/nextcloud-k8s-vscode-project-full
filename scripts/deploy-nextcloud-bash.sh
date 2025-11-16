#!/usr/bin/env bash
# ============================================
# Nextcloud Kubernetes Deployment - Git Bash (Windows)
# One-step deployment for Minikube
# ============================================

set -euo pipefail

NAMESPACE="nextcloud"
HOSTNAME="nextcloud.local"

echo "Checking Minikube..."
if ! minikube status &> /dev/null; then
    echo "Starting Minikube..."
    minikube start
    echo "Enabling Ingress addon..."
    minikube addons enable ingress
else
    echo "Minikube already running"
fi

MINIKUBE_IP=$(minikube ip)
echo "Minikube IP: $MINIKUBE_IP"

echo "Applying namespace and secrets..."
kubectl apply -f k8s/namespace.yaml
kubectl apply -n $NAMESPACE -f k8s/secrets.yaml

echo "Deploying PostgreSQL..."
kubectl apply -n $NAMESPACE -f k8s/postgres/

echo "Cleaning old Redis pods and PVCs..."
kubectl delete statefulset redis -n $NAMESPACE --ignore-not-found
kubectl delete pvc -l app=redis -n $NAMESPACE --ignore-not-found

echo "Deploying Redis..."
kubectl apply -n $NAMESPACE -f k8s/redis/

echo "Deploying Nextcloud..."
kubectl apply -n $NAMESPACE -f k8s/nextcloud/

echo "Waiting for pods to be ready..."
kubectl wait --for=condition=Ready pod -l app=postgres -n $NAMESPACE --timeout=180s
kubectl wait --for=condition=Ready pod -l app=redis -n $NAMESPACE --timeout=180s
kubectl wait --for=condition=Ready pod -l app=nextcloud -n $NAMESPACE --timeout=180s

echo "Pods status:"
kubectl get pods -n $NAMESPACE

echo "Services status:"
kubectl get svc -n $NAMESPACE

echo "Deployment complete!"
echo "Access Nextcloud at http://$HOSTNAME"
echo "Default login: Username=admin  Password=shanadmin-123"
