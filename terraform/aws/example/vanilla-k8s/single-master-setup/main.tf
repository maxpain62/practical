data "aws_iam_policy_document" "vanila_k8s_controlplane" {
  statement {
    sid = "1"
    actions = [ 
      "ssm:PutParameter",
      "ssm:DeleteParameter",
      "ssm:DescribeParameters",
      "ssm:GetParametersByPath",
      "ssm:GetParameters",
      "ssm:GetParameter",
      "ssm:DeleteParameters"
     ]
     resources = [ "*" ]
     condition {
       test = "StringEquals" 
       variable = "aws:RequestedRegion"
       values = ["ap-south-1"]
     }
  }
}

resource "aws_iam_policy" "vanila_k8s_controlplane" {
  name        = "vanila_k8s_controlplane"
  description = "IAM policy for vanila k8s controlplane"
  policy      = data.aws_iam_policy_document.vanila_k8s_controlplane.json
}

resource "aws_iam_role" "vanila_k8s_controlplane" {
  name = "vanila_k8s_controlplane"
  assume_role_policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Effect" : "Allow",
        "Principal" : {
          "Service" : "ec2.amazonaws.com"
        },
        "Action" : "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "vanila_k8s_controlplane" {
  role       = aws_iam_role.vanila_k8s_controlplane.name
  policy_arn = aws_iam_policy.vanila_k8s_controlplane.arn
}

resource "aws_security_group" "kubernetes_sg" {
  description = "Kubernetes Security Group"
  name        = "kubernetes_sg"

  ingress {
    from_port   = 6443
    to_port     = 6443
    protocol    = "tcp"
    cidr_blocks = ["172.31.0.0/16"]
    description = "Kubernetes API Server access"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name       = "kubernetes_sg"
    env        = "dev"
    app        = "kubernetes"
    created_by = "terraform"
  }
}

resource "aws_security_group_rule" "k8s_ssh" {
  type              = "ingress"
  from_port         = 22
  to_port           = 22
  protocol          = "tcp"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.kubernetes_sg.id
}


resource "aws_instance" "controlplane" {
  instance_type        = "t3.medium"
  security_groups      = [aws_security_group.kubernetes_sg.name]
  key_name             = "dpp-key"
  ami                  = "ami-02d26659fd82cf299"
  user_data            = file("user_data.sh")
  iam_instance_profile = aws_iam_role.vanila_k8s_controlplane.name

  connection {
    type = "ssh"
    user = "ubuntu"
    private_key = file("/home/ubuntu/.ssh/id_rsa")
    host = self.public_ip
  }

  provisioner "file" {
    destination = "/home/ubuntu/.ssh/id_rsa"
    source = "/home/ubuntu/.ssh/id_rsa"
  }

  provisioner "local-exec" {
    command ="chmod 600 /home/ubuntu/.ssh/id_rsa"
  }

  root_block_device {
    volume_size = 20
    volume_type = "gp3"

    tags = {
      Name       = "controlplane-root-volume"
      env        = "dev"
      app        = "kubernetes"
      created_by = "terraform"
    }
  }

  tags = {
    Name         = "controlplane"
    env          = "dev"
    app          = "kubernetes"
    controlplane = true
    created_by   = "terraform"
  }
  depends_on = [ aws_iam_role_policy_attachment.vanila_k8s_controlplane ]
}


data aws_ami "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server*"]
  }
}


resource "aws_launch_template" "node_lt" {
  name                 = "node_lt"
  image_id             = data.aws_ami.ubuntu.id
  instance_type        = "t3.medium"
  key_name             = "dpp-key"
  security_group_names = [ "launch-wizard-1" ]
  iam_instance_profile {
    name = aws_iam_role.vanila_k8s_controlplane.name
  }  

  instance_market_options {
    market_type = "spot"
  }

  block_device_mappings {
    device_name = data.aws_ami.ubuntu.root_device_name
    ebs {
      volume_size = 20
    }
  }

  user_data = filebase64("node_user_data.sh")

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name         = "node"
      env          = "dev"
      app          = "kubernetes"
      controlplane = false
      created_by   = "terraform"
    }
  }

  tag_specifications {
    resource_type = "volume"
    tags = {
      Name         = "node-volume"
      env          = "dev"
      app          = "kubernetes"
      controlplane = false
      created_by   = "terraform"
    }
  }
  depends_on = [aws_instance.controlplane]
}


resource "aws_autoscaling_group" "node_asg" {
  name               = "node-asg"
  max_size           = 3
  min_size           = 2
  availability_zones = ["ap-south-1a", "ap-south-1b", "ap-south-1c"]
  launch_template {
    id      = aws_launch_template.node_lt.id
    version = "$Latest"
  }
  depends_on = [aws_launch_template.node_lt]
}


output "public_ip" {
  value = aws_instance.controlplane.public_ip
}