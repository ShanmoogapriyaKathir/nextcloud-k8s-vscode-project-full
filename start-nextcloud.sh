#!/bin/bash

NS="nextcloud"
DEPLOYMENT="nextcloud"
IMAGE="nextcloud:28.0.14-apache"  # make sure this matches your data version

echo "Updating Nextcloud image to $IMAGE..."
kubectl set image deployment/$DEPLOYMENT $DEPLOYMENT=$IMAGE -n $NS

echo "Waiting for Nextcloud pod to be ready..."
while [[ $(kubectl get pods -n $NS -l app=nextcloud -o 'jsonpath={..status.containerStatuses[0].ready}') != "true" ]]; do
  echo "Waiting for pod..."
  sleep 5
done

POD_NAME=$(kubectl get pods -n $NS -l app=nextcloud -o jsonpath="{.items[0].metadata.name}")

echo "Nextcloud pod $POD_NAME is ready."

echo "Starting port-forwarding..."
kubectl port-forward svc/nextcloud 8080:80 -n $NS

