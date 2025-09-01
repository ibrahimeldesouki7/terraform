# data "aws_eks_cluster" "myapp-cluster" {
#   name = module.eks.cluster_name
# }

data "aws_eks_cluster_auth" "myapp-cluster" {
  name = module.eks.cluster_name
}

provider "kubernetes" {
  load_config_file       = false
  host                   = module.eks.cluster_endpoint
  token                  = data.aws_eks_cluster_auth.myapp-cluster.token
  cluster_ca_certificate = base64decode(module.eks.cluster_certificate_authority_data)
}

module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 21.0"

  name    = "myapp-eks-cluster"
  kubernetes_version = "1.30"

  vpc_id     = module.myapp-vpc.vpc_id
  subnet_ids = module.myapp-vpc.private_subnets

  endpoint_public_access = true    # Enable public API endpoint (allow public access)
  endpoint_private_access = true   # To reach the cluster only from inside the VPC (EC2, VPN, Direct Connect, etc.)

  # That will automatically create the (aws-auth) ConfigMap in the kube-system namespace to map IAM roles → Kubernetes RBAC users/groups.
  # Without it:
  # Worker nodes can’t authenticate with the API server → no nodes show up.
  # Your IAM user can’t see Kubernetes objects in the console.
  enable_cluster_creator_admin_permissions = true

  tags = {
    environment = "development"
    application = "myapp"
  }

  # Use self-managed nodes (or switch to managed_node_groups if you prefer)
  self_managed_node_groups = {
    worker-group-1 = {
      instance_type = "t2.small"
      min_size      = 2
      max_size      = 3
      desired_size  = 2
    }
  }

  # Add essential EKS addons
  # unless you configure (addons), the CNI plugin (and CoreDNS, kube-proxy) might be missing
  # nodes join the cluster, but they can’t attach to the VPC network because the CNI pod is missing → no pod networking.
  addons = {
    coredns  = {}                       # required for service discovery
    kube-proxy = {}                     # required for Kubernetes networking
    vpc-cni  = {                        # installs the Amazon VPC CNI plugin
      before_compute = true
    }
    eks-pod-identity-agent = {
      before_compute = true
    }
  }
}

  # If you prefer AWS-managed node groups instead of self-managed:
  # managed_node_groups = {
  #   default = {
  #     instance_types = ["t3.small"]
  #     min_size       = 2
  #     max_size       = 3
  #     desired_size   = 2
  #   }
  # }

 /* worker_groups = [           (deprecated for "self_managed_node_groups")
    {
        instance_type = "t2.small"
        name = "worker-group-1"
        asg_desired_capacity = 2
    }, 
    {
        instance_type = "t2.medium"
        name = "worker-group-2"
        asg_desired_capacity = 1
    }
  ]
*/