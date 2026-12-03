data "aws_vpc" "default" {
  default = true
}

# Ubuntu 24.04 LTS (Canonical)
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd*/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# ---------- Security group ----------
resource "aws_security_group" "api" {
  name_prefix = "${var.project_name}-sg-"
  description = "AguaFix: SSH y HTTP"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = var.ssh_allowed_cidrs
  }

  ingress {
    description = "HTTP (API)"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Salida libre"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  lifecycle {
    create_before_destroy = true
  }
}

# ---------- Key pair (la llave privada se guarda en un .pem local ignorado por Git) ----------
resource "tls_private_key" "ssh" {
  algorithm = "ED25519"
}

resource "aws_key_pair" "this" {
  key_name   = "${var.project_name}-key"
  public_key = tls_private_key.ssh.public_key_openssh
}

resource "local_sensitive_file" "private_key" {
  content         = tls_private_key.ssh.private_key_openssh
  filename        = "${path.module}/${var.project_name}-key.pem"
  file_permission = "0600"
}

# ---------- IP fija (para que el dominio de No-IP no cambie al reiniciar) ----------
resource "aws_eip" "api" {
  domain = "vpc"

  tags = {
    Name = "${var.project_name}-eip"
  }
}

# ---------- Instancia EC2 ----------
resource "aws_instance" "api" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  key_name               = aws_key_pair.this.key_name
  vpc_security_group_ids = [aws_security_group.api.id]
  iam_instance_profile   = aws_iam_instance_profile.ec2.name

  # Si cambia el user_data se recrea la instancia (el script solo corre en el primer arranque)
  user_data_replace_on_change = true

  # replace(..., "\r", "") quita los retornos de carro de Windows (CRLF) que romperian el script en Linux
  user_data = replace(templatefile("${path.module}/user_data.sh.tftpl", {
    env_b64       = base64encode(replace(templatefile("${path.module}/env.tftpl", local.env_values), "\r", ""))
    compose_b64   = base64encode(replace(file("${path.module}/files/compose.yaml"), "\r", ""))
    noip_auth_b64 = base64encode("${var.noip_username}:${var.noip_password}")
    noip_hostname = var.noip_hostname
    public_ip     = aws_eip.api.public_ip
    contact_email = var.maintenance_crew_email
  }), "\r", "")

  # hop limit 2: permite que el contenedor de la API lea las credenciales del rol IAM
  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 2
  }

  root_block_device {
    volume_size = 20
    volume_type = "gp3"
  }

  tags = {
    Name = "${var.project_name}-api"
  }
}

resource "aws_eip_association" "api" {
  instance_id   = aws_instance.api.id
  allocation_id = aws_eip.api.id
}

locals {
  env_values = {
    db_name                = var.db_name
    db_username            = var.db_username
    db_password            = var.db_password
    mail_host              = var.mail_host
    mail_port              = var.mail_port
    mail_user              = var.mail_user
    mail_password          = var.mail_password
    mail_from              = var.mail_from
    maintenance_crew_email = var.maintenance_crew_email
    aws_region             = var.aws_region
    bucket_name            = var.bucket_name
    docker_user            = var.docker_user
    docker_image           = var.docker_image
  }
}
