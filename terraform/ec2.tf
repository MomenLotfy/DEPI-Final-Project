resource "aws_instance" "ubuntu-instance" {
  ami                    = var.ami
  instance_type          = var.instance_type
  subnet_id              = module.network.subnet_public_1_id
  key_name               = aws_key_pair.UbuntuKP.key_name
  vpc_security_group_ids = [aws_security_group.UbuntuSG.id]
  iam_instance_profile   = aws_iam_instance_profile.ec2_app_profile.name

  # Enable public IP assignment
  associate_public_ip_address = true

  # Require IMDSv2 tokens for instance metadata
  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  root_block_device {
    encrypted   = true
    volume_type = "gp3"
  }

  # Add shell script to install Docker and Git
  user_data = <<-EOF
    #!/bin/bash
    set -euo pipefail
    apt-get update
    apt-get install -y docker.io docker-compose git
    systemctl enable --now docker
    usermod -aG docker ubuntu
  EOF

  tags = {
    Name        = "To-Do-App-Server"
    Environment = var.Environment
    Owner       = var.Owner
  }

  # Ensure the instance is created after the key pair
  depends_on = [aws_key_pair.UbuntuKP]
}
