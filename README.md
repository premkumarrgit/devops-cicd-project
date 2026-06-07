# DevOps CI/CD Project

Complete CI/CD pipeline with GitHub, Jenkins, Docker, and Kubernetes.

## Project Structure
```
devops-project/
├── app.py                  # Flask application
├── requirements.txt        # Python dependencies
├── Dockerfile             # Docker container configuration
├── Jenkinsfile            # Jenkins pipeline script
├── k8s/
│   ├── deployment.yaml    # Kubernetes deployment
│   └── service.yaml       # Kubernetes service
└── README.md
```

## Prerequisites

### 1. Install Docker Desktop
- Download from: https://www.docker.com/products/docker-desktop
- Install and start Docker Desktop
- Verify: `docker --version`

### 2. Install Minikube (Local Kubernetes)
- Download from: https://minikube.sigs.k8s.io/docs/start/
- For Windows: `choco install minikube` OR download .exe installer
- Verify: `minikube version`

### 3. Install kubectl
- Download from: https://kubernetes.io/docs/tasks/tools/
- Add to PATH
- Verify: `kubectl version --client`

### 4. Install Jenkins
**Option A: Run Jenkins in Docker (Recommended for local)**
```bash
docker run -d -p 8080:8080 -p 50000:50000 ^
  -v jenkins_home:/var/jenkins_home ^
  -v /var/run/docker.sock:/var/run/docker.sock ^
  --name jenkins jenkins/jenkins:lts
```

**Option B: Install Jenkins directly**
- Download from: https://www.jenkins.io/download/
- Install and start Jenkins service
- Access: http://localhost:8080

### 5. Install Git
- Download from: https://git-scm.com/download/win
- Verify: `git --version`

---

## Step-by-Step Setup Guide

### STEP 1: Start Minikube
```bash
# Start Minikube with Docker driver
minikube start --driver=docker

# Verify cluster is running
kubectl cluster-info

# Enable Docker environment (important!)
minikube docker-env
```

**For Windows PowerShell:**
```powershell
minikube -p minikube docker-env --shell powershell | Invoke-Expression
```

**For Windows CMD:**
```cmd
@FOR /f "tokens=*" %i IN ('minikube -p minikube docker-env --shell cmd') DO @%i
```

### STEP 2: Setup GitHub Repository

1. **Create new repository on GitHub:**
   - Go to https://github.com/new
   - Name: `devops-cicd-project`
   - Keep it public or private
   - Don't initialize with README

2. **Push code to GitHub:**
```bash
cd C:\devops-project
git init
git add .
git commit -m "Initial commit - DevOps CI/CD project"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/devops-cicd-project.git
git push -u origin main
```

### STEP 3: Configure Jenkins

1. **Access Jenkins:**
   - Open http://localhost:8080
   - Get initial admin password:
     ```bash
     docker exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword
     ```
   - Install suggested plugins

2. **Install Required Jenkins Plugins:**
   - Go to: Manage Jenkins → Plugins → Available plugins
   - Install:
     - Git plugin
     - GitHub plugin
     - Docker plugin
     - Kubernetes CLI plugin
     - Pipeline plugin

3. **Configure Jenkins for Docker & Kubernetes:**
   
   **If Jenkins is in Docker, execute:**
   ```bash
   docker exec -u root jenkins bash -c "curl -LO https://storage.googleapis.com/kubernetes-release/release/$(curl -s https://storage.googleapis.com/kubernetes-release/release/stable.txt)/bin/linux/amd64/kubectl && chmod +x kubectl && mv kubectl /usr/local/bin/"
   
   docker exec -u root jenkins apt-get update && apt-get install -y docker.io
   ```

4. **Copy Kubernetes config to Jenkins:**
   ```bash
   docker cp %USERPROFILE%\.kube\config jenkins:/var/jenkins_home/.kube/config
   docker exec jenkins chmod 644 /var/jenkins_home/.kube/config
   ```

### STEP 4: Create Jenkins Pipeline Job

1. **Create New Item:**
   - Click "New Item"
   - Name: `devops-cicd-pipeline`
   - Select: "Pipeline"
   - Click OK

2. **Configure Pipeline:**
   - Scroll to "Pipeline" section
   - Definition: "Pipeline script from SCM"
   - SCM: Git
   - Repository URL: `https://github.com/YOUR_USERNAME/devops-cicd-project.git`
   - Branch: `*/main`
   - Script Path: `Jenkinsfile`
   - Save

3. **Add GitHub Webhook (Optional for auto-trigger):**
   - Go to GitHub repo → Settings → Webhooks
   - Add webhook: `http://YOUR_JENKINS_URL:8080/github-webhook/`
   - Content type: application/json
   - Events: Just the push event

### STEP 5: Build Docker Image Manually (First Time)

```bash
# Make sure you're using Minikube's Docker daemon
cd C:\devops-project

# Build the image
docker build -t devops-app:latest .

# Verify image
docker images | findstr devops-app
```

### STEP 6: Run Jenkins Pipeline

1. Go to Jenkins dashboard
2. Click on `devops-cicd-pipeline`
3. Click "Build Now"
4. Watch the pipeline stages execute
5. Check Console Output for logs

### STEP 7: Verify Deployment

```bash
# Check pods
kubectl get pods

# Check service
kubectl get svc

# Check deployment
kubectl get deployment

# Get Minikube service URL
minikube service devops-app-service --url
```

### STEP 8: Access the Application

```bash
# Get the application URL
minikube service devops-app-service
```

Or manually:
```bash
# Get Minikube IP
minikube ip

# Access app at: http://MINIKUBE_IP:30080
```

---

## Testing the CI/CD Pipeline

1. **Make a change to app.py:**
```python
# Change the title or text
<h1>🚀 DevOps CI/CD Pipeline v2.0</h1>
```

2. **Commit and push:**
```bash
git add app.py
git commit -m "Update app version"
git push origin main
```

3. **Trigger Jenkins build:**
   - Manually click "Build Now" OR
   - Webhook auto-triggers if configured

4. **Verify changes:**
   - Check Jenkins build logs
   - Access application URL
   - See updated content

---

## Useful Commands

### Docker Commands
```bash
# List images
docker images

# Remove image
docker rmi devops-app:latest

# View running containers
docker ps
```

### Kubernetes Commands
```bash
# Get all resources
kubectl get all

# View pod logs
kubectl logs <pod-name>

# Describe pod
kubectl describe pod <pod-name>

# Delete deployment
kubectl delete deployment devops-app

# Delete service
kubectl delete service devops-app-service

# Restart deployment
kubectl rollout restart deployment/devops-app
```

### Minikube Commands
```bash
# Start Minikube
minikube start

# Stop Minikube
minikube stop

# Delete cluster
minikube delete

# View dashboard
minikube dashboard

# SSH into Minikube
minikube ssh
```

---

## Troubleshooting

### Issue: ImagePullBackOff in Kubernetes
**Solution:** Ensure you're using Minikube's Docker daemon
```bash
minikube docker-env
# Run the output commands for your shell
# Rebuild the image
```

### Issue: Jenkins can't connect to Kubernetes
**Solution:** Copy kubeconfig to Jenkins
```bash
docker cp %USERPROFILE%\.kube\config jenkins:/var/jenkins_home/.kube/config
```

### Issue: Port already in use
**Solution:** Change NodePort in service.yaml or stop conflicting service

### Issue: Pipeline fails at Docker build
**Solution:** Ensure Docker is running and Jenkins has access

---

## Clean Up

```bash
# Delete Kubernetes resources
kubectl delete -f k8s/

# Stop Minikube
minikube stop

# Stop Jenkins
docker stop jenkins
docker rm jenkins

# Remove Docker images
docker rmi devops-app:latest
```

---

## Architecture Flow

```
Developer → GitHub (Push Code)
              ↓
         Jenkins (Webhook/Poll)
              ↓
    Build Docker Image
              ↓
         Run Tests
              ↓
   Deploy to Kubernetes (Minikube)
              ↓
    Application Running (http://MINIKUBE_IP:30080)
```

## Next Steps

- Add automated tests (pytest)
- Implement blue-green deployment
- Add monitoring (Prometheus/Grafana)
- Set up staging environment
- Add security scanning
- Implement rollback strategy

---

## Support

For issues or questions:
1. Check Jenkins console logs
2. Check Kubernetes pod logs: `kubectl logs <pod-name>`
3. Verify all services are running
4. Check Docker daemon is accessible

Happy DevOps! 🚀
