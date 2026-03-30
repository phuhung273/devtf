resource "aws_eks_addon" "s3" {
  cluster_name             = aws_eks_cluster.this.name
  addon_name               = "aws-mountpoint-s3-csi-driver"
  addon_version            = "v2.4.1-eksbuild.1"
  service_account_role_arn = aws_iam_role.this.arn
}
