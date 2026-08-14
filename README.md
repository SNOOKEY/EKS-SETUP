# Enterprise AWS EKS Infrastructure & CI/CD Pipeline Setup

[![Terraform](https://img.shields.io/badge/Terraform-1.5%2B-623CE4?logo=terraform&logoColor=white)](https://www.terraform.io/)
[![AWS EKS](https://img.shields.io/badge/AWS-EKS-FF9900?logo=amazon-aws&logoColor=white)](https://aws.amazon.com/eks/)
[![Jenkins](https://img.shields.io/badge/Jenkins-CI%2FCD-D24939?logo=jenkins&logoColor=white)](https://www.jenkins.io/)
[![Kubernetes](https://img.shields.io/badge/Kubernetes-1.29-326CE5?logo=kubernetes&logoColor=white)](https://kubernetes.io/)
[![Docker](https://img.shields.io/badge/Docker-Containerized-2496ED?logo=docker&logoColor=white)](https://www.docker.io/)
[![SonarQube](https://img.shields.io/badge/SonarQube-LTS-4E9BCD?logo=sonarqube&logoColor=white)](https://www.sonarqube.org/)
[![Trivy](https://img.shields.io/badge/Trivy-Security--Scanner-1904DA?logo=aquasecurity&logoColor=white)](https://trivy.dev/)

An automated, enterprise-grade Infrastructure-as-Code (IaC) and CI/CD solution to provision a **Jenkins Build Server** on AWS EC2, provision an **AWS EKS Cluster** using Terraform, and automate application deployments to Kubernetes.

---

## 📐 Architecture Overview

![AWS EKS & Jenkins CI/CD Architecture](docs/images/eks_architecture.jpg)

### Colorful Pipeline & Component Flow

```mermaid
flowchart TD
    %% Custom Styling
    classDef gitStyle fill:#1e1e2e,stroke:#f5c2e7,stroke-width:2px,color:#cdd6f4;
    classDef jenkinsStyle fill:#2e1f47,stroke:#cba6f7,stroke-width:2px,color:#f5e0dc;
    classDef eksStyle fill:#112638,stroke:#89dceb,stroke-width:2px,color:#b4befe;
    classDef nodeStyle fill:#1e2030,stroke:#89b4fa,stroke-width:2px,color:#cdd6f4;
    classDef netStyle fill:#2d1b2e,stroke:#f38ba8,stroke-width:2px,color:#f5e0dc;
    classDef s3Style fill:#362712,stroke:#fab387,stroke-width:2px,color:#f9e2af;

    subgraph AWS_Cloud ["☁️ AWS Cloud Infrastructure"]
        subgraph Management_VPC ["⚙️ Jenkins Management VPC (10.0.0.0/16)"]
            EC2["🚀 Jenkins Build Server (EC2)"]:::jenkinsStyle
            Docker["🐳 Docker Runtime"]:::jenkinsStyle
            Sonar["🔍 SonarQube Server (:9000)"]:::jenkinsStyle
            EC2 --> Docker
            Docker --> Sonar
        end

        subgraph EKS_VPC ["☸️ EKS Production VPC (10.0.0.0/16)"]
            subgraph Public_Subnets ["🌐 Public Subnets"]
                NAT["🔄 NAT Gateway"]:::netStyle
                ALB["⚖️ AWS Load Balancer"]:::netStyle
            end

            subgraph Private_Subnets ["🔒 Private Subnets"]
                EKS["⚡ AWS EKS Cluster v1.29"]:::eksStyle
                Nodes["🖥️ EKS Managed Spot Nodes"]:::nodeStyle
                Pod["📦 Nginx Application Pods"]:::nodeStyle
                EKS --> Nodes
                Nodes --> Pod
            end
        end

        S3["🗄️ AWS S3 Encrypted Remote State"]:::s3Style
    end

    User(["🧑‍💻 DevOps Engineer / User"]):::gitStyle -->|1. Git Push| GitHub[("🐙 GitHub Repository")]:::gitStyle
    GitHub -->|2. Webhook Trigger| EC2
    EC2 -->|3. Terraform Provision| EKS
    EC2 -->|4. kubectl Apply| Pod
    ALB -->|5. HTTP/HTTPS Traffic| Pod
    EC2 -.->|State Locks| S3
    EKS -.->|State Locks| S3
```

---

## 🛠️ Repository Structure

```
EKS-SETUP/
├── .gitignore                      # Git exclusion rules for secrets and state
├── Jenkinsfile                     # Automated CI/CD pipeline definition
├── README.md                       # Main documentation hub with architecture graphics
├── docs/
│   └── images/
│       └── eks_architecture.jpg    # Colorful architecture diagram graphic
├── jenkins-server/                 # Jenkins Build Host IaC
│   ├── README.md                   # Dedicated Jenkins server documentation
│   ├── scripts/
│   │   └── install_build_tools.sh  # Automated setup script (Java 21, Docker, Sonar, Trivy, etc.)
│   └── tf-aws-ec2/                 # Terraform configuration for EC2 build server
│       ├── backend.tf
│       ├── data.tf
│       ├── main.tf
│       ├── outputs.tf
│       ├── provider.tf
│       ├── variables.tf
│       └── variables/
│           └── dev.tfvars.example  # Template variables file
├── tf-aws-eks/                     # EKS Cluster & Networking IaC
│   ├── README.md                   # Dedicated EKS infrastructure documentation
│   ├── backend.tf
│   ├── data.tf
│   ├── eks.tf
│   ├── provider.tf
│   ├── variables.tf
│   ├── vpc.tf
│   └── variables/
│       └── dev.tfvars.example      # Template variables file
└── manifest/                       # Kubernetes Manifests
    ├── README.md                   # Kubernetes manifest documentation
    ├── deployment.yml              # Nginx Deployment specification
    └── service.yml                 # LoadBalancer Service specification
```

---

## 🔒 Security & Credential Protection Best Practices

> [!IMPORTANT]
> **Never commit plain-text credentials, passwords, or AWS Account IDs to public version control.**

This repository follows strict security guardrails to protect your infrastructure:

1. **Ignored Sensitive Files**: All `*.tfvars`, `*.tfstate`, `*.pem`, `*.key`, and `.env` files are ignored via [`.gitignore`](file:///.gitignore).
2. **Template Variable Files**: Standardized `*.tfvars.example` files are provided. Copy them to `dev.tfvars` locally and populate them with your parameters.
3. **Jenkins Credential Store**: AWS Access Keys (`AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`) are fetched dynamically from Jenkins Credentials store at runtime.
4. **Remote State Encryption**: S3 backends store Terraform state files securely with server-side encryption enabled.

---

## 📋 Prerequisites

Before deploying the infrastructure, ensure you have:

* **AWS Account**: An active AWS account with Administrator privileges.
* **AWS CLI v2**: Installed and configured locally (`aws configure`).
* **Terraform v1.5+**: Installed on your local machine.
* **kubectl v1.23+**: Installed for Kubernetes cluster management.
* **S3 Bucket for State**: An S3 bucket created for Terraform state storage (e.g., `your-terraform-state-bucket`).

---

## 🚀 Step-by-Step Deployment Guide

### Step 1: Provision the Jenkins Build Host

1. Navigate to the Jenkins server directory:
   ```bash
   cd jenkins-server/tf-aws-ec2
   ```

2. Create your `dev.tfvars` from the provided example template:
   ```bash
   cp variables/dev.tfvars.example variables/dev.tfvars
   ```
   Edit `variables/dev.tfvars` and set your `aws_account_id` and `backend_jenkins_bucket`.

3. Update [`backend.tf`](file:///jenkins-server/tf-aws-ec2/backend.tf) with your S3 bucket name:
   ```hcl
   terraform {
     backend "s3" {
       bucket = "your-terraform-state-bucket"
       key    = "jenkins/terraform.tfstate"
       region = "eu-north-1"
     }
   }
   ```

4. Initialize and apply the Terraform configuration:
   ```bash
   terraform init
   terraform plan -var-file=variables/dev.tfvars
   terraform apply -var-file=variables/dev.tfvars -auto-approve
   ```

5. Retrieve the Public IP of your Jenkins Server from outputs:
   ```bash
   terraform output ec2_instance_ip
   ```

6. Access the provisioned tools in your browser:
   * **Jenkins Dashboard**: `http://<EC2_PUBLIC_IP>:8080`
   * **SonarQube Dashboard**: `http://<EC2_PUBLIC_IP>:9000`

---

### Step 2: Configure Jenkins CI/CD Pipeline

1. Log in to Jenkins (`http://<EC2_PUBLIC_IP>:8080`) and obtain the initial admin password:
   ```bash
   sudo cat /var/lib/jenkins/secrets/initialAdminPassword
   ```
2. Install recommended plugins:
   * **Git Plugin**
   * **Pipeline Plugin**
   * **AWS Credentials Plugin**
   * **SonarQube Scanner Plugin**
3. Configure AWS Credentials in Jenkins:
   * Navigate to **Jenkins -> Manage Jenkins -> Credentials -> System -> Global credentials**.
   * Add **Kind**: `Secret text` or `AWS Credentials`.
   * Create `AWS_ACCESS_KEY_ID` and `AWS_SECRET_ACCESS_KEY`.
4. Create a new Pipeline Job:
   * Name: `EKS-Cluster-CI-CD`
   * Definition: `Pipeline script from SCM`
   * SCM: `Git`
   * Repository URL: `https://github.com/SNOOKEY/EKS-SETUP.git`
   * Branch Specifier: `*/main`
   * Script Path: `Jenkinsfile`

---

### Step 3: Provision EKS Cluster via Pipeline or CLI

#### Option A: Via Jenkins Pipeline
Trigger the Jenkins pipeline job. The pipeline runs the following stages:
1. **Checkout SCM**: Clones the repo automatically.
2. **Initializing Terraform**: Runs `terraform init` inside `tf-aws-eks/`.
3. **Validating Terraform**: Validates configuration syntax.
4. **Terraform Plan**: Generates execution plan with approval prompt.
5. **Creating/Destroying EKS Cluster**: Applies changes (`apply` or `destroy` based on `$action`).
6. **Deploying Nginx Application**: Updates `kubeconfig` and deploys manifests to Kubernetes.

#### Option B: Via Local CLI
1. Navigate to `tf-aws-eks/`:
   ```bash
   cd tf-aws-eks
   ```
2. Create your `dev.tfvars`:
   ```bash
   cp variables/dev.tfvars.example variables/dev.tfvars
   ```
3. Initialize and apply Terraform:
   ```bash
   terraform init
   terraform plan -var-file=variables/dev.tfvars
   terraform apply -var-file=variables/dev.tfvars -auto-approve
   ```

---

### Step 4: Verify Kubernetes Deployment

1. Update your local kubeconfig to connect to the new cluster:
   ```bash
   aws eks update-kubeconfig --name my-eks-cluster --region us-east-1
   ```
2. Check node status:
   ```bash
   kubectl get nodes
   ```
3. Verify deployed resources in the `eks-nginx-app` namespace:
   ```bash
   kubectl get pods -n eks-nginx-app
   kubectl get svc -n eks-nginx-app
   ```
4. Access your application using the LoadBalancer External IP generated by AWS.

---

## 🧹 Infrastructure Cleanup / Teardown

To avoid ongoing AWS charges, destroy the created resources in order:

1. **Destroy Application & EKS Cluster**:
   ```bash
   cd tf-aws-eks
   terraform destroy -var-file=variables/dev.tfvars -auto-approve
   ```

2. **Destroy Jenkins EC2 Instance**:
   ```bash
   cd ../jenkins-server/tf-aws-ec2
   terraform destroy -var-file=variables/dev.tfvars -auto-approve
   ```

---

## 📄 License & Maintainers

Maintained by **SNOOKEY / DevOps Engineering Team**. Distributed under the MIT License.