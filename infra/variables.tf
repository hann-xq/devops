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

variable "gitLab_environment" {
  type = string
}

variable "username" {
  type = string
}

variable "token" {
  type = string
}
