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

 resource "aws_vpc" "vpc_exam" {
 
    cidr_block       = "10.0.0.0/16"
    instance_tenancy = "default"

    tags = {
    Name = "vpc_exam"
  }
    }

resource "aws_subnet" "subnets" {
  for_each = var.subnet_cidrs  

  vpc_id     = aws_vpc.vpc_exam.id
  cidr_block = each.key  
  availability_zone = each.value
  map_public_ip_on_launch = true 
  
  tags = {
    Name = "Subnet ${each.key}"
  }
}

resource "aws_internet_gateway" "igw_exam" {
  vpc_id = aws_vpc.vpc_exam.id

  tags = {
    Name = "igw-exam"
  }
}

resource "aws_route_table" "route_table_exam" {
  vpc_id = aws_vpc.vpc_exam.id

  tags = {
    Name = "route_table_exam"
  }
}

resource "aws_route" "internet_route" {
  route_table_id         = aws_route_table.route_table_exam.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id = aws_internet_gateway.igw_tf.id
}

resource "aws_route_table_association" "subnet_association_exam" {
  for_each = aws_subnet.subnets
  subnet_id      = each.value.id
  route_table_id = aws_route_table.route_table_exam.id
}

# database
 resource "aws_instance" "app_server" {
   ami           = "ami-0f9de6e2d2f067fca"
   instance_type = "t2.micro"
   #this is the config file
   security_groups = [aws_security_group.web_sg_tf.name]

  user_data = templatefile("userdata.tpl",{
    repo_url = var.repo_url})

   tags = {
    Name = var.instance_name
   }
 }

#backend
  resource "aws_instance" "app_server" {
   ami           = "ami-0f9de6e2d2f067fca"
   instance_type = "t2.micro"
   #this is the config file
   security_groups = [aws_security_group.web_sg_tf.name]

  user_data = templatefile("userdata.tpl",{
    repo_url = var.repo_url})

   tags = {
    Name = var.instance_name
   }
 }

#frontend
  resource "aws_instance" "app_server" {
   ami           = "ami-0f9de6e2d2f067fca"
   instance_type = "t2.micro"
   #this is the config file
   security_groups = [aws_security_group.web_sg_tf.name]

  user_data = templatefile("userdata.tpl",{
    repo_url = var.repo_url})

   tags = {
    Name = var.instance_name
   }
 }