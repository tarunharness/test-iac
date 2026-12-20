terraform {
  required_version = ">= 1.5"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

variable "region" {
  type    = string
  default = "ap-south-1"
}

# S3 bucket names are globally unique; change this if it is already taken.
variable "bucket_name" {
  type    = string
  default = "pricing-poc-logs-bucket-tarun"
}

provider "aws" {
  region = var.region
}

# ---- S3 ----
resource "aws_s3_bucket" "logs" {
  bucket = var.bucket_name
}

# ---- SQS ----
resource "aws_sqs_queue" "orders" {
  name                      = "pricing-poc-orders-queue"
  message_retention_seconds = 345600
}

# ---- EC2 (2 x t3.medium) ----
data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023*-x86_64"]
  }
}

resource "aws_instance" "api" {
  count         = 2
  ami           = data.aws_ami.al2023.id
  instance_type = "t3.medium"

  root_block_device {
    volume_size = 20
    volume_type = "gp3"
  }

  tags = {
    Name = "pricing-poc-api-${count.index}"
  }
}
