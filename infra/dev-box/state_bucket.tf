resource "random_id" "state_suffix" {
  byte_length = 4
}

resource "aws_s3_bucket" "terraform_state" {
  bucket = "${var.state_bucket_prefix}-${random_id.state_suffix.hex}"

  lifecycle {
    prevent_destroy = true
#    prevent_destroy = false
  }

  tags = {
    Name    = var.state_bucket_prefix
    Purpose = "terraform-remote-state"
    Scope   = "multi-cloud-agentic-portfolio"
  }
}

resource "aws_s3_bucket_versioning" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

output "terraform_state_bucket_name" {
  description = "S3 bucket name to paste into backend.tf before running terraform init -migrate-state"
  value       = aws_s3_bucket.terraform_state.id
}
