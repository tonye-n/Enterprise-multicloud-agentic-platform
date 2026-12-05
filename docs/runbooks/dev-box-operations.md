# Runbook: Cloud Workstation (`infra/dev-box`) Operations & Cost Guardrails

## 1. Initial Bootstrap & State Migration
```bash
cd infra/dev-box
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with tailscale_auth_key and code_server_password
terraform init
terraform apply
```
1. Copy the `terraform_state_bucket_name` output.
2. Uncomment the `backend "s3"` block in `infra/dev-box/backend.tf` and paste the bucket name.
3. Run `terraform init -migrate-state` and confirm `yes`.
4. Delete local `terraform.tfstate` and `terraform.tfstate.backup`.

## 2. Daily Start / Stop & Credit Protection
* **Scheduled Auto-Stop:** EventBridge Scheduler triggers `ipad-workstation-autostop` daily at `22:00 Europe/London` (`stop_schedule_expression` in `variables.tf`).
* **Manual Start (from iPad Shortcuts / AWS CLI / CloudShell):**
  ```bash
  aws ec2 start-instances --instance-ids <INSTANCE_ID> --region eu-west-2
  ```
* **Manual Stop:**
  ```bash
  aws ec2 stop-instances --instance-ids <INSTANCE_ID> --region eu-west-2
  ```

## 3. Troubleshooting Bootstrap (`cloud-init`)
If `code-server` or a CLI is missing on first boot, inspect the cloud-init log over Tailscale SSH or AWS SSM Session Manager:
```bash
sudo tail -n 100 /var/log/bootstrap-devbox.log
systemctl status code-server@ubuntu tailscaled
```

## 4. Future Migration to Google Compute Engine (GCE)
To migrate `dev-box` from AWS EC2 to GCE:
1. Reuse `infra/dev-box/cloud-init.yaml` via GCE instance `metadata.user-data`.
2. Replace `aws_instance` / EventBridge Scheduler with `google_compute_instance` and a Cloud Scheduler + Cloud Run/Function stop schedule (or GCE Instance Schedule resource policy).
3. Point `backend.tf` to either the existing S3 state bucket or a GCS backend (`bucket = "gaa-mc-agentic-tfstate-gcs"`).
