

## 1. Crear el Dockerfile

En un directorio vacío, crea `Dockerfile`:

```dockerfile
FROM public.ecr.aws/amazonlinux/amazonlinux:2023-minimal
ADD https://downloads.aws.com/aws-emulator/packages/aws-emulator/LTS/latest/aws-emulator-x86_64.rpm /tmp/aws-emulator.rpm
RUN rpm -i /tmp/aws-emulator.rpm && rm /tmp/aws-emulator.rpm \
    && mkdir -p /home/emulator && chown 1000 /home/emulator
USER 1000
ENV HOME=/home/emulator EMULATOR_BIND_ADDRESS=0.0.0.0
ENTRYPOINT ["aws-emulator"]
```

> **Apple Silicon / Arm**: reemplaza `aws-emulator-x86_64.rpm` por `aws-emulator-aarch64.rpm`.

```bash
docker build -t aws-emulator .
```

## 2. Crear el directorio compartido

```bash
mkdir -p $HOME/.aws/emulator
```

En Linux, si omites esto, Docker crea el directorio como root y tu SDK no puede leerlo.

## 3. Ejecutar el contenedor

###### Con Compose


```d
services:
  aws-emulator:
    build: .
    image: aws-emulator:latest
    command: ["-p", "9297"]
    user: "${UID_GID:-1000:1000}"
    environment:
      # HOME: ${HOME}
      EMULATOR_TELEMETRY: ${EMULATOR_TELEMETRY:-on}
    ports:
      - "127.0.0.1:9297:9297"
    volumes:
      - ${HOME}/.aws/emulator:${HOME}/.aws/emulator
    mem_limit: 2g
    memswap_limit: 2g
    restart: "no"
```


###### directo

```bash
PORT=9297
docker run --rm --memory=2g --memory-swap=2g -p 127.0.0.1:$PORT:$PORT \
  -e HOME="$HOME" -v "$HOME/.aws/emulator:$HOME/.aws/emulator" \
  aws-emulator -p $PORT
```


## 4. Apuntar Terraform al emulador o AWS cli

En otra terminal (o tras `docker run` en foreground con `Ctrl-Z` + `bg`):

```bash
export AWS_ENDPOINT_URL=https://127.0.0.1:9297
export AWS_SHARED_CREDENTIALS_FILE=$HOME/.aws/emulator/9297/emulator_credentials
export AWS_CONFIG_FILE=$HOME/.aws/emulator/9297/config
export AWS_CA_BUNDLE=$HOME/.aws/emulator/9297/ca.pem
export AWS_EC2_METADATA_DISABLED=true
export AWS_DISABLE_HOST_PREFIX_INJECTION=true
export AWS_REGION=us-east-1
export AWS_DEFAULT_REGION=us-east-1
```

Y tu provider de Terraform:

```yml
provider "aws" {
  region  = "us-east-1"
  insecure = true  # certificado auto-firmado

  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true
  skip_region_validation      = true
}
```



## 5. Verificar

```bash
curl -sf --cacert ~/.aws/emulator/9297/ca.pem https://127.0.0.1:9297/__admin/health
```

Si responde, ejecuta `terraform plan` / `terraform apply`.

## 6. Limpiar

```bash
# Detener el contenedor (Ctrl-C si está en foreground, o:)
docker stop <container_id>

# Borrar la imagen si ya no la necesitas
docker rmi aws-emulator
```






# Referencia
https://docs.aws.amazon.com/emulator/latest/userguide/getting-started-docker.html
https://docs.aws.amazon.com/linux/al2023/ug/minimal-container.html
https://docs.aws.amazon.com/emulator/latest/userguide/getting-started-linux.html


