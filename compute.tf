# =============================================================================
# Cómputo Elástico: ALB, Target Group, Launch Template y Auto Scaling Group
# =============================================================================

# AMI oficial Amazon Linux 2023
data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "state"
    values = ["available"]
  }
}

# Application Load Balancer
resource "aws_lb" "backend" {
  name               = "alb-vacacionalpag"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets            = [aws_subnet.public_a.id, aws_subnet.public_b.id]

  tags = {
    Name = "alb-vacacionalpag"
  }
}

resource "aws_lb_target_group" "backend" {
  name     = "tg-backend-vacacionalpag"
  port     = 8080
  protocol = "HTTP"
  vpc_id   = aws_vpc.main.id

  health_check {
    path                = "/health"
    interval            = 15
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 3
    matcher             = "200"
  }

  tags = {
    Name = "tg-backend-vacacionalpag"
  }
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.backend.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.backend.arn
  }
}

# User Data Template con configuración Multi-Cloud
locals {
  user_data = <<-EOF
              #!/bin/bash
              dnf update -y
              dnf install -y nodejs git amazon-cloudwatch-agent
              mkdir -p /app
              cd /app
              git clone https://github.com/EddigarCuello/course-backend.git .
              npm install --omit=dev

              cat <<EOC > .env
              PORT=8080
              DATABASE_URL=postgresql://${var.db_username}:${var.db_password}@${aws_db_instance.postgres.endpoint}/${aws_db_instance.postgres.db_name}
              DB_SSL=true
              JWT_SECRET=${var.jwt_secret}
              ADMIN_EMAIL=admin@course.com
              ADMIN_PASSWORD=AdminSecurePass2026!
              S3_BUCKET_NAME=${data.aws_s3_bucket.uploads.id}
              AWS_REGION=${var.aws_region}
              CLIENT_URL=http://${data.aws_s3_bucket.frontend.website_endpoint}
              # Variables Multi-Cloud para Auditoría OCR
              GCP_VISION_API_KEY=${var.gcp_vision_api_key}
              AZURE_VISION_ENDPOINT=${var.azure_vision_endpoint}
              AZURE_VISION_KEY=${var.azure_vision_key}
              EOC

              cat <<'EOCW' > /opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json
              {
                "logs": {
                  "logs_collected": {
                    "files": {
                      "collect_list": [
                        {
                          "file_path": "/var/log/app.log",
                          "log_group_name": "${aws_cloudwatch_log_group.app_logs.name}",
                          "log_stream_name": "{instance_id}"
                        }
                      ]
                    }
                  }
                }
              }
              EOCW
              /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl -a fetch-config -m ec2 -s -c file:/opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json || true

              npm run db:migrate || true
              npm run db:create-admin || true
              npm run db:seed || true
              nohup npm start > /var/log/app.log 2>&1 &
              EOF
}

# Launch Template para EC2 (compatible con LabInstanceProfile de AWS Academy)
resource "aws_launch_template" "backend" {
  name_prefix   = "lt-vacacionalpag-"
  image_id      = data.aws_ami.al2023.id
  instance_type = "t3.micro"

  vpc_security_group_ids = [aws_security_group.backend.id]

  iam_instance_profile {
    name = "LabInstanceProfile"
  }

  user_data = base64encode(local.user_data)

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = "Backend-ASG-VacacionalPag"
      Capa = "backend"
    }
  }

  lifecycle {
    create_before_destroy = true
  }
}

# Auto Scaling Group Multi-AZ (Capacidad Elástica para Semanas Pico)
resource "aws_autoscaling_group" "backend" {
  name_prefix         = "asg-vacacionalpag-"
  vpc_zone_identifier = [aws_subnet.private_app_a.id, aws_subnet.private_app_b.id]
  target_group_arns   = [aws_lb_target_group.backend.arn]

  min_size         = 2
  max_size         = 4
  desired_capacity = 2

  health_check_type         = "ELB"
  health_check_grace_period = 300

  launch_template {
    id      = aws_launch_template.backend.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "Backend-ASG-VacacionalPag"
    propagate_at_launch = true
  }
}

# Política de Auto Escalado por CPU (Target Tracking 70%)
resource "aws_autoscaling_policy" "cpu_target" {
  name                   = "cpu-target-tracking-70"
  autoscaling_group_name = aws_autoscaling_group.backend.name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    target_value = 70.0
  }
}
