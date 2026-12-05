# Step 1: Bootstrap with local state first (`terraform init` && `terraform apply`).
# Step 2: Once `aws_s3_bucket.terraform_state` is created, uncomment the `backend "s3"` block below,
#         replace `<YOUR_UNIQUE_STATE_BUCKET_NAME>` with the output bucket name (`gaa-mc-agentic-tfstate-eu2-...`),
#         and run:
#         `terraform init -migrate-state`

terraform {
  # backend "s3" {
  #   bucket       = "<YOUR_UNIQUE_STATE_BUCKET_NAME>"
  #   key          = "dev-box/terraform.tfstate"
  #   region       = "eu-west-2"
  #   encrypt      = true
  #   use_lockfile = true
  # }
}
