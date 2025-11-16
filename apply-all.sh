#!/bin/bash
# Apply Nextcloud Kubernetes stack in correct order

echo "Applying namespace..."
kubectl apply -f k8s/namespace.yaml

echo "Applying secrets..."
kubectl apply -f k8s/secrets.yaml -n nextcloud

echo "Applying PVCs..."
kubectl apply -f k8s/pvc-templates.yaml -n nextcloud

echo "Applying Postgres StatefulSet..."
kubectl apply -f k8s/postgres/postgres-statefuls.yaml -n nextcloud

echo "Applying Postgres Service..."
kubectl apply -f k8s/postgres/postgres-service.yaml -n nextcloud

echo "Applying Redis..."
kubectl apply -f k8s/redis/redis-full.yaml -n nextcloud

echo "Applying Nextcloud Deployment..."
kubectl apply -f k8s/nextcloud/nextcloud-full.yaml -n nextcloud

echo "Applying Nextcloud Service..."
kubectl apply -f k8s/nextcloud/nextcloud-service.yaml -n nextcloud

echo "Applying Ingress..."
kubectl apply -f k8s/nextcloud/nextcloud-ingress.yaml -n nextcloud

echo "All resources applied successfully!"
