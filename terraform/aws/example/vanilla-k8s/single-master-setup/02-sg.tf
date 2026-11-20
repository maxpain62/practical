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