terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.74"
    }
    archive = {
      source  = "hashicorp/archive"
      version = "~> 2.7"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# Latest Ubuntu 26.04 LTS (Resolute Raccoon) AMI via SSM Parameter Store
data "aws_ssm_parameter" "ubuntu_2604_arm64" {
  name = "/aws/service/canonical/ubuntu/server/resolute/stable/current/arm64/hvm/ebs-gp3/ami-id"
}

data "aws_ssm_parameter" "ubuntu_2604_amd64" {
  name = "/aws/service/canonical/ubuntu/server/resolute/stable/current/amd64/hvm/ebs-gp3/ami-id"
}

locals {
  is_arm64 = startswith(var.instance_type, "t4g.") || startswith(var.instance_type, "c7g.") || startswith(var.instance_type, "m7g.") || startswith(var.instance_type, "r7g.")
  ami_id   = local.is_arm64 ? data.aws_ssm_parameter.ubuntu_2604_arm64.value : data.aws_ssm_parameter.ubuntu_2604_amd64.value
}

data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

# Outbound-only security group: access runs over Tailscale WireGuard tunnel or AWS SSM Session Manager
resource "aws_security_group" "ipad_workstation" {
  name        = "ipad-cloud-workstation-sg"
  description = "Outbound-only SG for Tailscale-connected iPad dev workstation"
  vpc_id      = data.aws_vpc.default.id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "ipad-cloud-workstation"
    Purpose = "multi-cloud-agentic-portfolio"
  }
}

resource "aws_iam_role" "workstation_role" {
  name = "ipad-cloud-workstation-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ssm_core" {
  role       = aws_iam_role.workstation_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "workstation_profile" {
  name = "ipad-cloud-workstation-profile"
  role = aws_iam_role.workstation_role.name
}

resource "aws_instance" "workstation" {
  ami                    = local.ami_id
  instance_type          = var.instance_type
  subnet_id              = data.aws_subnets.default.ids[0]
  vpc_security_group_ids = [aws_security_group.ipad_workstation.id]
  iam_instance_profile   = aws_iam_instance_profile.workstation_profile.name

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required" # Enforce IMDSv2
    http_put_response_hop_limit = 2
  }

  root_block_device {
    volume_size           = var.root_volume_size_gb
    volume_type           = "gp3"
    throughput            = 250
    iops                  = 3000
    encrypted             = true
    delete_on_termination = true
  }

  user_data = templatefile("${path.module}/cloud-init.yaml", {
    tailscale_auth_key   = var.tailscale_auth_key
    code_server_password = var.code_server_password
    git_user_name        = var.git_user_name
    git_user_email       = var.git_user_email
  })

  user_data_replace_on_change = false

  tags = {
    Name    = "ipad-cloud-workstation"
    Managed = "terraform"
  }
}

output "instance_id" {
  value = aws_instance.workstation.id
}

output "private_ip" {
  value = aws_instance.workstation.private_ip
}

output "ipad_access_instructions" {
  value = <<-EOT
    1. Ensure Tailscale is active on your iPad Pro.
    2. Find the instance's Tailscale IP or MagicDNS name in the Tailscale admin console (e.g., ipad-cloud-workstation.<tailnet>.ts.net).
    3. Open code-server in Safari: http://<tailscale-ip>:8080 and add to Home Screen as a PWA.
    4. Or SSH via Blink Shell / Termius: ssh ubuntu@<tailscale-ip>
  EOT
}
