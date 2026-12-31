resource "aws_key_pair" "server_key" {
  key_name   = "${var.env_prefix}-${var.instance_name}-${var.instance_suffix}-key"
  public_key = file(pathexpand(var.public_key))

  tags = merge(var.common_tags, {
    Name = "${var.env_prefix}-${var.instance_name}-key"
  })
}

resource "aws_instance" "server" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  availability_zone           = var.availability_zone
  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = [var.security_group_id]
  key_name                    = aws_key_pair.server_key.key_name
  associate_public_ip_address = true

  user_data = templatefile("${path.root}/${var.script_path}", {
    server_name                 = var.instance_name
    server_role                 = var.instance_name == "web-3" ? "Backup" : "Primary"
    backend_private_ips         = var.backend_private_ips
    backend_health_check_script = file("${path.root}/scripts/backend-health-check.sh")
  })

  user_data_replace_on_change = true
  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  tags = merge(var.common_tags, {
    Name = "${var.env_prefix}-${var.instance_name}"
  })
}
