variable "environment" { type = string }
variable "vpc_id" { type = string }
variable "public_subnet_ids" { type = list(string) }
variable "alb_sg_id" { type = string }

resource "aws_lb" "external" {
  name               = "${var.environment}-yb-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [var.alb_sg_id]
  subnets            = var.public_subnet_ids

  enable_deletion_protection = true
  tags = { Name = "${var.environment}-yb-alb" }
}

output "alb_dns_name" { value = aws_lb.external.dns_name }
