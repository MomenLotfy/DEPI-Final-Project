# IAM role for the application EC2 instance.
# Uses SSM Session Manager instead of SSH for shell access, so no inbound
# port 22 is required. CloudWatch Logs is included for future log shipping.

resource "aws_iam_role" "ec2_app_role" {
  name = "to-do-app-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = {
    Name        = "to-do-app-ec2-role"
    Environment = var.Environment
    Owner       = var.Owner
  }
}

resource "aws_iam_role_policy_attachment" "ec2_ssm_core" {
  role       = aws_iam_role.ec2_app_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role_policy_attachment" "ec2_cloudwatch_logs" {
  role       = aws_iam_role.ec2_app_role.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

resource "aws_iam_instance_profile" "ec2_app_profile" {
  name = "to-do-app-ec2-profile"
  role = aws_iam_role.ec2_app_role.name
}
