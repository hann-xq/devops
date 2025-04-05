# Your variables here
variable "subnet_cidrs" {
  type = map(string)
  default = {
    "10.0.1.0/24" = "us-east-1a",
    "10.0.2.0/24" = "us-east-1b"
  }
}

variable "repo_url"{
 description = "GitLab repo URL"
 type = string
}

variable "db_username" {
  description = "Database administrator username"
  type        = string
  sensitive   = true
  default = "nenanana123"
}

variable "db_password" {
  description = "Database administrator password"
  type        = string
  sensitive   = true
  default = "passagain123"
}
