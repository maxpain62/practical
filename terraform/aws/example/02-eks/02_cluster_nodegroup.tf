resource "aws_launch_template" "system_nodegroup_1-36" {
  name          = "system_nodegroup_1-36"
  key_name      = "dpp-key"
  instance_type = "t3.medium"
  block_device_mappings {
    device_name = "/dev/sdb"
    ebs {
      volume_size = 1
      volume_type = "gp3"
    }
  }
  tag_specifications {
    resource_type = "instance"
    tags = {
      env = "dev"
    }
  }
}

resource "aws_eks_cluster" "demo_cluster" {
  name     = "demo-cluster"
  role_arn = aws_iam_role.eks_cluster_role.arn
  version  = var.cluster_version

  upgrade_policy {
    support_type = "STANDARD"
  }

  vpc_config {
    endpoint_private_access = true
    endpoint_public_access  = true
    subnet_ids              = var.subnet_id
  }

  access_config {
    authentication_mode                         = "API_AND_CONFIG_MAP"
    bootstrap_cluster_creator_admin_permissions = true
  }

  depends_on = [
    aws_iam_role.eks_cluster_role,
    aws_iam_role_policy_attachment.cluster_role_policy_attachment
  ]

  tags = {
    env = "dev"
  }
}

resource "aws_eks_node_group" "system_nodegroup_1-36" {
  cluster_name    = aws_eks_cluster.demo_cluster.name
  node_group_name = "system_nodegroup_1-36"
  node_role_arn   = aws_iam_role.eks_nodegroup_role.arn
  version         = var.nodegroup_version
  capacity_type   = "SPOT"
  subnet_ids      = var.subnet_id

  launch_template {
    id      = aws_launch_template.system_nodegroup_1-36.id
    version = "$Default"
  }

  scaling_config {
    desired_size = 2
    max_size     = 3
    min_size     = 2
  }
  update_config {
    max_unavailable = 1
  }

  labels = {
    system = "true"
  }

  taint {
    key    = "system"
    value  = "true"
    effect = "NO_SCHEDULE"
  }

  tags = {
    env       = "dev"
    nodegroup = "system"
  }

  depends_on = [
    aws_eks_cluster.demo_cluster,
    aws_iam_role_policy_attachment.eks_nodegroup_role_policy_attachment
  ]
}



resource "aws_eks_node_group" "tmp_system_nodegroup_1-36" {
  cluster_name    = aws_eks_cluster.demo_cluster.name
  node_group_name = "tmp_system_nodegroup_1-36"
  node_role_arn   = aws_iam_role.eks_nodegroup_role.arn
  version         = 1.36
  capacity_type   = "SPOT"
  subnet_ids      = var.subnet_id

  launch_template {
    id      = aws_launch_template.system_nodegroup_1-36.id
    version = "$Default"
  }

  scaling_config {
    desired_size = 2
    max_size     = 3
    min_size     = 2
  }
  update_config {
    max_unavailable = 1
  }

  labels = {
    system = "true"
  }

  taint {
    key    = "system"
    value  = "true"
    effect = "NO_SCHEDULE"
  }

  tags = {
    env       = "dev"
    nodegroup = "system"
  }

  depends_on = [
    aws_eks_cluster.demo_cluster,
    aws_iam_role_policy_attachment.eks_nodegroup_role_policy_attachment
  ]
}

output "cluster_name" {
  value = "aws eks update-kubeconfig --name ${aws_eks_cluster.demo_cluster.name} --region ap-south-1"
}