# Wisecow – End-to-End DevOps CI/CD Project on AWS EKS

![AWS](https://img.shields.io/badge/AWS-EKS-FF9900?logo=amazonaws&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-Containerization-2496ED?logo=docker&logoColor=white)
![Kubernetes](https://img.shields.io/badge/Kubernetes-Orchestration-326CE5?logo=kubernetes&logoColor=white)
![GitHub Actions](https://img.shields.io/badge/GitHub%20Actions-CI%2FCD-2088FF?logo=githubactions&logoColor=white)
![Nginx](https://img.shields.io/badge/Nginx-Reverse%20Proxy-009639?logo=nginx&logoColor=white)
![HTTPS](https://img.shields.io/badge/HTTPS-TLS%20Enabled-success)

**Repository:** https://github.com/himanshudhkd/wisecow-devops  
**Docker Hub:** https://hub.docker.com/r/himanshudhkd/wisecow

---

## 1. Project Overview

This project demonstrates the end-to-end implementation of a DevOps CI/CD pipeline by containerizing the Wisecow application, deploying it to Amazon Elastic Kubernetes Service (EKS), and automating application updates using GitHub Actions.

The application is packaged into a Docker image, pushed to Docker Hub, and deployed on an AWS EKS cluster using Kubernetes manifests.

An Nginx reverse proxy handles incoming HTTP and HTTPS traffic and forwards requests to the Wisecow application. TLS is configured to provide encrypted communication.

GitHub Actions automates the build, image publishing, and Kubernetes deployment process. AWS authentication is configured using OpenID Connect (OIDC), avoiding the need to store long-lived AWS access keys in GitHub.

### Project objectives

- Containerize the Wisecow application using Docker.
- Build and publish Docker images to Docker Hub.
- Create and manage an Amazon EKS Kubernetes cluster.
- Deploy the application using Kubernetes Deployments and Services.
- Configure Nginx as a reverse proxy.
- Enable HTTPS using TLS certificates.
- Automate CI/CD using GitHub Actions.
- Integrate GitHub Actions with AWS through OIDC.
- Implement automatic rolling updates on Kubernetes.

---

## 2. Architecture

The project follows this deployment architecture:

```text
                 DEVELOPER
                     |
                     |
                Git Push
                     |
                     v
              GITHUB REPOSITORY
                     |
                     v
              GITHUB ACTIONS
                     |
             +-------+-------+
             |               |
             v               v
        Docker Build     AWS OIDC
             |               |
             v               v
        Docker Hub       AWS IAM Role
             |               |
             |               v
             |          Amazon EKS
             |               |
             +---------------+
                     |
                     v
             Kubernetes Deployment
                     |
              +------+------+
              |             |
              v             v
         Wisecow Pods    Nginx Pods
              ^             |
              |             |
         Backend Service    |
              ^             |
              +-------------+
                     |
                     |
              AWS LoadBalancer
                     |
                     v
               HTTPS / TLS
                     |
                     v
                  USER
```

### Application request flow

1. A user accesses the application through the AWS LoadBalancer endpoint.
2. The LoadBalancer forwards incoming traffic to the Nginx Kubernetes Service.
3. Nginx redirects HTTP traffic to HTTPS.
4. Nginx terminates TLS and forwards application requests to the internal Wisecow backend Service.
5. The Wisecow application processes the request and generates a fortune message using `fortune` and `cowsay`.
6. The response is returned to the user through Nginx.

---

## 3. Technologies Used

| Technology | Purpose |
|---|---|
| AWS EC2 | Kubernetes worker nodes |
| Amazon EKS | Managed Kubernetes control plane |
| Docker | Application containerization |
| Docker Hub | Container image registry |
| Kubernetes | Application orchestration |
| Nginx | Reverse proxy and TLS termination |
| GitHub | Source code management |
| GitHub Actions | CI/CD automation |
| AWS IAM | Identity and access management |
| AWS OIDC | Secure GitHub-to-AWS authentication |
| TLS/SSL | Encrypted HTTPS communication |
| PowerShell | Local administration and deployment commands |

---

## 4. Project Repository Structure

```text
wisecow-devops/
│
├── .github/
│   └── workflows/
│       └── deploy.yml
│
├── k8s/
│   ├── deployment.yaml
│   ├── backend-service.yaml
│   ├── service.yaml
│   ├── nginx-deployment.yaml
│   └── nginx-config.yaml
│
├── .gitignore
├── Dockerfile
├── eksctl-cluster.yaml
├── wisecow.sh
└── README.md
```

**Note:** The GitHub Actions workflow filename shown above is an example. The actual workflow is stored in `.github/workflows/` in the repository.

### Important files

| File | Description |
|---|---|
| `Dockerfile` | Builds the Wisecow Docker image |
| `wisecow.sh` | Application startup script |
| `eksctl-cluster.yaml` | EKS cluster configuration |
| `deployment.yaml` | Wisecow Kubernetes Deployment |
| `backend-service.yaml` | Internal application Service |
| `nginx-deployment.yaml` | Nginx Deployment |
| `nginx-config.yaml` | Nginx reverse proxy and TLS configuration |
| `service.yaml` | External LoadBalancer Service |
| `deploy.yml` | GitHub Actions CI/CD workflow |

---

## 5. Docker Implementation

The Wisecow application is packaged using Docker.

The Docker image uses Ubuntu 24.04 as its base image and installs the required Linux packages.

### Dockerfile

```dockerfile
FROM ubuntu:24.04

RUN apt-get update && apt-get install -y --no-install-recommends \
    fortune-mod \
    fortunes-min \
    cowsay \
    netcat-openbsd \
    && rm -rf /var/lib/apt/lists/*

ENV PATH="/usr/games:${PATH}"

WORKDIR /app

COPY wisecow.sh .

RUN chmod +x wisecow.sh

EXPOSE 4499

CMD ["./wisecow.sh"]
```

### Build Docker image

```bash
docker build -t himanshudhkd/wisecow:1.0 .
```

### Run container locally

```bash
docker run -d -p 4499:4499 --name wisecow himanshudhkd/wisecow:1.0
```

### Test application

```bash
curl http://localhost:4499
```

### Push image to Docker Hub

```bash
docker login

docker push himanshudhkd/wisecow:1.0
```

**Docker Hub image:** `himanshudhkd/wisecow`

---

## 6. AWS EKS Cluster Configuration

The application is deployed on Amazon Elastic Kubernetes Service.

### Cluster details

| Configuration | Value |
|---|---|
| Cluster name | `wisecow-eks-cluster` |
| AWS Region | `us-east-1` |
| Kubernetes version | `1.37` |
| Node group | `wisecow-ng` |
| Instance type | `t3.small` |
| Worker nodes | 2 |
| Networking | AWS VPC |

### Create EKS cluster

The cluster was created using `eksctl`.

Example command:

```bash
eksctl create cluster \
  --name wisecow-eks-cluster \
  --region us-east-1 \
  --node-type t3.small \
  --nodes 2
```

### Configure kubectl

```bash
aws eks update-kubeconfig \
  --region us-east-1 \
  --name wisecow-eks-cluster
```

### Verify cluster

```bash
kubectl get nodes
```

Expected result: Both worker nodes should show `Ready`.

---

## 7. Kubernetes Deployment

The application is deployed using Kubernetes Deployments and Services.

### Wisecow Deployment

The deployment runs two application replicas to improve availability.

Important configurations:

- Two replicas.
- Docker image from Docker Hub.
- Container port: `4499`.
- CPU and memory requests and limits.
- Image pull policy: `Always`.

Apply the manifests:

```bash
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/backend-service.yaml
```

### Nginx Deployment

Nginx is deployed separately from the Wisecow application.

Its responsibilities include:

- Receiving incoming web traffic.
- Redirecting HTTP to HTTPS.
- Terminating TLS connections.
- Forwarding requests to the internal Wisecow Service.

Apply:

```bash
kubectl apply -f k8s/nginx-config.yaml
kubectl apply -f k8s/nginx-deployment.yaml
```

### External Kubernetes Service

The external Service uses AWS LoadBalancer integration.

It exposes:

| Protocol | Service port |
|---|---:|
| HTTP | 80 |
| HTTPS | 443 |

Apply:

```bash
kubectl apply -f k8s/service.yaml
```

### Verify resources

```bash
kubectl get deployments
kubectl get pods -o wide
kubectl get services
```

---

## 8. HTTPS and TLS Configuration

HTTPS is implemented using Nginx and a Kubernetes TLS Secret.

The TLS certificate and private key are stored in Kubernetes as a Secret named:

```text
wisecow-tls
```

Create the Secret:

```bash
kubectl create secret tls wisecow-tls \
  --cert=./tls-clean.crt \
  --key=./tls-clean.key
```

Nginx uses the mounted certificate and private key to terminate HTTPS connections.

### Nginx configuration

The configuration provides:

- HTTP-to-HTTPS redirection.
- HTTPS listener on port 443.
- TLS certificate configuration.
- Reverse proxy to `wisecow-backend`.

**Security note:** The current project uses a self-signed certificate for `wisecow.local`. HTTPS traffic is encrypted, but browsers will display a trust warning. A production deployment should use a trusted certificate and a properly configured domain name.

Never commit TLS private keys, PFX files, passwords, or certificate secrets to GitHub.

---

## 9. GitHub Actions CI/CD Pipeline

The project uses GitHub Actions to automate application deployment.

The workflow is triggered whenever code is pushed to the `main` branch. It can also be triggered manually using `workflow_dispatch`.

### Pipeline stages

**Stage 1 – Checkout repository**

Downloads the latest source code from GitHub.

**Stage 2 – Docker Buildx setup**

Prepares the Docker build environment.

**Stage 3 – Docker Hub authentication**

Authenticates using GitHub Actions repository secrets.

**Stage 4 – Build and push image**

Builds the Docker image and pushes two tags:

- `latest`
- Git commit SHA

**Stage 5 – AWS authentication**

Uses GitHub OIDC to assume an AWS IAM role without storing permanent AWS access keys.

**Stage 6 – Configure kubectl**

Updates the Kubernetes configuration to connect to the EKS cluster.

**Stage 7 – Update application**

Updates the Wisecow Deployment to use the newly built Docker image.

**Stage 8 – Verify rollout**

Checks whether the Kubernetes rolling update completes successfully.

### GitHub Actions workflow

The workflow is stored under:

```text
.github/workflows/deploy.yml
```

The pipeline uses the following GitHub Actions:

| Action | Purpose |
|---|---|
| `actions/checkout` | Checkout source code |
| `docker/setup-buildx-action` | Configure Docker Buildx |
| `docker/login-action` | Authenticate to Docker Hub |
| `docker/build-push-action` | Build and push image |
| `aws-actions/configure-aws-credentials` | Authenticate with AWS using OIDC |
| `actions/github-script` | Inspect GitHub OIDC claims during debugging |

---

## 10. AWS OIDC Authentication

A key security feature of this project is the use of OpenID Connect.

Instead of storing AWS access keys and secret keys in GitHub, GitHub Actions obtains an OIDC identity token and uses AWS Security Token Service (STS) to assume an IAM role.

### Authentication flow

```text
GitHub Actions
      |
      v
GitHub OIDC Token
      |
      v
AWS IAM OIDC Provider
      |
      v
IAM Trust Policy Validation
      |
      v
STS AssumeRoleWithWebIdentity
      |
      v
Temporary AWS Credentials
      |
      v
Amazon EKS
```

### IAM configuration

IAM role:

```text
GitHubActions-Wisecow-EKS-Deploy
```

The role trust policy restricts access to the intended GitHub repository and main branch using GitHub's OIDC subject claims.

The role has permission to describe the EKS cluster.

Kubernetes authorization is separately configured through an EKS Access Entry, associated with:

```text
AmazonEKSEditPolicy
```

The access scope is restricted to the `default` namespace.

This separation is important: IAM authentication establishes the AWS identity, while EKS access policies authorize Kubernetes operations.

---

## 11. GitHub Actions Secrets and Variables

The workflow requires the following repository configuration.

Navigate to:

`GitHub Repository → Settings → Secrets and variables → Actions`

### Repository secrets

| Name | Purpose |
|---|---|
| `DOCKERHUB_USERNAME` | Docker Hub username |
| `DOCKERHUB_TOKEN` | Docker Hub access token |

### Repository variables

| Name | Value |
|---|---|
| `AWS_ROLE_ARN` | `arn:aws:iam::666861118314:role/GitHubActions-Wisecow-EKS-Deploy` |
| `AWS_REGION` | `us-east-1` |
| `EKS_CLUSTER_NAME` | `wisecow-eks-cluster` |

Do not publish access tokens, private keys, or sensitive credentials in source code or documentation.

---

## 12. Deployment Verification

After a successful GitHub Actions run, verify the Kubernetes deployment.

### Check deployments

```bash
kubectl get deployments
```

### Check pods

```bash
kubectl get pods -o wide
```

### Check Services

```bash
kubectl get services
```

### Verify deployed Docker image

```bash
kubectl get deployment wisecow \
  -o jsonpath='{.spec.template.spec.containers[0].image}'
```

The successful deployment used this image:

```text
himanshudhkd/wisecow:7c88058c8b4425a8ce8e6e896914b93296954fac
```

This demonstrates that the Kubernetes deployment was updated with the image associated with the Git commit.

### Verify rollout

```bash
kubectl rollout status deployment/wisecow
```

### Test application

Use the HTTPS LoadBalancer endpoint:

```text
https://a3a3f7bfd5d9642b98196842c080b941-1737549976.us-east-1.elb.amazonaws.com
```

The application should return a generated fortune/cowsay response.

---

## 13. Troubleshooting

| Issue | Possible solution |
|---|---|
| Docker build fails | Verify Dockerfile and application dependencies |
| Image pull error | Check Docker Hub image name and availability |
| Pods not ready | Inspect `kubectl describe pod` and container logs |
| LoadBalancer pending | Check AWS LoadBalancer provisioning and subnet configuration |
| HTTP/HTTPS not working | Verify Service ports, Nginx configuration and TLS Secret |
| OIDC authentication fails | Check IAM OIDC provider, role trust policy, token audience and subject |
| kubectl authorization error | Verify the IAM role's EKS Access Entry and namespace access policy |
| Deployment rollout fails | Check image tag, pod events and application logs |

Useful debugging commands:

```bash
kubectl describe deployment wisecow

kubectl describe pods

kubectl logs deployment/wisecow

kubectl logs deployment/wisecow-nginx

kubectl get events --sort-by=.metadata.creationTimestamp
```

---

## 14. Cleanup and Cost Management

AWS resources such as EKS clusters, EC2 worker nodes, LoadBalancers, and related infrastructure can generate charges.

When the project demonstration is complete, delete the LoadBalancer Service first:

```bash
kubectl delete service wisecow-service
```

Wait for the AWS LoadBalancer to be removed, then delete the EKS cluster:

```bash
eksctl delete cluster \
  --name wisecow-eks-cluster \
  --region us-east-1
```

Check AWS resources afterward to ensure that no unwanted billable resources remain.

**Important:** Cluster deletion removes the Kubernetes environment. Back up any resources you need before cleanup.

---

## 15. Skills Demonstrated

Through this project, I gained practical experience with:

- Linux application containerization.
- Docker image creation and publishing.
- AWS infrastructure and EKS cluster management.
- Kubernetes Deployments, Services, Secrets and ConfigMaps.
- Nginx reverse proxy configuration.
- TLS and HTTPS setup.
- GitHub Actions CI/CD automation.
- AWS IAM roles and OIDC integration.
- Secure cloud authentication.
- Automated Kubernetes rolling deployments.
- Application troubleshooting and deployment verification.

---

## 16. Future Improvements

The project can be enhanced further by implementing:

- AWS Certificate Manager with a custom domain.
- AWS Application Load Balancer with AWS Load Balancer Controller.
- Route 53 DNS integration.
- Prometheus and Grafana monitoring.
- Centralized logging using CloudWatch.
- Terraform-based infrastructure provisioning.
- Image vulnerability scanning.
- Kubernetes autoscaling using HPA.
- Separate development, staging, and production environments.
- Deployment rollback and release strategies.

---

## 17. Conclusion

This project demonstrates a complete DevOps workflow, starting from source code management and Docker containerization to automated deployment on Amazon EKS.

By integrating Docker, Kubernetes, AWS, GitHub Actions, Nginx, TLS, and OIDC, the project demonstrates how application delivery can be automated while maintaining a separation between source code, container images, cloud infrastructure, and deployment permissions.

The implementation provides practical exposure to container orchestration, cloud-native deployment, CI/CD automation, and secure AWS authentication.

**Project Repository:** https://github.com/himanshudhkd/wisecow-devops

**Docker Hub Repository:** https://hub.docker.com/r/himanshudhkd/wisecow
