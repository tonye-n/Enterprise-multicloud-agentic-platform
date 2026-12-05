data "archive_file" "stop_ec2_lambda_zip" {
  type        = "zip"
  output_path = "${path.module}/.terraform/stop_ec2_lambda.zip"

  source {
    filename = "index.py"
    content  = <<-EOF
      import os
      import boto3

      ec2 = boto3.client("ec2")

      def handler(event, context):
          instance_id = os.environ["INSTANCE_ID"]
          resp = ec2.describe_instances(InstanceIds=[instance_id])
          state = resp["Reservations"][0]["Instances"][0]["State"]["Name"]

          if state == "running":
              ec2.stop_instances(InstanceIds=[instance_id])
              return {"status": "stopping", "instance_id": instance_id, "previous_state": state}

          return {"status": "skipped", "instance_id": instance_id, "current_state": state}
    EOF
  }
}

resource "aws_iam_role" "stop_ec2_lambda_role" {
  name = "ipad-workstation-autostop-lambda-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "stop_ec2_lambda_policy" {
  name = "ipad-workstation-autostop-lambda-policy"
  role = aws_iam_role.stop_ec2_lambda_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:*:*:*"
      },
      {
        Effect   = "Allow"
        Action   = "ec2:DescribeInstances"
        Resource = "*"
      },
      {
        Effect   = "Allow"
        Action   = "ec2:StopInstances"
        Resource = aws_instance.workstation.arn
      }
    ]
  })
}

resource "aws_lambda_function" "stop_ec2_workstation" {
  filename         = data.archive_file.stop_ec2_lambda_zip.output_path
  source_code_hash = data.archive_file.stop_ec2_lambda_zip.output_base64sha256
  function_name    = "ipad-workstation-autostop"
  role             = aws_iam_role.stop_ec2_lambda_role.arn
  handler          = "index.handler"
  runtime          = "python3.12"
  timeout          = 15

  environment {
    variables = {
      INSTANCE_ID = aws_instance.workstation.id
    }
  }
}

resource "aws_iam_role" "scheduler_invoke_lambda_role" {
  name = "ipad-workstation-scheduler-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "scheduler.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "scheduler_invoke_lambda_policy" {
  name = "ipad-workstation-scheduler-policy"
  role = aws_iam_role.scheduler_invoke_lambda_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "lambda:InvokeFunction"
      Resource = aws_lambda_function.stop_ec2_workstation.arn
    }]
  })
}

resource "aws_scheduler_schedule" "stop_workstation_schedule" {
  name       = "ipad-workstation-daily-autostop"
  group_name = "default"
  state      = var.enable_autostop ? "ENABLED" : "DISABLED"

  schedule_expression          = var.stop_schedule_expression
  schedule_expression_timezone = var.stop_schedule_timezone

  flexible_time_window {
    mode = "OFF"
  }

  target {
    arn      = aws_lambda_function.stop_ec2_workstation.arn
    role_arn = aws_iam_role.scheduler_invoke_lambda_role.arn
  }
}
