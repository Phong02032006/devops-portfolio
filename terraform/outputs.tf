output "function_url" {
  description = "Mở URL này trên trình duyệt để gọi Lambda"
  value       = aws_lambda_function_url.visits.function_url
}

output "dynamodb_table" {
  value = aws_dynamodb_table.visits.name
}
