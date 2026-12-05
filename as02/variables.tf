variable "infra_db_password" {
  type      = string
  sensitive = true

  validation {
    condition     = length(var.infra_db_password) >= 8
    error_message = "db_password는 8자 이상이어야 합니다."
  }
}

# WAS 테스트 계정(desk1, vet1 ...) 비밀번호. 비워 두면 테스트 계정을 만들지 않는다
variable "infra_was_seed_password" {
  type      = string
  sensitive = true
  default   = "test1234"
}
