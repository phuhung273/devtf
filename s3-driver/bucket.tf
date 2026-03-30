resource "aws_s3_bucket" "this" {
  bucket = "${data.aws_caller_identity.current.account_id}-s3-csi-driver"
}

resource "aws_s3_bucket_policy" "this" {
  bucket = aws_s3_bucket.this.id
  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Sid    = "AllowAllRolesInAccountToAccessBucket",
        Effect = "Allow",
        Principal = {
          AWS = aws_iam_role.this.arn
        },
        Action = [
          "s3:*",
        ],
        Resource = [
          aws_s3_bucket.this.arn,
          "${aws_s3_bucket.this.arn}/*"
        ]
      }
    ]
  })
}
