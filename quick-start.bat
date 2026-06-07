@echo off
echo ========================================
echo DevOps Project - Quick Setup
echo ========================================
echo.

echo Step 1: Starting Minikube...
minikube start --driver=docker
if %errorlevel% neq 0 (
    echo ERROR: Failed to start Minikube
    pause
    exit /b 1
)

echo.
echo Step 2: Configuring Docker environment...
@FOR /f "tokens=*" %%i IN ('minikube -p minikube docker-env --shell cmd') DO @%%i

echo.
echo Step 3: Building Docker image...
docker build -t devops-app:latest .
if %errorlevel% neq 0 (
    echo ERROR: Failed to build Docker image
    pause
    exit /b 1
)

echo.
echo Step 4: Deploying to Kubernetes...
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml

echo.
echo Step 5: Waiting for deployment...
kubectl rollout status deployment/devops-app

echo.
echo ========================================
echo Deployment Complete!
echo ========================================
echo.
echo Access your application:
minikube service devops-app-service --url
echo.
echo Or open browser:
minikube service devops-app-service
echo.
pause
