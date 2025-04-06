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
  gateway_id = aws_internet_gateway.igw_exam.id
}

resource "aws_route_table_association" "subnet_association_exam" {
  for_each = aws_subnet.subnets
  subnet_id      = each.value.id
  route_table_id = aws_route_table.route_table_exam.id
}

 resource "aws_security_group" "web_sg_exam" {
  name        = "web_server_sg"
  description = "Allow SSH and HTTP traffic"
  vpc_id      = aws_vpc.vpc_exam.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  # Allow SSH from anywhere
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  # Allow HTTP from anywhere
  }

   ingress {
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  # Restrict to specific IPs in production!
  }

     ingress {
    from_port   = 8000
    to_port     = 8000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  # Restrict to specific IPs in production!
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]  # Allow all outbound traffic
  }

  tags = {
    Name = "web_server_sg"
  }
}

resource "tls_private_key" "pk" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "aws_key_pair" {
  key_name   = "exam_key"
  public_key = tls_private_key.pk.public_key_openssh

  provisioner "local-exec" {
    command = "echo '${tls_private_key.pk.private_key_pem}' > ./key.pem"
  }

}

 resource "aws_instance" "app_server" {
   ami           = "ami-0f9de6e2d2f067fca"
   instance_type = "t2.micro"
   vpc_security_group_ids = [aws_security_group.web_sg_exam.id]
   key_name = aws_key_pair.aws_key_pair.key_name
   subnet_id  = aws_subnet.subnets["10.0.1.0/24"].id

    user_data = file("userdata.tpl")

   tags = {
    Name = "MyServer"
   }
 }

 resource "aws_s3_bucket" "bucket" {
  bucket = "exam-bucket"

  tags = {
    Name        = "DevOps exam bucket"
    Environment = "Dev"
  }
}

resource "aws_s3_bucket_website_configuration" "web-config" {
  bucket =    aws_s3_bucket.bucket.id

  index_document {
    suffix = "index.html"
  }
}

resource "aws_s3_bucket_acl" "bucket_acl" {
  bucket = aws_s3_bucket.bucket.id
  acl    = "public-read"
}

resource "aws_s3_bucket_public_access_block" "example" {
  bucket = aws_s3_bucket.example.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

 output "ec2_global_ips" {
  value = ["${aws_instance.app_server.*.public_ip}"]
}

output "s3_website_url" {
  value = aws_s3_bucket.bucket.bucket
}
