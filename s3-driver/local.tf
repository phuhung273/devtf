locals {
  cluster_name = "dev"
  vpc_id       = "vpc-0103630759c81f798"
  subnet_ids = [
    "subnet-02b6eb8924372a780",
    "subnet-0c1f094bf9c499bb0",
  ]

  instance_types = [
    # "m7a.medium", // trunking supported
    "t3.medium", // trunking not supported
  ]
}