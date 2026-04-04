resource "aws_iam_openid_connect_provider" "cluster" {
  client_id_list = ["sts.amazonaws.com"]
  url            = aws_eks_cluster.this.identity.0.oidc.0.issuer
}

resource "aws_iam_role" "this" {
  name = "${aws_eks_cluster.this.name}-s3-driver"
  assume_role_policy = jsonencode({
    Statement = [{
      Action = "sts:AssumeRoleWithWebIdentity"
      Effect = "Allow"
      Principal = {
        Federated = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:oidc-provider/${replace(aws_eks_cluster.this.identity.0.oidc.0.issuer, "https://", "")}"
      }
      Condition = {
        StringEquals = {
          "${replace(aws_eks_cluster.this.identity.0.oidc.0.issuer, "https://", "")}:aud" : "sts.amazonaws.com"
          "${replace(aws_eks_cluster.this.identity.0.oidc.0.issuer, "https://", "")}:sub" : "system:serviceaccount:kube-system:s3-csi-driver-sa"
        }
      }
    }]
    Version = "2012-10-17"
  })
}

resource "aws_iam_role_policy_attachment" "s3" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3FullAccess"
  role       = aws_iam_role.this.name
}
