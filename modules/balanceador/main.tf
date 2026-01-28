# Configura el Application Load Balancer (ALB) público para distribuir el tráfico
resource "aws_lb" "principal" {
  name               = "mean-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [var.id_sg_balanceador]
  subnets            = var.subredes

  tags = {
    Name = "mean-alb"
  }
}

# Define el grupo de destino (Target Group) para las instancias de la aplicación
resource "aws_lb_target_group" "app" {
  name     = "mean-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = var.id_red

  health_check {
    path                = "/"
    healthy_threshold   = 2
    unhealthy_threshold = 10
  }
}

# Asocia la instancia de la aplicación con el grupo de destino
resource "aws_lb_target_group_attachment" "app" {
  target_group_arn = aws_lb_target_group.app.arn
  target_id        = var.id_instancia_app
  port             = 80
}

# Configura el listener del ALB para redirigir el tráfico entrante al grupo de destino
resource "aws_lb_listener" "front_end" {
  load_balancer_arn = aws_lb.principal.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app.arn
  }
}


