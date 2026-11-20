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