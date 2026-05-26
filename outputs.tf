output "bucket_name" {
  value = aws_s3_bucket.file_bucket.bucket
}

output "lambda_name" {
  value = aws_lambda_function.file_processor.function_name
}
