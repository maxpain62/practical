module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 21.0"

  name               = "my-cluster"
  kubernetes_version = "1.35"

  addons = {
    coredns                = {}
    eks-pod-identity-agent = {
      before_compute = true
    }
    kube-proxy             = {}
    vpc-cni                = {
      before_compute = true
    }
  }

  endpoint_public_access = false

  enable_cluster_creator_admin_permissions = false

  eks_managed_node_groups = {
    example = {
      ami_type       = "AL2023_x86_64_STANDARD"
      instance_types = ["t3.medium"]
      min_size     = 2
      max_size     = 3
      desired_size = 2
    }
  }

  vpc_id     = "vpc-0d3a50be006d42f8e"
  subnet_ids = ["subnet-0f35e939a90a45918", "subnet-0d5e6fbd8f73e83ae", "subnet-012c74198ecc303e8"]

  tags = {
    Environment = "dev"
    Terraform   = "true"
  }
}
