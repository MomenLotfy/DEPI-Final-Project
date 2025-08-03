# To-Do App Deployment

![Automated Photo](automated.gif)


This repository contains the infrastructure and deployment setup for the **To-Do App**, a simple task management application. The project is built with a comprehensive DevOps pipeline using Terraform, Ansible, Jenkins, Kubernetes, and ArgoCD for infrastructure and continuous delivery.

## Table of Contents
- [Overview](#overview)
- [Infrastructure](#infrastructure)
  - [Terraform](#terraform)
  - [Ansible](#ansible)
  - [Kubernetes and Helm](#kubernetes-and-helm)
  - [ArgoCD](#argocd)
- [CI/CD Pipeline](#cicd-pipeline)
- [Running locally](#running-locally)
- [Getting Started](#getting-started)
- [Architecture](#architecture)
- [CI/CD Flow](#cicd-flow)
- [Security](#security)
- [Monitoring](#monitoring)

## Overview

This project automates the provisioning of infrastructure and the deployment of the **To-Do App**. The pipeline manages the entire lifecycle from infrastructure creation on AWS (using Terraform) to application deployment on Kubernetes using Helm and ArgoCD.

## Infrastructure

The infrastructure is provisioned and configured using several tools:

### Terraform
The AWS infrastructure is provisioned using Terraform. Resources include:
- VPC, Subnets, and Route Tables
- Security Groups
- EC2 instances for the application
- SSH key management

Terraform files:
- `ec2.tf`: Defines EC2 instance resources.
- `vpc.tf`: Manages the Virtual Private Cloud (VPC) and related networking resources.
- `sg.tf`: Sets up security groups.
- `terraform.tfvars`: Non-secret variable values.
- `variable.tf`: Defines variables for the Terraform configuration.

### Ansible
Once the EC2 instance is provisioned, Ansible is used to configure the instance, install necessary dependencies, and deploy the application.

- `ansible-playbook.yml`: entry point that imports the two playbooks below.
- `ansible/build.yml`: builds and pushes the image.
- `ansible/deploy.yml`: runs the container.

### Kubernetes and Helm
The application is deployed onto a Kubernetes cluster using Helm charts. The setup consists of:
- Helm charts to manage the Kubernetes deployments, services, and other resources.
  
Helm files:
- `k8s/helm/app`: Contains the Helm chart for the To-Do app.
  
### ArgoCD
ArgoCD is used for continuous delivery, managing application deployments on Kubernetes. It monitors changes in the Git repository and updates the application accordingly.

- `k8s/helm/ArgoCD`: Contains the ArgoCD configurations for automated deployments.

## CI/CD Pipeline

### Jenkins
The `Jenkinsfile` is a validation-only pipeline. It does not create infrastructure or deploy anything.
1. Checkout.
2. Terraform init (no backend) and validate.
3. Helm lint and template.
4. Ansible syntax check.

The Jenkins agent needs Terraform, Helm, Ansible and the `community.docker` collection.

## Running locally

```bash
ansible-galaxy collection install -r ansible/requirements.yml
terraform -chdir=terraform plan -var "allowed_ssh_cidr=YOUR.IP.ADDRESS/32"
ansible-playbook -i inventory.ini ansible-playbook.yml -e build_number=1
```

## Getting Started

### Prerequisites
- AWS account for infrastructure provisioning
- Jenkins for the CI/CD pipeline
- Docker for containerization
- Terraform and Ansible installed locally
- Kubernetes cluster (can be managed locally with minikube or on a cloud provider)

## Credits

DEPI graduation project by Moamen Lotfy. Application code: https://github.com/MomenLotfy/To-Do-List

## Architecture

```mermaid
flowchart TD
    A[Jenkins Pipeline] -->|validate| B[Terraform]
    A -->|validate| C[Helm]
    A -->|validate| D[Ansible]
    B -->|provision| E[AWS VPC + EC2]
    D -->|build + push| F[Docker Hub]
    D -->|deploy| G[EC2 Docker Container]
    C -->|sync| H[Argo CD]
    H -->|deploy| I[Kubernetes]
    I -->|pull| F
```

## CI/CD Flow

```mermaid
flowchart LR
    S[Checkout] --> T[Terraform Validate]
    T --> H[Helm Lint + Template]
    H --> A[Ansible Syntax Check]
```


## Security

### Docker credentials

Docker Hub credentials are read from environment variables (`DOCKER_USERNAME`, `DOCKER_PASSWORD`) by Ansible.

To avoid storing them in plaintext in `~/.docker/config.json`, configure a credential helper:

```bash
# Option 1: use the OS keychain (recommended on desktop)
docker-credential-pass init

# Option 2: use a local file-based helper
sudo apt-get install -y docker-credential-helpers
mkdir -p ~/.docker
cat > ~/.docker/config.json <<'DOCKERCONFIG'
{
  "credsStore": "pass"
}
DOCKERCONFIG
```

## Monitoring

The project currently exposes no metrics or logs by default.
The following additions are planned for a future iteration:

- **Prometheus** for metrics scraping (node_exporter on EC2, kube-state-metrics in Kubernetes)
- **Grafana** dashboards for resource usage and application health
- **CloudWatch Logs** for EC2 (IAM policy is already attached)
- **Alerting** for high CPU, disk usage, and unhealthy pods

These components are intentionally omitted from the current configuration to keep the
repository focused on the core DevOps workflow. They will be added as a separate
stack once the base deployment is verified.
