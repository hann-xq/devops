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

resource "aws_key_pair" "generetad_key" {
  key_name   = "keys"
  public_key = tls_private_key.pk.public_key_openssh

  provisioner "local-exec" {
    command = "echo '${tls_private_key.pk.private_key_pem}' > ./key.pem"
  }

}

resource "aws_autoscaling_group" "ag_exam" {
  name                      = "ag-exam"
  max_size                  = 2
  min_size                  = 2
  health_check_grace_period = 300
  target_group_arns = [aws_lb_target_group.web_tg.arn]  
  health_check_type = "ELB"
  desired_capacity          = 2
  force_delete              = true
  vpc_zone_identifier       = [for s in aws_subnet.subnets:s.id]
  

  launch_template {
    id = aws_launch_template.instance.id
    version = "$Latest"
  }
  
   tag {
    key                 = "Autoscaling-group"
    value               = "Autoscalling"
    propagate_at_launch = true
  }

}

 resource "aws_launch_template" "instance" {
  name_prefix   = "app_instance"
  image_id           = "ami-0f9de6e2d2f067fca"
  instance_type = "t2.micro"
  key_name = aws_key_pair.generetad_key.key_name

  user_data = base64encode(file("userdata.tpl"))

  network_interfaces {
    associate_public_ip_address = true  
    security_groups             = [aws_security_group.web_sg_exam.id]
  }

   tags = {
    Name = "MyServer"
   }
 }

 # First add this data source to find instances created by your ASG
data "aws_instances" "asg_instances" {
  filter {
    name   = "tag:aws:autoscaling:groupName"
    values = [aws_autoscaling_group.ag_exam.name]
  }
  depends_on = [aws_autoscaling_group.ag_exam]
}

 resource "aws_s3_bucket" "bucket" {
  bucket = "devops-quynh-ivana-bucket"

  tags = {
    Name        = "DevOps-exam-bucket"
  }
}

resource "aws_s3_bucket_ownership_controls" "ownership" {
  bucket = aws_s3_bucket.bucket.id
  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

resource "aws_s3_bucket_public_access_block" "publiceaccess" {
  bucket = aws_s3_bucket.bucket.id
  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

resource "aws_s3_bucket_acl" "bucket_acl" {
  depends_on = [
    aws_s3_bucket_ownership_controls.ownership,
  ]

  bucket = aws_s3_bucket.bucket.id
  acl    = "public-read"
}

resource "aws_s3_bucket_website_configuration" "example" {
  bucket = aws_s3_bucket.bucket.id

  index_document {
    suffix = "index.html"
  }
}

resource "aws_s3_bucket_policy" "public_read_access" {
  bucket = aws_s3_bucket.bucket.id
  policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
   "Principal": "*",
      "Action": [ "s3:GetObject" ],
      "Resource": [
        "${aws_s3_bucket.bucket.arn}",
        "${aws_s3_bucket.bucket.arn}/*"
      ]
    }
  ]
}
EOF
}

output "ec2_global_ips" {
  value = data.aws_instances.asg_instances.public_ips
}

 resource "aws_autoscaling_policy" "ag_policy" {
  name                   = "cpu-scale-out-policy"
  policy_type            = "TargetTrackingScaling"
  autoscaling_group_name = aws_autoscaling_group.ag_exam.name
  
   target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }

    target_value = 5.0
  }
}

resource "aws_lb" "web_alb" {
  name               = "web-alb-tf"
  internal           = false  
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_sg.id]
  subnets            = [for s in aws_subnet.subnets : s.id] 

  tags = {
    Name = "web-alb"
  }
}

resource "aws_security_group" "alb_sg" {
  name        = "alb-sg-tf"
  description = "Allow HTTP/HTTPS traffic to ALB"
  vpc_id      = aws_vpc.vpc_exam.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  
  }

  ingress {
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  
  }

   ingress {
    from_port   = 8000
    to_port     = 8000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_lb_target_group" "web_tg" {
  name     = "web-tg-tf"
  port     = 8080  
  protocol = "HTTP"
  vpc_id   = aws_vpc.vpc_exam.id

  health_check {
    path                = "/"  
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
    matcher             = "200-399"  
  }
}

resource "aws_lb_listener" "web_listener" {
  load_balancer_arn = aws_lb.web_alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.web_tg.arn
  }
}

resource "aws_db_instance" "database" {
  allocated_storage    = 20
  storage_type = "gp2"
  db_name              = "laravel"
  engine               = "postgres"
  engine_version       = "12"
  instance_class       = "db.t3.micro"
  
  username             = "postgres"
  password             = "password"
  multi_az                    = true
  skip_final_snapshot  = true
  vpc_security_group_ids = [aws_security_group.db_sg.id] 
  db_subnet_group_name = aws_db_subnet_group.subnets_db.name 
  }


resource "aws_db_subnet_group" "subnets_db" {
  name       = "subnet-gr1"
  subnet_ids = [for s in aws_subnet.subnets : s.id]

  tags = {
    Name = "My DB Subnet Group"
  }
}

resource "aws_security_group" "db_sg" {
  name        = "rds_sg"
  vpc_id      = aws_vpc.vpc_exam.id

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    security_groups = [aws_security_group.web_sg_exam.id] 
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

output "rds_endpoint" {
  value = aws_db_instance.database.endpoint
}

output "rds_hostname" {
  value       = split(":", aws_db_instance.database.endpoint)[0] 
  description = "RDS hostname only"
}