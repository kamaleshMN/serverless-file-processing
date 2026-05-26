# -----------------------------
# S3 Bucket
# -----------------------------

resource "aws_s3_bucket" "file_bucket" {
  bucket = var.bucket_name
}

# -----------------------------
# IAM Role for Lambda
# -----------------------------

resource "aws_iam_role" "lambda_role" {

  name = "lambda_s3_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"

      Principal = {
        Service = "lambda.amazonaws.com"
      }
    }]
  })
}

# -----------------------------
# IAM Policy Attachment
# -----------------------------

resource "aws_iam_role_policy_attachment" "lambda_basic" {

  role       = aws_iam_role.lambda_role.name

  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy_attachment" "s3_read" {

  role       = aws_iam_role.lambda_role.name

  policy_arn = "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"
}

# -----------------------------
# Lambda Function
# -----------------------------

resource "aws_lambda_function" "file_processor" {

  function_name = "fileProcessor"

  role = aws_iam_role.lambda_role.arn

  runtime = "python3.12"

  handler = "lambda_function.lambda_handler"

  filename = "lambda.zip"

  source_code_hash = filebase64sha256("lambda.zip")
}

# -----------------------------
# S3 Permission for Lambda
# -----------------------------

resource "aws_lambda_permission" "allow_s3" {

  statement_id  = "AllowS3Invoke"

  action = "lambda:InvokeFunction"

  function_name = aws_lambda_function.file_processor.function_name

  principal = "s3.amazonaws.com"

  source_arn = aws_s3_bucket.file_bucket.arn
}

# -----------------------------
# S3 Trigger Notification
# -----------------------------

resource "aws_s3_bucket_notification" "bucket_notification" {

  bucket = aws_s3_bucket.file_bucket.id

  lambda_function {

    lambda_function_arn = aws_lambda_function.file_processor.arn

    events = ["s3:ObjectCreated:*"]
  }

  depends_on = [
    aws_lambda_permission.allow_s3
  ]
}
