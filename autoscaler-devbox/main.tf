provider "aws" {
  region = "us-east-1"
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
  ami           = "ami-05e64b7663b7c6f91"
  instance_type = "t3.small"
  key_name      = "wsl"
  vpc_security_group_ids = [aws_security_group.this.id]

  root_block_device {
    volume_size = 20
    volume_type = "gp3"
  }

  tags = {
    Name = "ubuntu"
  }
}