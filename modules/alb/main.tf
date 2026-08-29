resource "aws_lb" "ALB" {
  name               = "application-alb"
  internal           = false
  load_balancer_type = "application"

  security_groups = [var.alb_security_group_id]
  subnets         = var.public_subnet_ids

  enable_deletion_protection = true

  tags = {
    Name = "${var.project_name}-alb"
  }
}


resource "aws_lb_target_group" "ALB-Tg" {
  name     = "${var.project_name}-tg"
  port     = 8002
  protocol = "HTTP"
  vpc_id   = var.vpc_id

  health_check {
    enabled  = true
    protocol = "HTTP"
    path     = "/"
    port     = "8000"
  }

  tags = {
    Name = "${var.project_name}-tg"
  }
}


resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.ALB.arn

  port     = 80
  protocol = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.ALB-Tg.arn
  }
}
