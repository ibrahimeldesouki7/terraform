# 🏗️ Terraform Infrastructure as Code (IaC) - AWS Showcase

[![Terraform](https://img.shields.io/badge/Terraform-1.0%2B-844FBA?style=flat-square&logo=terraform&logoColor=white)](https://www.terraform.io/)
[![AWS](https://img.shields.io/badge/AWS-Cloud_Infrastructure-232F3E?style=flat-square&logo=amazon-aws&logoColor=white)](https://aws.amazon.com/)
[![AWS EKS](https://img.shields.io/badge/AWS-EKS_%7C_Kubernetes-326CE5?style=flat-square&logo=kubernetes&logoColor=white)](https://aws.amazon.com/eks/)
[![AWS VPC](https://img.shields.io/badge/AWS-VPC_%7C_Subnets-FF9900?style=flat-square&logo=amazon-aws&logoColor=white)](https://aws.amazon.com/vpc/)
[![GitLab](https://img.shields.io/badge/GitLab-terraform--learn-FC6D26?style=flat-square&logo=gitlab&logoColor=white)](https://gitlab.com/group14822410/terraform-learn.git)
[![Branches](https://img.shields.io/badge/Repository_Branches-5_Branches-5B6987?style=flat-square&logo=git&logoColor=white)](https://gitlab.com/group14822410/terraform-learn.git)

A comprehensive, production-grade **Terraform (IaC) repository** for provisioning scalable, secure AWS infrastructure. It spans a progressive 5-stage architecture organized across **5 dedicated Git branches**—from foundational VPC configurations to modular design, remote provisioners, and enterprise Kubernetes (EKS) clusters.

---

## 📌 Table of Contents

- [Overview & Branch Architecture](#-overview--branch-architecture)
- [Architecture & Evolution Flow](#-architecture--evolution-flow)
- [5 Branches & Modules Matrix](#-5-branches--modules-matrix)
- [Technologies & Tools Used](#-technologies--tools-used)
- [Project Directory Structure](#-project-directory-structure)
- [Deep Dive into the 5 Stages](#-deep-dive-into-the-5-stages)
  - [Stage 1: Foundational VPC & Subnets (`master`)](#stage-1-foundational-vpc--subnets-master)
  - [Stage 2: Automated EC2 & Cloud-Init (`feature/deploy-to-ec2-default-components`)](#stage-2-automated-ec2--cloud-init-featuredeploy-to-ec2-default-components)
  - [Stage 3: SSH Connections & Provisioners (`feature/provisioners`)](#stage-3-ssh-connections--provisioners-featureprovisioners)
  - [Stage 4: Custom Reusable Modules (`feature/modules`)](#stage-4-custom-reusable-modules-featuremodules)
  - [Stage 5: Production EKS Cluster & VPC (`feature/eks`)](#stage-5-production-eks-cluster--vpc-featureeks)
- [Execution & Quick Start Guide](#-execution--quick-start-guide)
- [Security & Best Practices](#-security--best-practices)
- [License](#-license)

---

## 📖 Overview & Branch Architecture

This repository demonstrates the step-by-step evolution of Infrastructure as Code on AWS using **Terraform (HCL)**. The project contains 5 standalone workspaces reflecting the repository's **5 Git branches**:

```
 ┌─────────────────────────────────────────────────────────────────────────┐
 │                   TERRAFORM INFRASTRUCTURE EVOLUTION                    │
 └────────────────────────────────────┬────────────────────────────────────┘
                                      │
  1. master / main                    ▼   (Foundations)
  ├── 01.Demo project ──────────────────> AWS VPC, Subnets, Outputs, cidrsubnet()
  │
  2. feature/deploy-to-ec2-default    ▼   (Compute & Networking)
  ├── 02.ec2-proj ──────────────────────> AWS EC2, IGW, Route Tables, SG, AMI Query
  │
  3. feature/provisioners             ▼   (Remote Execution)
  ├── 03.provisioners ──────────────────> file, remote-exec, local-exec, SSH Auth
  │
  4. feature/modules                  ▼   (Modular Architecture)
  ├── 04.modules Demo ──────────────────> Custom Subnet & Webserver Modules (DRY)
  │
  5. feature/eks                      ▼   (Cloud Native Enterprise)
  └── 05.eks cluster ───────────────────> Production AWS EKS, Public/Private VPC, Addons
```

- **Remote Git Repository**: [`https://gitlab.com/group14822410/terraform-learn.git`](https://gitlab.com/group14822410/terraform-learn.git)
- **Total Branches**: `5` (`master`, `feature/deploy-to-ec2-default-components`, `feature/provisioners`, `feature/modules`, `feature/eks`)

---

## 🔄 Architecture & Evolution Flow

### Infrastructure Architecture Exhibit

```text
+---------------------------------------------------------------------------------------------------------+
|                                    TERRAFORM AWS ARCHITECTURE FLOW                                      |
+---------------------------------------------------------------------------------------------------------+
|                                                                                                         |
|   STAGE 1: BASIC NETWORK        STAGE 2 & 3: EC2 & AUTOMATION         STAGE 4: CUSTOM MODULES           |
|   +-----------------------+     +-------------------------------+     +-----------------------------+   |
|   | AWS VPC (10.0.0.0/16) |     | AWS Internet Gateway & SG     |     | Root Module (main.tf)       |   |
|   | └── Dev Subnet        |     | └── Dynamic AMI (AL2023)      |     | ├── module "myapp-subnet"   |   |
|   | └── cidrsubnet() Func |     | └── User-Data (Docker Setup)  |     | └── module "myapp-server"   |   |
|   +-----------------------+     | └── SSH Remote Provisioners   |     +-----------------------------+   |
|                                 +-------------------------------+                                       |
|                                                                                                         |
|   ===================================================================================================   |
|                                                                                                         |
|   STAGE 5: PRODUCTION KUBERNETES CLUSTER (EKS)                                                          |
|   +-------------------------------------------------------------------------------------------------+   |
|   | AWS VPC Module (6.0.1)                                                                          |   |
|   | ├── Public Subnets (ELB Tagged) + Single NAT Gateway                                            |   |
|   | └── Private Subnets (Internal ELB Tagged)                                                       |   |
|   +-------------------------------------------------------------------------------------------------+   |
|                                                  |                                                      |
|                                                  v                                                      |
|   +-------------------------------------------------------------------------------------------------+   |
|   | AWS EKS Cluster Module (21.0)                                                                   |   |
|   | ├── Kubernetes Control Plane 1.30 (Public & Private Endpoint Access)                            |   |
|   | ├── Self-Managed Node Groups (Auto Scaling Group with t2.small)                                 |   |
|   | ├── Essential Addons (VPC-CNI, CoreDNS, Kube-Proxy, Pod Identity Agent)                         |   |
|   | └── Kubernetes Provider Integration & NGINX Ingress Controller Support                          |   |
|   +-------------------------------------------------------------------------------------------------+   |
|                                                                                                         |
+---------------------------------------------------------------------------------------------------------+
```

```mermaid
flowchart TD
    subgraph S1 ["Stage 1: Foundations (master)"]
        VPC1[Custom VPC] --> SUB1[Dev Subnet & Dynamic CIDR]
    end

    subgraph S2 ["Stage 2 & 3: Compute (feature/*)"]
        VPC2[VPC + IGW + SG] --> EC2[EC2 Instance]
        EC2 --> BOOT[entry-script.sh / Provisioners]
    end

    subgraph S3 ["Stage 4: Modular IaC (feature/modules)"]
        ROOT[Root Module] --> MOD_NET[Subnet Module]
        ROOT --> MOD_SRV[Webserver Module]
    end

    subgraph S4 ["Stage 5: Enterprise EKS (feature/eks)"]
        VPC_MOD[VPC Module\nPublic & Private Subnets + NAT] --> EKS_MOD[EKS Module 21.0\nKubernetes 1.30]
        EKS_MOD --> NODES[Node Groups]
        EKS_MOD --> ADDONS[Addons: VPC-CNI, CoreDNS, Kube-Proxy]
    end
```

---

## 🌿 5 Branches & Modules Matrix

| # | Branch Name | Folder Directory | Focus & Architecture | Key AWS Resources & Modules |
|:---|:---|:---|:---|:---|
| 1 | **`master` / `main`** | `01.Demo project/` | Fundamental VPC, subnets, complex input variables (`list(object)`), and `cidrsubnet()` calculations. | `aws_vpc`, `aws_subnet`, `terraform-dev.tfvars` |
| 2 | **`feature/deploy-to-ec2-default-components`** | `02.ec2-proj/` | Full VPC networking stack, dynamic AMI querying, key pair management, and cloud-init Docker bootstrapping. | `aws_vpc`, `aws_internet_gateway`, `aws_default_route_table`, `aws_default_security_group`, `aws_key_pair`, `aws_instance`, `data "aws_ami"`, `entry-script.sh` |
| 3 | **`feature/provisioners`** | `03.provisioners/` | Direct server automation using Terraform SSH connections and provisioner blocks. | `provisioner "file"`, `provisioner "remote-exec"`, `provisioner "local-exec"`, `connection` (SSH) |
| 4 | **`feature/modules`** | `04.modules Demo/` | Clean code architecture refactoring monolithic IaC into reusable, encapsulated local modules. | `module "myapp-subnet"`, `module "myapp-server"`, `./modules/subnet`, `./modules/webserver` |
| 5 | **`feature/eks`** | `05.eks cluster/` | Enterprise Kubernetes infrastructure using official AWS EKS and VPC community modules. | `terraform-aws-modules/vpc/aws` (6.0.1), `terraform-aws-modules/eks/aws` (~> 21.0), Kubernetes Provider, `nginx-config.yaml` |

---

## 🛠️ Technologies & Tools Used

| Category | Tool / Technology | Version | Purpose in Project |
|:---|:---|:---|:---|
| **IaC Engine** | **HashiCorp Terraform** | `>= 0.12` / `1.0+` | Declarative cloud resource provisioning and lifecycle management |
| **Cloud Provider** | **AWS Provider** | `~> 6.0` | Official HashiCorp AWS provider for API resource orchestration |
| **Kubernetes Engine** | **AWS EKS** | `1.30` | Managed Kubernetes cluster control plane and worker node orchestration |
| **Official VPC Module** | **`terraform-aws-modules/vpc/aws`** | `6.0.1` | Automated multi-AZ VPC, public/private subnets, and NAT Gateways |
| **Official EKS Module** | **`terraform-aws-modules/eks/aws`** | `~> 21.0` | EKS cluster, node groups, IAM roles, and OIDC pod identity |
| **Kubernetes Provider** | **`hashicorp/kubernetes`** | Integrated | Direct interaction with Kubernetes cluster resources post-provisioning |
| **Container Engine** | **Docker** | Engine & Compose | Installed automatically on EC2 instances via user-data cloud-init |
| **Configuration Scripting** | **Bash / Shell** | Standard | `entry-script.sh` user-data initialization and remote provisioners |
| **Access & Security** | **OpenSSH & AWS IAM** | Key Pair / IAM | Key-based SSH access, security groups, and EKS IAM authorization |
| **Version Control** | **Git / GitLab** | Distributed | SCM repository hosting across 5 feature branches |

---

## 📂 Project Directory Structure

```plaintext
11.Terraform/
├── 01.Demo project/                     # Branch: master
│   ├── main.tf                          # VPC, Subnet, variables, outputs
│   └── terraform-dev.tfvars             # Environment variable definitions
│
├── 02.ec2-proj/                         # Branch: feature/deploy-to-ec2-default-components
│   ├── main.tf                          # Full VPC + EC2 instance configuration
│   ├── entry-script.sh                  # User-data script installing Docker
│   ├── ssh-key.pub                      # Public key for EC2 key pair
│   └── terraform.tfvars                 # Project input parameters
│
├── 03.provisioners/                     # Branch: feature/provisioners
│   ├── main.tf                          # SSH connection, file, remote-exec & local-exec
│   ├── entry-script.sh                  # Bootstrap script copied by file provisioner
│   └── terraform.tfvars                 # Variables with private key locations
│
├── 04.modules Demo/                     # Branch: feature/modules
│   ├── main.tf                          # Root module calling local subnet & webserver modules
│   ├── variables.tf / outputs.tf        # Root inputs and outputs
│   ├── entry-script.sh                  # Bootstrap script for webserver module
│   ├── terraform.tfvars                 # Variable values
│   └── modules/                         # Reusable local modules
│       ├── subnet/                      # Subnet, Route Table & Route Table Association
│       └── webserver/                   # Security Group, Key Pair, EC2 & Dynamic AMI
│
└── 05.eks cluster/                      # Branch: feature/eks
    ├── vpc.tf                           # AWS VPC module (multi-AZ, NAT GW, ELB tags)
    ├── eks-cluster.tf                   # AWS EKS module (v21.0, k8s 1.30, addons, node groups)
    ├── nginx-config.yaml                # Kubernetes workload deployment manifest
    └── terraform.tfvars                 # VPC & Subnet CIDR block parameters
```

---

## 🔍 Deep Dive into the 5 Stages

### Stage 1: Foundational VPC & Subnets (`master`)
- **Key Concepts**: Providers, variables with complex types (`list(object({cidr_block=string, name=string}))`), resource references, outputs, and the `cidrsubnet()` calculation function.
- **Location**: `01.Demo project/`

### Stage 2: Automated EC2 & Cloud-Init (`feature/deploy-to-ec2-default-components`)
- **Key Concepts**: Complete VPC networking with `aws_internet_gateway`, adopting default route tables (`aws_default_route_table`), and default security groups (`aws_default_security_group`).
- **Dynamic AMI Querying**:
  ```hcl
  data "aws_ami" "latest-linux-image" {
    most_recent = true
    owners      = ["amazon"]
    filter {
      name   = "name"
      values = ["al2023-ami-*-kernel-6.1-x86_64"]
    }
  }
  ```
- **Automated Bootstrapping**: Uses `user_data = file("entry-script.sh")` to install and start Docker automatically on boot.

### Stage 3: SSH Connections & Provisioners (`feature/provisioners`)
- **Key Concepts**:
  - `connection`: Configures SSH parameters (`host`, `user = "ec2-user"`, `private_key`).
  - `provisioner "file"`: Transfers `entry-script.sh` from workstation to remote instance.
  - `provisioner "remote-exec"`: Executes commands inline on the remote EC2 instance.
  - `provisioner "local-exec"`: Executes commands on the local machine (e.g., saving public IP to `output.txt`).

### Stage 4: Custom Reusable Modules (`feature/modules`)
- **Key Concepts**: DRY principle (Don't Repeat Yourself), module inputs/outputs, and clean abstraction.
- **Root `main.tf` Architecture**:
  ```hcl
  module "myapp-subnet" {
    source                 = "./modules/subnet"
    subnet_cidr_block      = var.subnet_cidr_block
    avail_zone             = var.avail_zone
    env_prefix             = var.env_prefix
    vpc_id                 = aws_vpc.myapp-vpc.id
    default_route_table_id = aws_vpc.myapp-vpc.default_route_table_id
  }

  module "myapp-server" {
    source              = "./modules/webserver"
    vpc_id              = aws_vpc.myapp-vpc.id
    my_ip               = var.my_ip
    env_prefix          = var.env_prefix
    image_name          = var.image_name
    public_key_location = var.public_key_location
    instance_type       = var.instance_type
    subnet_id           = module.myapp-subnet.subnet.id
    avail_zone          = var.avail_zone
  }
  ```

### Stage 5: Production EKS Cluster & VPC (`feature/eks`)
- **Key Concepts**: Cloud-native production topology using official community modules:
  - **VPC Module (6.0.1)**: Configures public/private subnets across multiple AZs with a single NAT gateway and required Kubernetes ELB tags (`kubernetes.io/role/elb`, `kubernetes.io/role/internal-elb`).
  - **EKS Module (~> 21.0)**: Deploys Kubernetes `1.30`, self-managed node groups with auto-scaling (`min: 2, max: 3`), and critical EKS addons (`vpc-cni`, `coredns`, `kube-proxy`, `eks-pod-identity-agent`).
  - **Kubernetes Provider Integration**: Authenticates directly with the newly created cluster endpoint using cluster tokens and CA certificate data.

---

## ⚡ Execution & Quick Start Guide

### Prerequisites
- **Terraform CLI** installed (`terraform version`)
- **AWS CLI** configured with appropriate credentials (`aws configure`)
- **kubectl** (for Stage 5 EKS cluster management)

### Step-by-Step Execution for Any Stage

1. **Navigate to the target workspace folder**:
   ```bash
   cd "02.ec2-proj"     # Or "01.Demo project", "03.provisioners", "04.modules Demo", "05.eks cluster"
   ```

2. **Initialize Terraform & Providers**:
   ```bash
   terraform init
   ```

3. **Review Execution Plan**:
   ```bash
   terraform plan
   ```

4. **Apply Infrastructure Changes**:
   ```bash
   terraform apply --auto-approve
   ```

5. **Destroy Infrastructure when finished**:
   ```bash
   terraform destroy --auto-approve
   ```

---

## 🔒 Security & Best Practices

1. **Granular Security Groups**: SSH port `22` is restricted to specific administrator IP addresses (`var.my_ip`), preventing public SSH exposure.
2. **Dynamic AMI Lookups**: AMI IDs are never hardcoded; dynamic `data "aws_ami"` filters ensure the latest patched Amazon Linux kernels are deployed.
3. **Private Subnet Isolation**: In Stage 5 (EKS), worker nodes and internal services are placed in private subnets, routing through a secure NAT Gateway.
4. **State Management**: State files (`.tfstate`, `.tfstate.backup`) and sensitive credential inputs are excluded from version control via `.gitignore`.

---

## 📄 License

This project is licensed under the MIT License.
