variable "environment" { type = string }
variable "vpc_id" { type = string }
variable "subnet_ids" { type = list(string) }
variable "security_group_ids" { type = list(string) }
variable "instance_type" { type = string }
variable "cluster_size" { type = number }

data "aws_ami" "ubuntu" {
  most_recent = true
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
  aws_account_id = "099720109477" # Canonical
}

# Provision distributed EC2 instances across subnets for Raft replication across AZs
resource "aws_instance" "yugabyte_node" {
  count                  = var.cluster_size
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  subnet_id              = var.subnet_ids[count.index % length(var.subnet_ids)]
  vpc_security_group_ids = var.security_group_ids
  
  root_block_device {
    volume_size           = 200
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = false
  }

  user_data = <<-EOF
              #!/bin/bash
              echo "Initializing YugabyteDB Node ${count.index + 1}..."
              apt-get update -y
              apt-get install -y python3 curl wget ntp
              # Enterprise automated installation hooks for YugabyteDB
              EOF

  tags = {
    Name        = "${var.environment}-yugabyte-node-${count.index + 1}"
    Role        = "Yugabyte-DB-Node"
    Cluster     = "production-yb-cluster"
  }
}

output "node_private_ips" { value = aws_instance.yugabyte_node[*].private_ip }
