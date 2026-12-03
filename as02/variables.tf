variable "infra_db_password" {
  type      = string
  sensitive = true

  validation {
    condition     = length(var.infra_db_password) >= 8
    error_message = "db_password는 8자 이상이어야 합니다."
  }
}
