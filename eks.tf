data "aws_caller_identity" "current" {}

locals {
  lab_role_arn = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/LabRole"
}

resource "aws_eks_cluster" "this" {
  name     = var.cluster_name
  role_arn = local.lab_role_arn
  version  = var.kubernetes_version

  vpc_config {
    subnet_ids = module.vpc.private_subnets

    endpoint_public_access  = true
    endpoint_private_access = false
  }

  tags = {
    Project = "AWS-Academy"
  }
}

resource "aws_eks_node_group" "academy" {
  cluster_name    = aws_eks_cluster.this.name
  node_group_name = "academy"
  node_role_arn   = local.lab_role_arn

  subnet_ids = module.vpc.private_subnets

  instance_types = ["t3.small"]

  scaling_config {
    desired_size = 1
    min_size     = 1
    max_size     = 1
  }

  tags = {
    Project = "AWS-Academy"
  }

  depends_on = [
    aws_eks_cluster.this
  ]
}