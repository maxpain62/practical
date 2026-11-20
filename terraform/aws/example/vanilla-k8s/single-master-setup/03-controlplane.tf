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

  provisioner "remote-exec" {
    inline = [ 
      "chmod 600 /home/ubuntu/.ssh/id_rsa"
     ]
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