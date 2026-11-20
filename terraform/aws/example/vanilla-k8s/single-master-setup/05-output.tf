output "controlplane_public_ip" {
  value = aws_instance.controlplane.public_ip
}

output "iam_role" {
  value = aws_iam_role.vanila_k8s_controlplane.name
}