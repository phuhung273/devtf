resource "aws_eks_node_group" "al2023" {
  cluster_name    = aws_eks_cluster.this.name
  node_group_name = "al2023"
  node_role_arn   = aws_iam_role.node["NodeGroupRole"].arn
  subnet_ids      = local.subnet_ids

  instance_types = [ "t3.medium" ]

  scaling_config {
    desired_size = 1
    max_size     = 2
    min_size     = 1
  }

  taint {
    key = "CriticalAddonsOnly"
    effect = "NO_SCHEDULE"
  }

  # Ensure that IAM Role permissions are created before and deleted after EKS Node Group handling.
  # Otherwise, EKS will not be able to properly delete EC2 Instances and Elastic Network Interfaces.
  depends_on = [
    aws_iam_role_policy_attachment.AmazonEKSWorkerNodePolicy,
    aws_iam_role_policy_attachment.AmazonEKS_CNI_Policy,
    aws_iam_role_policy_attachment.AmazonEC2ContainerRegistryReadOnly,
    aws_iam_role_policy_attachment.AmazonSSMManagedInstanceCore,
  ]

  lifecycle {
    ignore_changes = [scaling_config[0].desired_size]
  }
}

resource "aws_iam_role" "node" {
  for_each = toset([ "NodeGroupRole", "KarpenterNodeRole" ])

  name = "${each.key}-${aws_eks_cluster.this.name}"

  assume_role_policy = jsonencode({
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
    }]
    Version = "2012-10-17"
  })
}

resource "aws_iam_role_policy_attachment" "AmazonEKSWorkerNodePolicy" {
  for_each = aws_iam_role.node
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
  role       = each.value.name
}

resource "aws_iam_role_policy_attachment" "AmazonEKS_CNI_Policy" {
  for_each = aws_iam_role.node
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
  role       = each.value.name
}

resource "aws_iam_role_policy_attachment" "AmazonEC2ContainerRegistryReadOnly" {
  for_each = aws_iam_role.node
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
  role       = each.value.name
}

resource "aws_iam_role_policy_attachment" "AmazonSSMManagedInstanceCore" {
  for_each = aws_iam_role.node
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
  role       = each.value.name
}

resource "aws_security_group" "node_sg" {
  name        = "node-sg"
  vpc_id      = aws_eks_cluster.this.vpc_config[0].vpc_id

  ingress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    self        = true
  }

  ingress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    security_groups = [aws_eks_cluster.this.vpc_config[0].cluster_security_group_id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    "karpenter.sh/discovery" = aws_eks_cluster.this.name
  }
}
