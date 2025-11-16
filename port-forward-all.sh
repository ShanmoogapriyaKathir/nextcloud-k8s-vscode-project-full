#!/bin/bash

NS="nextcloud"

# Forward Nextcloud
kubectl port-forward svc/nextcloud 8080:80 -n $NS &
echo "Nextcloud running on http://localhost:8080"

# Forward Postgres
kubectl port-forward svc/postgres 5432:5432 -n $NS &
echo "Postgres running on localhost:5432"

# Forward Redis
kubectl port-forward svc/redis 6379:6379 -n $NS &
echo "Redis running on localhost:6379"

# Keep script running
wait
