# --------------------------------------------------
# 🚀 Stable Nextcloud Deployment Script (No Tunnels)
# --------------------------------------------------

Write-Host "`n🔍 Checking Docker Desktop..."
docker info > $null 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "⚠️ Docker is not running. Start Docker Desktop and press Enter..."
    Read-Host
}

# --------------------------------------------------
# 🚀 Start Minikube
# --------------------------------------------------
Write-Host "`n🚀 Starting Minikube (Docker driver)..."
minikube start --driver=docker --memory=4000mb --cpus=2
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Minikube failed to start. Fix Docker and retry."
    exit
}

Write-Host "✅ Minikube running.`n"

# --------------------------------------------------
# 📦 Deploy Kubernetes Manifests
# --------------------------------------------------
$projectPath = "C:\Users\Windows\Downloads\nextcloud-k8s-vscode-project-full"
Set-Location $projectPath

Write-Host "📦 Applying Kubernetes files..."
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/secrets.yaml
kubectl apply -f k8s/redis/redis-full.yaml
kubectl apply -f k8s/nextcloud/nextcloud-full.yaml
kubectl apply -f k8s/nextcloud/nextcloud-service.yaml

# --------------------------------------------------
# ⏳ Wait for pods
# --------------------------------------------------
Write-Host "`n⏳ Waiting for Nextcloud pod to become ready..."
kubectl wait --for=condition=ready pod -l app=nextcloud -n nextcloud --timeout=180s
kubectl get pods -n nextcloud

# --------------------------------------------------
# 🌍 Open stable NodePort URL
# --------------------------------------------------
Write-Host "`n🌍 Opening Nextcloud in browser..."

# Stable NodePort assigned in YAML → 30080
$ncUrl = "http://192.168.49.2:30080"

Start-Process $ncUrl

Write-Host "`n🎉 Nextcloud is ready at: $ncUrl"
Write-Host "Keep Minikube running while using it."
