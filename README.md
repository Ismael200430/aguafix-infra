# AguaFix - Infraestructura (Terraform)

Crea en AWS todo lo necesario para publicar la API de AguaFix. **No se crea nada a mano en la consola.**

| Recurso | Archivo |
|---|---|
| Security group (22 y 80), key pair, Elastic IP, instancia EC2 con `user_data` | `main.tf`, `user_data.sh.tftpl` |
| Bucket de S3 para las imagenes (lectura publica) | `s3.tf` |
| Rol IAM de la EC2 (solo `s3:PutObject` al bucket; sin llaves en el servidor) | `iam.tf` |
| Variables / outputs / ejemplo de tfvars | `variables.tf`, `outputs.tf`, `terraform.tfvars.example` |

El `user_data` instala Docker, escribe `/opt/aguafix/.env` y `compose.yaml` (API + PostgreSQL con la imagen de Docker Hub),
actualiza el hostname de No-IP con la IP fija del servidor y levanta todo con `docker compose up -d`.

## Antes de empezar

1. **Terraform** instalado (`terraform -version`) y **AWS CLI** configurado (`aws configure`) con un usuario IAM
   (no uses llaves del usuario root). Ese usuario necesita permisos de EC2, S3 e IAM.
2. **La imagen ya publicada en Docker Hub**: haz primero un push a `main` del repo de la API.
3. **No-IP**: crea tu hostname en noip.com (por ejemplo `aguafix-equipo1.ddns.net`) y una **DDNS Key**
   (Dynamic DNS -> DDNS Keys); su usuario y contraseña son los de las variables `noip_*`.
4. Contraseña de aplicacion de Gmail para `mail_password`.

## Uso

```bash
cp terraform.tfvars.example terraform.tfvars   # llena los valores reales
terraform init
terraform plan
terraform apply
```

Al terminar, `terraform output` muestra la IP, la URL con el dominio y el comando SSH.
La llave privada queda en `aguafix-key.pem` (ignorada por Git).

## Secrets que hay que crear en el repo de la API (GitHub -> Settings -> Secrets -> Actions)

| Secret | Valor |
|---|---|
| `DOCKER_USER` | Usuario de Docker Hub |
| `DOCKER_PASSWORD` | Access Token de Docker Hub |
| `EC2_HOST` | La IP (`terraform output instance_public_ip`) |
| `EC2_SSH_KEY` | Contenido completo de `aguafix-key.pem` |

## Verificar

- `http://<hostname-noip>/` debe responder `{"name":"AguaFix API","status":"ok",...}`.
- Si algo falla: `ssh -i aguafix-key.pem ubuntu@<ip>` y revisar `/var/log/cloud-init-output.log`,
  `/var/log/noip-update.log` y `cd /opt/aguafix && docker compose logs`.

## Destruir (despues de la fecha del examen)

```bash
terraform destroy
```

## Notas de seguridad

- `terraform.tfvars`, `*.tfstate` y `*.pem` **nunca** se suben a Git (ya estan en `.gitignore`). El state contiene los secretos.
- El `user_data` guarda las credenciales en el servidor en `/opt/aguafix/.env` (permiso 600). Para un entorno real
  se usaria AWS Secrets Manager / SSM Parameter Store.
- El puerto 22 queda abierto porque GitHub Actions no tiene IP fija; solo se entra con la llave.
