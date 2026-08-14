# Jenkins Build Server Infrastructure & Tooling Setup

This component provisions an AWS EC2 instance pre-configured to host **Jenkins CI/CD**, **SonarQube**, **Docker**, **AWS CLI**, **Terraform**, **kubectl**, **Trivy**, and **Helm**.

---

## 🏗️ Infrastructure Architecture

* **Cloud Provider**: Amazon Web Services (AWS)
* **Compute Instance**: EC2 Instance (`m7i-flex.large` / `t3.medium`)
* **Operating System**: Amazon Linux 2
* **Storage**: 30 GB `gp3` EBS Root Volume
* **Networking**: Dedicated VPC with Public Subnet and Elastic IP mapping
* **Security Group Rules**:
  * `22` (SSH): Remote shell access
  * `80` (HTTP) & `443` (HTTPS): Web access
  * `8080` (Jenkins): Jenkins Web GUI
  * `9000` (SonarQube): Code Quality & Security Inspection GUI

---

## 📦 Installed Automated Tools (`install_build_tools.sh`)

Upon initialization, the instance executes [`install_build_tools.sh`](file:///jenkins-server/scripts/install_build_tools.sh) via EC2 `user_data` to install:

| Tool | Version / Details | Purpose |
| :--- | :--- | :--- |
| **Java** | Amazon Corretto 21 | Runtime environment required by Jenkins |
| **Jenkins** | LTS Release | Core CI/CD automation server |
| **Docker Engine** | Latest Community Edition | Containerization runtime |
| **SonarQube** | `sonarqube:lts-community` | Code quality analysis (runs on container port 9000) |
| **AWS CLI** | v2 | AWS service authentication & management |
| **Terraform** | HashiCorp v1.5+ | Infrastructure as Code provisioning |
| **kubectl** | v1.23+ | Kubernetes cluster management CLI |
| **Trivy** | Aqua Security | Container image and filesystem security vulnerability scanner |
| **Helm** | Helm v3 | Package manager for Kubernetes applications |

---

## 🔒 Configuration & Variables

> [!WARNING]
> Do not commit sensitive credentials or real account numbers in `.tfvars` files.

### Required Variables (`variables.tf`)

* `aws_region`: Target AWS deployment region (e.g., `eu-north-1`).
* `aws_account_id`: Your 12-digit AWS Account ID.
* `backend_jenkins_bucket`: S3 bucket name for state file storage.
* `vpc_name` & `vpc_cidr`: Networking configuration.
* `instance_type`: EC2 instance class size.

### Environment Setup

1. Copy the example variable file:
   ```bash
   cp variables/dev.tfvars.example variables/dev.tfvars
   ```
2. Edit `variables/dev.tfvars` with your AWS details.
3. Configure your S3 backend bucket in [`backend.tf`](file:///jenkins-server/tf-aws-ec2/backend.tf).

---

## 🚀 Execution Instructions

```bash
# 1. Navigate to directory
cd jenkins-server/tf-aws-ec2

# 2. Initialize Terraform modules & backend
terraform init

# 3. Validate configuration
terraform validate

# 4. Preview resource provisioning
terraform plan -var-file=variables/dev.tfvars

# 5. Provision the EC2 Jenkins host
terraform apply -var-file=variables/dev.tfvars -auto-approve
```

---

## 🔑 Post-Installation Verification

1. **Jenkins Initial Admin Password**:
   SSH into the instance and run:
   ```bash
   sudo cat /var/lib/jenkins/secrets/initialAdminPassword
   ```
2. **Access Dashboards**:
   * Jenkins: `http://<EC2_PUBLIC_IP>:8080`
   * SonarQube: `http://<EC2_PUBLIC_IP>:9000` (Default credentials: `admin` / `admin`)
