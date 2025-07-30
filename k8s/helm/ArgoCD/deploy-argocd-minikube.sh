#!/bin/bash
# Install Argo CD on Minikube and expose its UI
set -euo pipefail

# Pinned for reproducible installs; override with ARGOCD_VERSION=vX.Y.Z
ARGOCD_VERSION="${ARGOCD_VERSION:-v3.5.10}"

# Create the namespace only if it does not exist
kubectl create ns argocd --dry-run=client -o yaml | kubectl apply -f -

# Server-side apply avoids the annotation size limit on large CRDs
kubectl apply -n argocd --server-side --force-conflicts -f https://raw.githubusercontent.com/argoproj/argo-cd/${ARGOCD_VERSION}/manifests/install.yaml

# Wait for the server instead of sleeping a fixed time
kubectl wait --for=condition=Available deployment/argocd-server -n argocd --timeout=300s

# Expose the UI through a NodePort
kubectl patch svc argocd-server -n argocd -p '{"spec": {"type": "NodePort"}}'
minikube service -n argocd argocd-server --url

# Do not print the admin password into CI logs
echo "Get the password: kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d"
