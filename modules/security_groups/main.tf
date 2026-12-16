variable "vpc_id" { type = string }
variable "environment" { type = string }

resource "aws_security_group" "alb" {
  name        = "${var.environment}-alb-sg"
  description = "ALB Security Group"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = { Name = "${var.environment}-alb-sg" }
}

resource "aws_security_group" "yugabyte" {
  name        = "${var.environment}-yugabyte-cluster-sg"
  description = "Security group for YugabyteDB cluster nodes (Master & T-Server)"
  vpc_id      = var.vpc_id

  # Internal cluster gossip and RPC ports (Master RPC: 7100, T-Server RPC: 9100, Master HTTP: 7000, T-Server HTTP: 9000)
  ingress {
    description = "Yugabyte Inter-node & Intra-cluster communication"
    from_port   = 7000
    to_port     = 9100
    protocol    = "tcp"
    self        = true
  }

  # YSQL (Postgres compatible API)
  ingress {
    description = "YSQL PostgreSQL port"
    from_port   = 5433
    to_port     = 5433
    protocol    = "tcp"
    cidr_blocks = ["10.200.0.0/16"]
  }

  # YCQL (Cassandra compatible API)
  ingress {
    description = "YCQL Cassandra port"
    from_port   = 9042
    to_port     = 9042
    protocol    = "tcp"
    cidr_blocks = ["10.200.0.0/16"]
  }

  # SSH Access for administration from bastion/private subnet
  ingress {
    description = "SSH from private subnet"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["10.200.0.0/16"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.environment}-yugabyte-sg" }
}

output "alb_sg_id" { value = aws_security_group.alb.id }
output "yugabyte_sg_id" { value = aws_security_group.yugabyte.id }
