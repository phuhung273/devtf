provider "aws" {
  region = "us-east-1"
}

data "aws_ssm_parameter" "this" {
  name = "/aws/service/neuron/dlami/pytorch-2.7/ubuntu-22.04/latest/image_id"
}

resource "aws_security_group" "this" {
  name        = "ssh-from-my-ip"
  description = "Allow SSH only from my current IP"

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "this" {
  ami           = data.aws_ssm_parameter.this.value
  instance_type = "inf2.8xlarge"
  key_name      = "wsl"
  vpc_security_group_ids = [aws_security_group.this.id]

  tags = {
    Name = "inf2-dlami"
  }
}