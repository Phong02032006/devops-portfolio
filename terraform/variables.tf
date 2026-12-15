variable "region" {
  description = "AWS region"
  type        = string
  default     = "ap-southeast-1" # Singapore, gần Việt Nam
}

variable "project" {
  description = "Tiền tố đặt tên tài nguyên"
  type        = string
  default     = "devops-portfolio"
}

variable "budget_email" {
  description = "Email nhận cảnh báo khi chi phí vượt ngưỡng"
  type        = string
}

variable "budget_limit_usd" {
  description = "Ngưỡng ngân sách hằng tháng (USD)"
  type        = string
  default     = "1"
}
