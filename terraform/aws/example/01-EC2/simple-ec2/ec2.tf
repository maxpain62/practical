terraform {
  required_providers {
    aws = {
      version = "~>6.0"
      source  = "hashicorp/aws"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
}

resource "aws_instance" "simple_ec2" {
  instance_type        = "t3.small"
  ami                  = "ami-02d26659fd82cf299"
  security_groups      = ["launch-wizard-1"]
  key_name             = "dpp-key"
  iam_instance_profile = "adminrole"
  user_data            = file("terraform_installation.sh")
  connection {
    type        = "ssh"
    user        = "ubuntu"
    private_key = file("./dpp-key.pem")
    host        = self.public_ip
  }
  provisioner "file" {
    source      = "./dpp-key.pem"
    destination = "/home/ubuntu/.ssh/id_rsa"
  }
  
  provisioner "local-exec" {
    command = "ssh -i keys/dpp-key.pem -l ubuntu ${self.public_ip}"
  }

  tags = {
    Name = "simple_ec2"
    env  = "dev"
  }
}

output "simple_ec2_public_ip" {
  value = aws_instance.simple_ec2.public_ip
}
