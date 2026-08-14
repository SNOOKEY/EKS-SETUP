# AWS EKS Cluster & VPC Infrastructure (Terraform)

This module provisions a production-grade **AWS Elastic Kubernetes Service (EKS)** cluster along with its supporting **Virtual Private Cloud (VPC)** networking infrastructure using official HashiCorp AWS modules.

---

## 🏗️ Architecture Breakdown

```
        ┌─────────────────────────────────────────────────────────────┐
        │                      AWS VPC (10.0.0.0/16)                   │
        │                                                             │
        │   Public Subnets (10.0.1.0/24, 10.0.2.0/24)                │
        │   ├── Internet Gateway                                      │
        │   └── NAT Gateway (Single NAT for cost optimization)        │
        │                                                             │
        │   Private Subnets (10.0.10.0/24, 10.0.20.0/24)              │
        │   └── AWS EKS Cluster v1.29                                 │
        │       └── Managed Spot Node Group (t3.medium, 1-3 nodes)    │
        └─────────────────────────────────────────────────────────────┘
```

### Infrastructure Specs

* **EKS Cluster Version**: `1.29`
* **Cluster Endpoint Access**: Public endpoint enabled for admin control.
* **Compute Nodes**: AWS Managed Node Group using **SPOT** instances (`t3.medium`) to optimize costs.
* **Node Scaling**:
  * Minimum size: `1`
  * Maximum size: `3`
  * Desired capacity: `2`
* **Subnet Tags for Kubernetes Load Balancers**:
  * Public Subnets: `kubernetes.io/role/elb = 1` (Public ALB / NLB)
  * Private Subnets: `kubernetes.io/role/internal-elb = 1` (Internal Load Balancers)

---

## 🔒 Variables & Credential Management

> [!NOTE]
> Sensitive inputs such as AWS Account IDs should never be committed into source control.

### Key Files

* [`vpc.tf`](file:///tf-aws-eks/vpc.tf): VPC, Subnet, and Gateway definitions.
* [`eks.tf`](file:///tf-aws-eks/eks.tf): EKS Cluster control plane and managed node group definitions.
* [`backend.tf`](file:///tf-aws-eks/backend.tf): Remote S3 state backend configuration.
* [`variables/dev.tfvars.example`](file:///tf-aws-eks/variables/dev.tfvars.example): Environment variable template.

---

## 🚀 How to Provision EKS Manually

1. **Prepare Variables**:
   ```bash
   cd tf-aws-eks
   cp variables/dev.tfvars.example variables/dev.tfvars
   ```
   Modify `variables/dev.tfvars` to match your target region and CIDRs.

2. **Initialize Terraform**:
   ```bash
   terraform init
   ```

3. **Plan & Apply**:
   ```bash
   terraform plan -var-file=variables/dev.tfvars
   terraform apply -var-file=variables/dev.tfvars -auto-approve
   ```

4. **Configure Local Kubeconfig**:
   ```bash
   aws eks update-kubeconfig --name my-eks-cluster --region us-east-1
   ```

5. **Verify Cluster Access**:
   ```bash
   kubectl get nodes
   ```

---

## 🧹 Teardown

To destroy the cluster and clean up all associated AWS resources:

```bash
terraform destroy -var-file=variables/dev.tfvars -auto-approve
```
