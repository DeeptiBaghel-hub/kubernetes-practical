# Kubernetes Practical: Minikube, Pods, Deployments & Services

A beginner-friendly, step-by-step Kubernetes lab. The commands below are intended to run **inside your Linux VM in VirtualBox** (for example, Ubuntu), not in the Windows host terminal.

## 0. Understand the setup

- **Host machine:** your physical laptop/PC.
- **VirtualBox:** runs a virtual computer.
- **Linux VM:** the guest OS where you open the terminal and run the commands.
- **Minikube:** creates a local Kubernetes cluster.
- **kubectl:** sends commands and YAML manifests to the cluster.
- **Pod:** runs one or more containers.
- **Deployment:** maintains the requested number of Pod replicas.
- **Service:** gives a stable way to reach Pods over the network.

> Important: Creating a YAML file does not itself create a Kubernetes resource. `kubectl apply -f <file>` reads the file and asks the Kubernetes API server to create/update that resource.

## 1. Install kubectl and Minikube (Ubuntu/Linux VM)

Run these commands in the terminal **inside your Linux VM**, not on the host computer. These download the Linux AMD64 builds; if your VM uses ARM architecture, use the matching ARM64 downloads instead.

### Install kubectl

```bash
curl -LO https://dl.k8s.io/release/v1.30.0/bin/linux/amd64/kubectl
sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl
kubectl version --client
```

### Install Minikube

```bash
curl -LO https://storage.googleapis.com/minikube/releases/latest/minikube-linux-amd64
sudo install minikube-linux-amd64 /usr/local/bin/minikube
minikube version
```

### Start the cluster with Docker

The Docker driver requires Docker Engine to be installed and running inside the VM.

```bash
docker --version
sudo systemctl status docker
```

If Docker is installed but stopped, start and enable it:

```bash
sudo systemctl start docker
sudo systemctl enable docker
```

Start Minikube and verify the node:

```bash
minikube start --driver=docker
minikube status
kubectl get nodes
```

Expected result: Minikube should report its components as running, and `kubectl get nodes` should show the node in `Ready` status. The first start can take a few minutes while images are downloaded.

## 2. Check tools inside the VM

Open a terminal **inside the Linux VM**:

```bash
docker --version
minikube version
kubectl version --client
```

If a command is missing, install that tool before continuing. Minikube's Docker driver requires Docker Engine to be installed and running inside the VM.

## 2. Start Minikube

If Docker is installed and running inside the VM:

```bash
minikube start --driver=docker
```

If you already started Minikube successfully, do not start another cluster. Check it:

```bash
minikube status
kubectl get nodes
kubectl cluster-info
```

Expected: Minikube components should be running and the node should show `Ready`.

**VirtualBox note:** VirtualBox is hosting your Linux VM. It does not automatically mean Minikube should use the VirtualBox driver. Use the driver you successfully started with. Running another hypervisor inside a VM may require nested virtualization; Docker inside the guest is often the simpler lab setup.

## 3. Create the project folder

These commands create a folder inside your Linux VM:

```bash
mkdir -p ~/kubernetes-practical
cd ~/kubernetes-practical
mkdir -p manifests
pwd
```

The files in this repository are arranged like this:

```text
kubernetes-practical/
├── README.md
├── commands.sh
└── manifests/
    ├── pod.yaml
    ├── deployment.yaml
    └── service.yaml
```

If you cloned this repository, the files are already there. If you are following manually, create a file with Nano, for example:

```bash
nano manifests/pod.yaml
```

Paste the matching YAML from this repository, then save with **Ctrl+O**, press **Enter**, and exit with **Ctrl+X**.

## 4. Create a standalone Pod

Read `manifests/pod.yaml`. It defines one Pod named `my-pod` that runs the Nginx container image.

Apply it:

```bash
kubectl apply -f manifests/pod.yaml
kubectl get pods
kubectl describe pod my-pod
kubectl logs my-pod
```

Wait until the Pod status is `Running` and READY is `1/1`. The first image download can take a little time.

### Access the Pod

In a terminal, run:

```bash
kubectl port-forward pod/my-pod 8080:80
```

Keep this terminal open. In a browser **inside the VM**, open:

```text
http://127.0.0.1:8080
```

You should see the Nginx welcome page. Stop port-forwarding with **Ctrl+C**.

If you want to open it from the host computer instead, use the VM's network setup and firewall rules accordingly; VirtualBox NAT may require a port-forwarding rule. The simplest first test is the browser inside the VM.

## 5. Create a Deployment

A Deployment manages Pods for you. The manifest requests three replicas.

```bash
kubectl apply -f manifests/deployment.yaml
kubectl get deployments
kubectl get pods -l app=nginx
kubectl describe deployment nginx-deployment
```

Wait until READY shows `3/3`.

### What does replicas mean?

In `deployment.yaml`, `replicas: 3` tells Kubernetes to keep three matching Pods running. If one managed Pod is deleted, the Deployment's ReplicaSet creates a replacement.

## 6. Scale the Deployment

Change the number of replicas to five:

```bash
kubectl scale deployment nginx-deployment --replicas=5
kubectl get pods -l app=nginx
kubectl get deployment nginx-deployment
```

Scale back to three:

```bash
kubectl scale deployment nginx-deployment --replicas=3
```

## 7. Update and roll back the Deployment

Change the Nginx image to a pinned version:

```bash
kubectl set image deployment/nginx-deployment nginx=nginx:1.27
kubectl rollout status deployment/nginx-deployment
kubectl rollout history deployment/nginx-deployment
```

Undo the last rollout if needed:

```bash
kubectl rollout undo deployment/nginx-deployment
kubectl rollout status deployment/nginx-deployment
```

## 8. Create a Service

A Service provides a stable network endpoint for a group of Pods. This manifest creates a NodePort Service for the Deployment's Pods.

```bash
kubectl apply -f manifests/service.yaml
kubectl get services
kubectl describe service nginx-service
```

Ask Minikube for a URL:

```bash
minikube service nginx-service --url
```

Open the printed URL in a browser **inside the VM**. Keep the command/connection available while testing if your Minikube driver requires it.

Alternative: use port-forwarding without a NodePort URL:

```bash
kubectl port-forward service/nginx-service 8081:80
```

Then open `http://127.0.0.1:8081` in the VM browser. Stop with Ctrl+C.

## 9. Useful commands

| Command | What it does |
|---|---|
| `kubectl get nodes` | Lists cluster nodes |
| `kubectl get pods -A` | Lists Pods in all namespaces |
| `kubectl get pods -o wide` | Shows Pod IP and node |
| `kubectl get deployments` | Lists Deployments |
| `kubectl get services` | Lists Services |
| `kubectl describe pod my-pod` | Shows Pod details and events |
| `kubectl logs my-pod` | Shows container logs |
| `kubectl get all` | Shows common resources in the current namespace |
| `minikube dashboard` | Opens the Kubernetes dashboard |
| `minikube stop` | Stops the local cluster |
| `minikube start` | Starts the existing cluster again |

## 10. Troubleshooting

### Pod is Pending or ContainerCreating

```bash
kubectl describe pod my-pod
kubectl get events --sort-by=.metadata.creationTimestamp
```

Check the Events section. Image downloads may take time; also check VM internet connectivity and available disk/RAM.

### ImagePullBackOff or ErrImagePull

```bash
kubectl describe pod my-pod
```

Check the image name, VM internet access, and Docker/container runtime status.

### kubectl cannot connect to the server

```bash
minikube status
minikube start
kubectl config current-context
kubectl get nodes
```

### Port-forward says address/port is in use

Use another local port, for example:

```bash
kubectl port-forward pod/my-pod 8082:80
```

Then open `http://127.0.0.1:8082`.

## 11. Clean up

Delete the Service and Deployment:

```bash
kubectl delete -f manifests/service.yaml
kubectl delete -f manifests/deployment.yaml
```

Delete the standalone Pod:

```bash
kubectl delete -f manifests/pod.yaml
```

Stop Minikube (keeps the cluster so you can start it later):

```bash
minikube stop
```

Delete the whole Minikube cluster only if you want to remove it:

```bash
minikube delete
```

## 12. Clone this repository in your VM

To download the practical into your VM:

```bash
cd ~
git clone https://github.com/DeeptiBaghel-hub/kubernetes-practical.git
cd kubernetes-practical
```

Then follow the steps above. If Git is not installed:

```bash
sudo apt update
sudo apt install -y git
```

## Learning outcome

After completing this lab, you should be able to start/check Minikube, create a Pod from YAML, inspect it, access Nginx, create a Deployment, scale replicas, update/roll back an image, expose the Deployment through a Service, and clean up resources.
