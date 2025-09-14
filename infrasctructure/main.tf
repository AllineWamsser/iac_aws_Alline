terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "5.81.0"
    }
  }
}

provider "aws" {
  region = var.region
}

data "aws_ami""amazon_linux"{
  most_recent = true
  owners = ["amazon"]

  filter {
    name = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }

  filter {
    name = "virtualization-type"
    values = ["hvm"]
  }
}

# Key Pair

resource "aws_key_pair" "grocery_key" {
  key_name   = "grocerymate-key"
  public_key = file(var.public_key)
}

# Security Group for EC2

resource "aws_security_group" "grocery_sg" {
  name        = "${var.project_name}-sg"
  description = "Allow HTTP and SSH"
  vpc_id      = var.vpc_id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-sg"
  }
}


# IAM Role + Instance Profile

resource "aws_iam_role" "grocery_ec2_role" {
  name = "${var.project_name}-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      },
    ]
  })
}

resource "aws_iam_role_policy_attachment" "s3_access_policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3FullAccess"
  role       = aws_iam_role.grocery_ec2_role.name
}

resource "aws_iam_instance_profile" "grocery_instance_profile" {
  name = "${var.project_name}-instance-profile"
  role = aws_iam_role.grocery_ec2_role.name
}


# Launch Template for EC2

resource "aws_launch_template" "grocery_launch_template" {
  name_prefix   = "${var.project_name}-lt-"
  image_id      = data.aws_ami.amazon_linux.id
  instance_type = var.instance_type

  key_name = aws_key_pair.grocery_key.key_name

  iam_instance_profile {
    name = aws_iam_instance_profile.grocery_instance_profile.name
  }

  vpc_security_group_ids = [aws_security_group.grocery_sg.id]

  user_data = filebase64("user_data.sh")

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = "${var.project_name}-ec2"
    }
  }
}


# Auto Scaling Group

resource "aws_autoscaling_group" "grocery_asg" {
  name               = "${var.project_name}-asg"
  max_size           = 3
  min_size           = 1
  desired_capacity   = 1
  vpc_zone_identifier = var.public_subnets

  launch_template {
    id      = aws_launch_template.grocery_launch_template.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "${var.project_name}-asg-instance"
    propagate_at_launch = true
  }
}


# Security Group for ALB

resource "aws_security_group" "alb_sg" {
  name   = "${var.project_name}-alb-sg"
  vpc_id = var.vpc_id

  ingress {
    description = "Allow HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-alb-sg"
  }
}


# Application Load Balancer

resource "aws_lb" "app_alb" {
  name               = "${var.project_name}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_sg.id]
  subnets            = var.public_subnets

  tags = {
    Name = "${var.project_name}-alb"
  }
}


# Target Group

resource "aws_lb_target_group" "app_tg" {
  name     = "${var.project_name}-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = var.vpc_id

  health_check {
    path                = "/"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
    matcher             = "200-399"
  }

  tags = {
    Name = "${var.project_name}-tg"
  }
}


# Listener ALB

resource "aws_lb_listener" "app_listener" {
  load_balancer_arn = aws_lb.app_alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app_tg.arn
  }
}


# S3 Bucket

resource "random_id" "suffix" {
  byte_length = 4
}

resource "aws_s3_bucket" "grocery_bucket" {
  bucket = "${var.project_name}-bucket-${random_id.suffix.hex}"

  tags = {
    Name = "${var.project_name}-bucket"
  }
}


resource "aws_s3_bucket_versioning" "grocery_bucket_versioning" {
  bucket = aws_s3_bucket.grocery_bucket.id
  versioning_configuration {
    status = "Enabled"
  }
}


# RDS (PostgreSQL)

resource "aws_security_group" "rds_sg" {
  name   = "${var.project_name}-rds-sg"
  vpc_id = var.vpc_id

  ingress {
    description = "Postgres Access from EC2"
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    security_groups = [aws_security_group.grocery_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-rds-sg"
  }
}

resource "aws_db_subnet_group" "grocery_db_subnet" {
  name       = "${var.project_name}-db-subnet"
  subnet_ids = var.public_subnets

  tags = {
    Name = "${var.project_name}-db-subnet"
  }
}

resource "aws_db_instance" "grocery_db" {
  identifier        = "${var.project_name}-db"
  allocated_storage = 20
  engine            = "postgres"
  #engine_version    = "16.3"
  instance_class    = "db.t3.micro"
  username          = var.db_username
  password          = var.db_password
  db_name           = "${var.project_name}_db"

  vpc_security_group_ids = [aws_security_group.rds_sg.id]
  db_subnet_group_name   = aws_db_subnet_group.grocery_db_subnet.name

  skip_final_snapshot = true

  tags = {
    Name = "${var.project_name}-rds"
  }
}