# 🐳 Arquitectura Cloud: NGINX + Flask + PostgreSQL

[![Docker](https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white)](https://www.docker.com/)
[![Flask](https://img.shields.io/badge/Flask-000000?style=for-the-badge&logo=flask&logoColor=white)](https://flask.palletsprojects.com/)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-316192?style=for-the-badge&logo=postgresql&logoColor=white)](https://www.postgresql.org/)
[![NGINX](https://img.shields.io/badge/NGINX-009639?style=for-the-badge&logo=nginx&logoColor=white)](https://nginx.org/)

Simulación completa de arquitectura de microservicios Cloud con NGINX como reverse proxy, Flask como backend y PostgreSQL como base de datos, todo orquestado con Docker Compose.

---

## 📋 Tabla de Contenidos

- [Descripción](#-descripción)
- [Arquitectura](#️-arquitectura)
- [Tecnologías](#-tecnologías)
- [Requisitos Previos](#-requisitos-previos)
- [Instalación](#-instalación)
- [Uso](#-uso)
- [Estructura del Proyecto](#-estructura-del-proyecto)
- [Comandos Útiles](#-comandos-útiles)
- [Configuración](#️-configuración)
- [Buenas Prácticas](#-buenas-prácticas)
- [Solución de Problemas](#-solución-de-problemas)
- [Contribución](#-contribución)
- [Autor](#-autor)
- [Licencia](#-licencia)

---

## 📖 Descripción

Este proyecto implementa una arquitectura de microservicios completa que simula un entorno de producción cloud, utilizando contenedores Docker para aislar cada servicio y facilitar el despliegue.

### Características principales:

- ✅ **Arquitectura de microservicios**: Cada componente corre en su propio contenedor
- ✅ **Reverse Proxy con NGINX**: Manejo eficiente de peticiones HTTP
- ✅ **Backend en Flask**: API REST desarrollada en Python
- ✅ **Base de datos PostgreSQL**: Persistencia de datos con volúmenes Docker
- ✅ **Orquestación con Docker Compose**: Gestión simplificada de múltiples contenedores
- ✅ **Variables de entorno**: Configuración segura mediante variables de entorno
- ✅ **Volúmenes persistentes**: Los datos sobreviven al reinicio de contenedores

---

## 🏗️ Arquitectura

```
┌─────────────────┐
│   Cliente       │
│   (Navegador)   │
└────────┬────────┘
         │
         │ HTTP Request (localhost:8080)
         ↓
┌─────────────────┐
│   NGINX         │ ← Puerto 8080 (host) → Puerto 80 (container)
│  Reverse Proxy  │
└────────┬────────┘
         │
         │ Proxy pass → app:5000
         ↓
┌─────────────────┐
│   Flask App     │ ← Puerto 5000 (internal)
│   Backend API   │
└────────┬────────┘
         │
         │ psycopg2 connection
         ↓
┌─────────────────┐
│  PostgreSQL     │ ← Puerto 5432 (internal)
│   Database      │
└─────────────────┘
         │
         ↓
    [Volumen: pgdata]
```

### Flujo de datos:

1. El **cliente** hace una petición HTTP a `http://localhost:8080`
2. **NGINX** recibe la petición y la redirige al servicio Flask
3. **Flask** procesa la petición y se conecta a PostgreSQL
4. **PostgreSQL** responde con los datos solicitados
5. **Flask** devuelve la respuesta a NGINX
6. **NGINX** envía la respuesta final al cliente

---

## 🚀 Tecnologías

| Tecnología | Versión | Uso |
|------------|---------|-----|
| **Docker** | 20.10+ | Contenedorización |
| **Docker Compose** | 3.8+ | Orquestación de contenedores |
| **Python** | 3.10 | Lenguaje de programación |
| **Flask** | 2.x | Framework web |
| **PostgreSQL** | 15 | Base de datos relacional |
| **NGINX** | Alpine | Servidor web y reverse proxy |
| **psycopg2** | Latest | Adaptador PostgreSQL para Python |

---

## ⚙️ Requisitos Previos

Antes de comenzar, asegúrate de tener instalado:

### Para Arch Linux:

```bash
# Instalar Docker
sudo pacman -S docker docker-compose

# Habilitar e iniciar el servicio Docker
sudo systemctl start docker
sudo systemctl enable docker

# Añadir tu usuario al grupo docker (opcional, evita usar sudo)
sudo usermod -aG docker $USER
# Cerrar sesión y volver a entrar para que los cambios tengan efecto
```

### Para otras distribuciones:

Consulta la [documentación oficial de Docker](https://docs.docker.com/engine/install/)

---

## 📥 Instalación

### Método 1: Clonar el repositorio (Recomendado)

```bash
# Clonar el repositorio
git clone https://github.com/JaimeCordero26/practica-arquitectura-Cloud.git

# Entrar al directorio del proyecto
cd practica-arquitectura-Cloud

# Verificar que Docker esté corriendo
sudo systemctl status docker

# Construir y ejecutar los contenedores
docker-compose up --build --no-cache
```

### Método 2: Instalación manual

<details>
<summary>Click para ver los pasos detallados</summary>

1. **Crear estructura de carpetas:**

```bash
mkdir -p arquitectura-cloud/{app,nginx,postgres}
cd arquitectura-cloud
```

2. **Crear archivo `app/app.py`:**

```bash
micro app/app.py
```

```python
from flask import Flask
import os
import psycopg2

app = Flask(__name__)

@app.route('/')
def index():
    try:
        conn = psycopg2.connect(
            dbname=os.environ['POSTGRES_DB'],
            user=os.environ['POSTGRES_USER'],
            password=os.environ['POSTGRES_PASSWORD'],
            host='postgres',
            port=5432
        )
        return "Conexión a PostgreSQL exitosa"
    except Exception as e:
        return f"Error: {e}"

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000)
```

3. **Crear archivo `app/Dockerfile`:**

```bash
micro app/Dockerfile
```

```dockerfile
FROM python:3.10-slim
WORKDIR /app
COPY . .
RUN pip install flask psycopg2-binary
EXPOSE 5000
CMD ["python", "app.py"]
```

4. **Crear archivo `nginx/default.conf`:**

```bash
micro nginx/default.conf
```

```nginx
server {
    listen 80;
    location / {
        proxy_pass http://app:5000;
    }
}
```

5. **Crear archivo `nginx/Dockerfile`:**

```bash
micro nginx/Dockerfile
```

```dockerfile
FROM nginx:alpine
COPY default.conf /etc/nginx/conf.d/default.conf
```

6. **Crear archivo `postgres/init.sql`:**

```bash
micro postgres/init.sql
```

```sql
-- Script de inicialización opcional
CREATE TABLE IF NOT EXISTS test_table (
    id SERIAL PRIMARY KEY,
    mensaje VARCHAR(255)
);

INSERT INTO test_table (mensaje) VALUES ('Arquitectura Cloud funcionando!');
```

7. **Crear archivo `docker-compose.yml`:**

```bash
micro docker-compose.yml
```

```yaml
version: '3.8'
services:
  app:
    build: ./app
    environment:
      - POSTGRES_DB=practica
      - POSTGRES_USER=admin
      - POSTGRES_PASSWORD=admin123
    depends_on:
      - postgres

  postgres:
    image: postgres:15
    restart: always
    environment:
      - POSTGRES_DB=practica
      - POSTGRES_USER=admin
      - POSTGRES_PASSWORD=admin123
    volumes:
      - pgdata:/var/lib/postgresql/data
      - ./postgres/init.sql:/docker-entrypoint-initdb.d/init.sql

  nginx:
    build: ./nginx
    ports:
      - "8080:80"
    depends_on:
      - app

volumes:
  pgdata:
```

</details>

---

## 🎯 Uso

### Iniciar la aplicación

```bash
# Construir y ejecutar en modo attached (ver logs en tiempo real)
docker-compose up --build --no-cache

# O ejecutar en modo detached (segundo plano)
docker-compose up --build --no-cache -d
```

### Probar la aplicación

Abre tu navegador web y visita:

```
http://localhost:8080
```

Deberías ver el mensaje: **"Conexión a PostgreSQL exitosa"** ✅

### Detener la aplicación

```bash
# Detener los contenedores
docker-compose down

# Detener y eliminar los volúmenes (CUIDADO: elimina los datos)
docker-compose down -v
```

---

## 📁 Estructura del Proyecto

```
practica-arquitectura-Cloud/
│
├── app/                          # Aplicación Flask
│   ├── app.py                    # Código principal de la aplicación
│   └── Dockerfile                # Dockerfile para Flask
│
├── nginx/                        # Configuración de NGINX
│   ├── default.conf              # Configuración del reverse proxy
│   └── Dockerfile                # Dockerfile para NGINX
│
├── postgres/                     # Configuración de PostgreSQL
│   └── init.sql                  # Script de inicialización de BD
│
├── docker-compose.yml            # Orquestación de servicios
├── README.md                     # Documentación del proyecto
└── .gitignore                    # Archivos ignorados por Git
```

### Descripción de archivos:

| Archivo | Descripción |
|---------|-------------|
| `app/app.py` | Aplicación Flask que se conecta a PostgreSQL y expone una API REST |
| `app/Dockerfile` | Define cómo construir la imagen Docker de Flask |
| `nginx/default.conf` | Configuración del reverse proxy NGINX |
| `nginx/Dockerfile` | Define cómo construir la imagen Docker de NGINX |
| `postgres/init.sql` | Script SQL que se ejecuta al inicializar la base de datos |
| `docker-compose.yml` | Define todos los servicios, redes y volúmenes |

---

## 🔧 Comandos Útiles

### Gestión de contenedores

```bash
# Ver contenedores en ejecución
docker ps

# Ver todos los contenedores (incluyendo detenidos)
docker ps -a

# Ver logs de todos los servicios
docker-compose logs -f

# Ver logs de un servicio específico
docker-compose logs -f app
docker-compose logs -f nginx
docker-compose logs -f postgres

# Reiniciar un servicio específico
docker-compose restart app

# Detener un servicio específico
docker-compose stop app

# Eliminar todos los contenedores detenidos
docker container prune
```

### Acceso a contenedores

```bash
# Entrar al contenedor de Flask
docker-compose exec app bash

# Entrar al contenedor de PostgreSQL
docker-compose exec postgres bash

# Conectarse a la base de datos PostgreSQL
docker-compose exec postgres psql -U admin -d practica
```

### Consultas SQL directas

```bash
# Ejecutar una consulta SQL desde la terminal
docker-compose exec postgres psql -U admin -d practica -c "SELECT * FROM test_table;"

# Ver todas las bases de datos
docker-compose exec postgres psql -U admin -l
```

### Gestión de imágenes

```bash
# Ver imágenes Docker
docker images

# Eliminar imágenes sin usar
docker image prune

# Reconstruir un servicio específico
docker-compose build app

# Reconstruir todos los servicios
docker-compose build --no-cache
```

### Limpieza del sistema

```bash
# Eliminar todo lo que no se está usando (CUIDADO)
docker system prune -a --volumes

# Ver uso de espacio en disco
docker system df
```

---

## ⚙️ Configuración

### Variables de entorno

Las credenciales de la base de datos están definidas en `docker-compose.yml`:

```yaml
environment:
  - POSTGRES_DB=practica
  - POSTGRES_USER=admin
  - POSTGRES_PASSWORD=admin123
```

### Cambiar el puerto de NGINX

Por defecto, NGINX escucha en el puerto 8080. Para cambiarlo, modifica en `docker-compose.yml`:

```yaml
nginx:
  ports:
    - "TU_PUERTO:80"  # Cambia TU_PUERTO por el puerto deseado
```

### Configuración de PostgreSQL

Para modificar la configuración de PostgreSQL, edita el archivo `postgres/init.sql` o añade archivos `.sql` adicionales en la carpeta `postgres/`.

---

## ✅ Buenas Prácticas

Este proyecto implementa las siguientes buenas prácticas de desarrollo con Docker:

### 1. **Separación de responsabilidades**
- Cada servicio corre en su propio contenedor
- Arquitectura de microservicios desacoplada

### 2. **Variables de entorno**
- Credenciales y configuración mediante variables de entorno
- No hay contraseñas en el código fuente

### 3. **Volúmenes persistentes**
- Los datos de PostgreSQL persisten aunque se eliminen los contenedores
- Uso de volúmenes nombrados para mejor gestión

### 4. **Networking**
- Los contenedores se comunican por nombre de servicio
- Red interna automática creada por Docker Compose

### 5. **Inicialización automática**
- Script SQL ejecutado automáticamente al crear la base de datos
- Configuración reproducible

### 6. **Imágenes optimizadas**
- Uso de imágenes oficiales y ligeras (Alpine)
- Multi-stage builds implícitos

### 7. **Orden de dependencias**
- Uso de `depends_on` para gestionar el orden de inicio
- PostgreSQL se inicia antes que Flask

---

## 🐛 Solución de Problemas

### Docker no está corriendo

```bash
# Verificar estado de Docker
sudo systemctl status docker

# Iniciar Docker
sudo systemctl start docker

# Habilitar Docker al inicio
sudo systemctl enable docker
```

### Puerto 8080 ocupado

```bash
# Ver qué está usando el puerto
sudo lsof -i :8080

# Cambiar el puerto en docker-compose.yml
ports:
  - "8081:80"  # Usar otro puerto
```

### Error de permisos

```bash
# Añadir tu usuario al grupo docker
sudo usermod -aG docker $USER

# Cerrar sesión y volver a entrar
logout
```

### Los contenedores no se comunican

```bash
# Verificar que los contenedores estén en la misma red
docker network ls
docker network inspect practica-arquitectura-cloud_default
```

### Error de conexión a PostgreSQL

```bash
# Verificar que PostgreSQL esté corriendo
docker-compose ps

# Ver logs de PostgreSQL
docker-compose logs postgres

# Reiniciar el servicio
docker-compose restart postgres
```

### Limpiar y empezar de cero

```bash
# Detener y eliminar todo
docker-compose down -v

# Limpiar el sistema Docker
docker system prune -a

# Volver a construir
docker-compose up --build --no-cache
```

### Ver qué puertos están expuestos

```bash
docker-compose ps
```

---

## 🤝 Contribución

Las contribuciones son bienvenidas. Para contribuir:

1. Haz un Fork del proyecto
2. Crea una rama para tu funcionalidad (`git checkout -b feature/NuevaFuncionalidad`)
3. Haz commit de tus cambios (`git commit -m 'Añadir nueva funcionalidad'`)
4. Haz push a la rama (`git push origin feature/NuevaFuncionalidad`)
5. Abre un Pull Request

---

## 👨‍💻 Autor

**Jaime Cordero**
- GitHub: [@JaimeCordero26](https://github.com/JaimeCordero26)
- Proyecto: [practica-arquitectura-Cloud](https://github.com/JaimeCordero26/practica-arquitectura-Cloud)

---

## 📄 Licencia

Este proyecto es de código abierto y está disponible bajo la licencia MIT.

---

## 📚 Recursos Adicionales

- [Documentación de Docker](https://docs.docker.com/)
- [Documentación de Docker Compose](https://docs.docker.com/compose/)
- [Documentación de Flask](https://flask.palletsprojects.com/)
- [Documentación de PostgreSQL](https://www.postgresql.org/docs/)
- [Documentación de NGINX](https://nginx.org/en/docs/)

---

## 🎓 Aplicaciones en la Nube

Esta arquitectura es aplicable a servicios cloud como:

- **AWS**: ECS, EKS, Fargate
- **Azure**: Container Instances, AKS
- **Google Cloud**: Cloud Run, GKE
- **DigitalOcean**: App Platform, Kubernetes

---

## 📊 Estado del Proyecto

![Status](https://img.shields.io/badge/Status-Activo-success)
![Contribuciones](https://img.shields.io/badge/Contribuciones-Bienvenidas-blue)

---

## ⭐ ¿Te gustó el proyecto?

Si este proyecto te fue útil, considera darle una ⭐ en GitHub. ¡Gracias!

---

**Última actualización:** Noviembre 2025
