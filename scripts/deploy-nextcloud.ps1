# ==============================
# Nextcloud Kubernetes Deployment Script (PowerShell)
# ==============================

$namespace = "nextcloud"

Write-Host "🛠 Applying namespace..."
kubectl apply -f k8s/namespace.yaml

Write-Host "🔑 Applying secrets..."
kubectl apply -n $namespace -f k8s/secrets.yaml

Write-Host "💾 Deploying PostgreSQL..."
kubectl apply -n $namespace -f k8s/postgres/

Write-Host "🧹 Cleaning old Redis (if any)..."
kubectl delete statefulset redis -n $namespace --ignore-not-found
kubectl delete pvc -l app=redis -n $namespace --ignore-not-found
kubectl apply -n $namespace -f k8s/redis/

Write-Host "☁️ Deploying Nextcloud..."
kubectl apply -n $namespace -f k8s/nextcloud/

Write-Host "⏳ Waiting for all pods..."
kubectl wait --for=condition=Ready pod -l app=postgres -n $namespace --timeout=180s
kubectl wait --for=condition=Ready pod -l app=redis -n $namespace --timeout=180s
kubectl wait --for=condition=Ready pod -l app=nextcloud -n $namespace --timeout=180s

kubectl get pods -n $namespace
kubectl get svc -n $namespace

Write-Host "✅ Deployment complete! Access Nextcloud via NodePort or Ingress."
