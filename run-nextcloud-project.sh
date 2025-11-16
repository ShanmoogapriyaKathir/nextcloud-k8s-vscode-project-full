#!/bin/bash

NS="nextcloud"
NEXTCLOUD_DEPLOY="nextcloud"
NEXTCLOUD_IMAGE="nextcloud:28.0.14-apache"  # must match your PVC data version

echo "Applying Kubernetes manifests..."
bash scripts/apply-all.sh

echo "Updating Nextcloud image..."
kubectl set image deployment/$NEXTCLOUD_DEPLOY $NEXTCLOUD_DEPLOY=$NEXTCLOUD_IMAGE -n $NS

echo "Waiting for Nextcloud pod to be ready..."
while [[ $(kubectl get pods -n $NS -l app=nextcloud -o 'jsonpath={..status.containerStatuses[0].ready}') != "true" ]]; do
  echo "Waiting for Nextcloud pod..."
  sleep 5
done

echo "Nextcloud pod is ready."

# Get pod names (optional, for logging)
NEXTCLOUD_POD=$(kubectl get pods -n $NS -l app=nextcloud -o jsonpath="{.items[0].metadata.name}")
POSTGRES_POD=$(kubectl get pods -n $NS -l app=postgres -o jsonpath="{.items[0].metadata.name}")
REDIS_POD=$(kubectl get pods -n $NS -l app=redis -o jsonpath="{.items[0].metadata.name}")

echo "Starting port-forwarding..."
kubectl port-forward svc/nextcloud 8080:80 -n $NS &
kubectl port-forward svc/postgres 5432:5432 -n $NS &
kubectl port-forward svc/redis 6379:6379 -n $NS &

sleep 5
echo "Opening Nextcloud in browser..."
start http://localhost:8080

echo "All services are now accessible locally."
echo "Nextcloud: http://localhost:8080"
echo "Postgres: localhost:5432"
echo "Redis: localhost:6379"

# Keep script running to maintain port-forward
wait
