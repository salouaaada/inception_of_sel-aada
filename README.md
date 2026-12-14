# Inception of Things

This project is part of the 42 curriculum. It introduces virtualization, Vagrant, Kubernetes, K3s, K3d, and Argo CD.

# Part 3 – K3d and Argo CD

## 1. Overview

The objective of Part 3 is to create a local Kubernetes cluster using K3d and deploy an application automatically with Argo CD following the GitOps approach.

## 2. Technologies

- **Docker:** Container runtime.
- **K3d:** Runs K3s Kubernetes clusters inside Docker.
- **Kubernetes:** Container orchestration platform.
- **kubectl:** CLI used to manage Kubernetes resources.
- **Argo CD:** GitOps continuous delivery tool.
- **GitHub:** Stores the application manifests.

## 3. Project Structure

```text
p3/
├── application.yaml
├── confs/
│   ├── deployment.yaml
│   └── service.yaml
└── scripts/
    └── install.sh
```

## 4. Installation

On a fresh Ubuntu Server VM (without Vagrant), install Git and clone the repository:

```bash
sudo apt update
sudo apt install -y git
git clone https://github.com/salouaaada/inception_of_sel-aada.git
cd inception_of_sel-aada/p3/scripts
```

Run the installation script:

```bash
chmod +x install.sh
./install.sh
cd ../..
```

The script installs Docker, K3d, kubectl, and the required dependencies.

After installation, log out and log in again to apply Docker group permissions.

## 5. Create the Kubernetes Cluster

Make sure Docker is running:

```bash
sudo systemctl enable --now docker
docker ps
```

Create the K3d cluster:

```bash
k3d cluster create p3-cluster
```

Verify the cluster:

```bash
k3d cluster list
kubectl get nodes -o wide
kubectl get namespaces
```

The cluster contains one Kubernetes server node running inside a Docker container.

## 6. Create Namespaces

Two namespaces are used:

- `argocd`: Dedicated to Argo CD.
- `dev`: Contains the application.

Create the Argo CD namespace:

```bash
kubectl create namespace argocd
```

The `dev` namespace is created automatically by Argo CD through the `CreateNamespace=true` sync option.

## 7. Install Argo CD

Create the Argo CD namespace:

```bash
kubectl create namespace argocd
```

Install Argo CD using its official manifest:

```bash
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
```

Wait until the Argo CD pods are ready:

```bash
kubectl get pods -n argocd
```

All Argo CD pods should reach the Running state.

## 8. Configure Argo CD Application

The file `application.yaml` defines the Argo CD Application.

It specifies:

- GitHub repository URL.
- Git branch: `main` (HEAD).
- Manifest path: `p3/confs`.
- Destination namespace: `dev`.
- Automatic synchronization.
- Prune and self-heal enabled.
- Automatic creation of the `dev` namespace.

Apply the Application manifest:

```bash
kubectl apply -f p3/application.yaml
```

Check the Application:

```bash
kubectl get applications -n argocd
```

Argo CD monitors the GitHub repository and automatically synchronizes Kubernetes resources when changes are pushed.

## 9. Deploy the Application

The application uses the public Docker image:

```text
wil42/playground
```

The Kubernetes manifests define:

- A Deployment named `wil-playground`.
- A Service named `wil-playground`.
- Application container port: `8888`.

Check the deployment:

```bash
kubectl get pods -n dev
kubectl get deployments -n dev
kubectl get services -n dev
```

## 10. Test GitOps – Update v1 to v2

The application has two versions:

- `wil42/playground:v1`
- `wil42/playground:v2`

To test GitOps automatic synchronization:

1. Change the image tag in `p3/confs/deployment.yaml` from `v1` to `v2`.
2. Commit and push the change to GitHub:

```bash
git add p3/confs/deployment.yaml
git commit -m "Update playground to v2"
git push origin main
```

3. Argo CD detects the new commit.
4. Argo CD automatically synchronizes the deployment.
5. Verify the application:

```bash
kubectl get pods -n dev
kubectl get deployment -n dev
curl http://localhost:8888
```

Expected v1 response:

```json
{"status":"ok", "message": "v1"}
```

Expected v2 response:

```json
{"status":"ok", "message": "v2"}
```

The successful update from v1 to v2 demonstrates GitOps automatic synchronization.