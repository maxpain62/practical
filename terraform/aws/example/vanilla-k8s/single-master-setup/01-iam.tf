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

resource "aws_iam_instance_profile" "vanila_k8s_controlplane" {
  name = aws_iam_role.vanila_k8s_controlplane.name
  role = aws_iam_role.vanila_k8s_controlplane.name
}

resource "aws_iam_role_policy_attachment" "vanila_k8s_controlplane" {
  role       = aws_iam_role.vanila_k8s_controlplane.name
  policy_arn = aws_iam_policy.vanila_k8s_controlplane.arn
}