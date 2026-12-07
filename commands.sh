#!/usr/bin/env bash
# Run these commands from the repository root, inside your Linux VM.
# This file is a command reference; execute commands individually as needed.

# Check cluster
minikube status
kubectl get nodes
kubectl cluster-info

# Apply manifests
kubectl apply -f manifests/pod.yaml
kubectl get pods
kubectl describe pod my-pod
kubectl logs my-pod

# Access standalone Pod (keep running; stop with Ctrl+C)
kubectl port-forward pod/my-pod 8080:80

# Deployment
kubectl apply -f manifests/deployment.yaml
kubectl get deployments
kubectl get pods -l app=nginx

# Scale
kubectl scale deployment nginx-deployment --replicas=5
kubectl get pods -l app=nginx
kubectl scale deployment nginx-deployment --replicas=3

# Update and rollback
kubectl set image deployment/nginx-deployment nginx=nginx:1.27
kubectl rollout status deployment/nginx-deployment
kubectl rollout history deployment/nginx-deployment
kubectl rollout undo deployment/nginx-deployment

# Service
kubectl apply -f manifests/service.yaml
kubectl get services
minikube service nginx-service --url
# Alternative:
kubectl port-forward service/nginx-service 8081:80

# Cleanup
kubectl delete -f manifests/service.yaml
kubectl delete -f manifests/deployment.yaml
kubectl delete -f manifests/pod.yaml
# Optional: stop or remove Minikube
minikube stop
# minikube delete
