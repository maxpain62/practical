data "aws_eks_addon_version" "coredns" {
    addon_name         = "coredns"
    kubernetes_version = aws_eks_cluster.demo_cluster.version
    most_recent        = true
}

resource "aws_eks_addon" "coredns" {
  cluster_name                = aws_eks_cluster.demo_cluster.name
  addon_name                  = "coredns"
  addon_version               = data.aws_eks_addon_version.coredns.version
  resolve_conflicts_on_create = "OVERWRITE"
  resolve_conflicts_on_update = "OVERWRITE"

  configuration_values = jsonencode({
    corefile = file("${path.module}/Corefile")
    replicaCount = 4
    resources = {
      limits = {
        cpu    = "100m"
        memory = "150Mi"
      }
      requests = {
        cpu    = "100m"
        memory = "150Mi"
      }
    }
    tolerations = [{
        key = "system"
        operator = "Equal"
        value = "true"
        effect = "NoSchedule"
    }]
  })
}

data "aws_eks_addon_version" "vpc-cni" {
    addon_name         = "vpc-cni"
    kubernetes_version = aws_eks_cluster.demo_cluster.version
    most_recent        = true
}

resource "aws_eks_addon" "vpc-cni" {
  cluster_name                = aws_eks_cluster.demo_cluster.name
  addon_name                  = "vpc-cni"
  addon_version               = data.aws_eks_addon_version.vpc-cni.version
  resolve_conflicts_on_create = "OVERWRITE"
  resolve_conflicts_on_update = "OVERWRITE"
}

data "aws_eks_addon_version" "kube-proxy" {
    addon_name         = "kube-proxy"
    kubernetes_version = aws_eks_cluster.demo_cluster.version
    most_recent        = true
}

resource "aws_eks_addon" "kube-proxy" {
  cluster_name                = aws_eks_cluster.demo_cluster.name
  addon_name                  = "kube-proxy"
  addon_version               = data.aws_eks_addon_version.kube-proxy.version
  resolve_conflicts_on_create = "OVERWRITE"
  resolve_conflicts_on_update = "OVERWRITE"
}