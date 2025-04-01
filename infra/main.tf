# Your code here
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 4.16"
    }
  }

  required_version = ">= 1.2.0"
}

provider "aws" {
  region  = "us-east-1"
}

 resource "aws_instance" "app_server" {
   ami           = "ami-0f9de6e2d2f067fca"
   instance_type = "t2.micro"
   security_groups = [aws_security_group.web_sg_tf.name]

  user_data = templatefile("userdata.tpl",{
    repo_url = var.repo_url})

   tags = {
    Name = var.instance_name
   }
 }

 resource "aws_vpc" "vps_tf" {
 
    cidr_block       = "10.0.0.0/16"
    instance_tenancy = "default"

    tags = {
    Name = "vps_tf"
  }
    }

resource "aws_subnet" "subnets" {
  for_each = var.subnet_cidrs  

  vpc_id     = aws_vpc.vps_tf.id
  cidr_block = each.key  
  availability_zone = each.value
  map_public_ip_on_launch = true 
  
  tags = {
    Name = "Subnet ${each.key}"
  }
}

resource "aws_internet_gateway" "igw_tf" {
  vpc_id = aws_vpc.vps_tf.id

  tags = {
    Name = "igw-tf"
  }
}
