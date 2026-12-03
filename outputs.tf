output "instance_public_ip" {
  description = "IP publica fija (Elastic IP) del servidor"
  value       = aws_eip.api.public_ip
}

output "api_url" {
  description = "URL de la API con el dominio de No-IP"
  value       = nonsensitive("http://${var.noip_hostname}/")
}

output "ssh_command" {
  description = "Comando para entrar por SSH"
  value       = "ssh -i ${var.project_name}-key.pem ubuntu@${aws_eip.api.public_ip}"
}

output "bucket_name" {
  description = "Bucket de S3 de las imagenes"
  value       = aws_s3_bucket.images.bucket
}
