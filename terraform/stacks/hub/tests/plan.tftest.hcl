mock_provider "azurerm" {}

variables {
  subscription_id  = "00000000-0000-0000-0000-000000000000"
  onprem_public_ip = "203.0.113.10"
  onprem_cidrs     = ["192.168.0.0/16"]
  vpn_shared_key   = "somente-para-teste"
  ssh_public_key   = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQCt7ohnoliC+00ndROSeSSqHrDcskYU8UoTkIYpjSN6UvSLDmB8Z7R6e/bNmWALxRLzhp991n3CbbY4D5ygZ+Y+8o0bGquCioNUqI+5tbIBnV59DFa8cydcs410IxJ9GzQB+YjgUr5SdKqN9ibuhKBpY9FrytNoB96mKV5fs5GeylP69hLSdktoFzIyqsZVrbH1CPW/exRO3LrgZ5ZrSMrY/cz8SYtdewiO2QNppfjytBEUxb4tlnPwQyYmGtnd+7RjVWQBUy3Tn7nYCPg25gINEy1oNurI+UEaEJyNtc34iqxWjz0kuel024J7bsJ1yUH8NgS85z7p69UKZfEMiV3L"
}

run "plan_do_hub" {
  command = plan
}
