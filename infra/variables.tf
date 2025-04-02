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
 default = "https://gitlab+deploy-token-7756013/gldt-ih-JNQ7zoiqgJgZpn7c-@gitlab.com/saxionnl/hbo-ict/2.3-devops/2024-2025/exam-regular/13.git"
}