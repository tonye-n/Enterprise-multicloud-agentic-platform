variable "aws_region" {
  description = "AWS region for the dev workstation and state bucket"
  type        = string
  default     = "eu-west-2"
}

variable "state_bucket_prefix" {
  description = "Prefix for the shared Terraform remote state S3 bucket"
  type        = string
  default     = "gaa-mc-agentic-tfstate-eu2-5516"
}

variable "instance_type" {
  description = "EC2 instance type (t4g.medium = 2 vCPU, 4 GiB ARM64; t3.medium = x86_64 equivalent)"
  type        = string
  default     = "t4g.medium"
}

variable "root_volume_size_gb" {
  description = "EBS gp3 root volume size in GB"
  type        = number
  default     = 40
}

variable "tailscale_auth_key" {
  description = "Tailscale reusable or ephemeral auth key (tskey-auth-...)"
  type        = string
  sensitive   = true
}

variable "code_server_password" {
  description = "Password for browser code-server access"
  type        = string
  sensitive   = true
}

variable "git_user_name" {
  description = "Git commit author name"
  type        = string
  default     = "Cloud Architect"
}

variable "git_user_email" {
  description = "Git commit author email"
  type        = string
  default     = "architect@example.com"
}

variable "enable_autostop" {
  description = "Whether scheduled auto-stop is enabled for the EC2 workstation"
  type        = bool
  default     = true
}

variable "stop_schedule_expression" {
  description = "EventBridge Scheduler expression for stopping the dev box (e.g. cron(0 22 * * ? *))"
  type        = string
  default     = "cron(0 22 * * ? *)"
}

variable "stop_schedule_timezone" {
  description = "Timezone for the auto-stop schedule"
  type        = string
  default     = "Europe/London"
}
