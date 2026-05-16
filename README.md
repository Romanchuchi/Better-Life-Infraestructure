# 🚀 Better Life - Infraestructura Completa del Proyecto

Este repositorio unifica la infraestructura de **microservicios** (ASIX), la configuración del proxy inverso, el contenedor de frontend estático y el backend desarrollado en Django para el proyecto **Better Life**. Todo el entorno está completamente dockerizado y securizado para entornos de producción reales o laboratorios de evaluación avanzada (como AWS Academy).

---

## 🏗️ Arquitectura del Sistema

El despliegue se organiza mediante **Docker Compose**, actuando un servidor **Nginx** como Proxy Inverso centralizado que maneja el tráfico cifrado y redirige las peticiones según el endpoint:

```
          [ Cliente (Navegador) ]
                     │
              (Puerto 80 / 443)
                     ▼
       [ Proxy Inverso (Nginx + SSL) ]
 ┌───────────────────┼───────────────────┐
 ▼                   ▼                   ▼
[/] (Frontend)  [/api/] [/admin/]   [/static/] (Estáticos)
Better-Life-Web  Better-Life-API    Servidos directamente
(Nginx Estático)  (Django Gunicorn)     por el Proxy
```

### Componentes principales:

1. **Dominio Público:** Gestionado mediante un DNS dinámico gratuito en [DuckDNS](https://www.duckdns.org/) apuntando a la IP Elástica de la instancia EC2 (`proyectobetterlife.duckdns.org`).
2. **Proxy Inverso (`proxy`):** Nginx configurado con soporte para HTTP/2 y SSL, encargado de la terminación TLS, redirección forzosa de HTTP a HTTPS y distribución de carga/rutas.
3. **Servidor Frontend (`frontend`):** Un contenedor Nginx ligero (`nginx:alpine`) aislado que expone la interfaz de usuario definitiva del proyecto, sincronizada desde el repositorio de diseño.
4. **Servidor Backend (`api`):** Core de la aplicación desarrollado en Django que expone la lógica de negocio y el panel de administración.

---

## 🚀 Guia Ràpida: Com Començar a Treballar

Si t'acabes d'unir al projecte o necessites desplegar l'entorn en una màquina nova, segueix aquests passos:

### 1. Clonar el repositori

Obre la teva terminal a la carpeta de destí i executa:

```bash
git clone https://github.com/Romanmunozsoto/Better-Life-Infraestructure.git
cd Better-Life-Infraestructure
```

### 2. Configurar l'entorn (`.env`)

> ⚠️ Per seguretat, les contrasenyes **no es pugen a GitHub**. Crea un fitxer anomenat `.env` a l'arrel del projecte amb el següent contingut:

```env
DB_NAME=betterlife_db
DB_USER=admin_better
DB_PASSWORD=Life_pass_secure
```

### 3. Desplegar amb Docker

Assegura't de tenir Docker instal·lat i llança el comandament:

```bash
sudo docker compose up -d
```

### 4. Adreces d'accés (Producció AWS)

| Servei | URL / Accés |
|---|---|
| 🌐 Web (Frontend) | http://52.90.88.152 |
| ⚙️ API (Backend) | http://52.90.88.152/api |
| 🗄️ Base de Dades | Port `5432` (PostgreSQL) |

---

## 📋 Requisitos Previos

Antes de levantar el entorno en una nueva máquina, asegúrate de contar con:

- **Docker** y **Docker Compose** instalados y actualizados.
- Una **IP Elástica** asociada a tu instancia EC2 en AWS.
- Acceso al panel de **Grupos de Seguridad de AWS** para abrir los puertos de red.
- Un **Personal Access Token (Classic)** de GitHub con alcance (`scope`) de `repo` para descargar componentes de repositorios privados.

---

## 🛠️ Guía de Configuración Paso a Paso

### 1. Configuración de Red y Seguridad (AWS)

En la consola de AWS, dentro del **Security Group** asignado a tu instancia EC2, debes abrir explícitamente las siguientes reglas de entrada (*Inbound Rules*):

- **SSH (Puerto 22):** Para tu IP de administración.
- **HTTP (Puerto 80):** Origen `0.0.0.0/0` (Cualquier lugar). Requerido para la validación inicial del certificado y redirecciones.
- **HTTPS (Puerto 443):** Origen `0.0.0.0/0` (Cualquier lugar). Requerido para el tráfico cifrado seguro (candado verde).

### 2. Generación del Certificado SSL Seguro (Let's Encrypt)

Para obtener un certificado válido y gratuito firmado por una autoridad certificadora oficial, se utiliza la imagen oficial de **Certbot** en modo independiente (*standalone*):

```bash
# 1. Detener temporalmente el proxy si está activo ocupando el puerto 80
sudo docker compose stop proxy

# 2. Solicitar el certificado oficial a Let's Encrypt
sudo docker run -it --rm -p 80:80 \
  -v "/etc/letsencrypt:/etc/letsencrypt" \
  certbot/certbot certonly --standalone \
  -d proyectobetterlife.duckdns.org \
  -m tu_correo@email.com --agree-tos --no-eff-email
```

Los certificados resultantes se guardarán de forma persistente en la ruta del host `/etc/letsencrypt/live/proyectobetterlife.duckdns.org/`.

### 3. Configuración del Proxy Inverso (`proxy/default.conf`)

El archivo de configuración de Nginx maneja de forma segura las rutas y los certificados enlazados mediante volúmenes:

```nginx
server {
    listen 80;
    server_name proyectobetterlife.duckdns.org;
    # Forzar redirección limpia a HTTPS
    return 301 https://$host$request_uri;
}

server {
    listen 443 ssl;
    server_name proyectobetterlife.duckdns.org;

    # Certificados SSL mapeados
    ssl_certificate /etc/letsencrypt/live/proyectobetterlife.duckdns.org/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/proyectobetterlife.duckdns.org/privkey.pem;

    # Enrutamiento al Frontend Estático
    location / {
        proxy_pass http://betterLife_web:80;
        proxy_set_header Host $host;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    # Enrutamiento a la API del Backend (Django)
    location /api/ {
        proxy_pass http://betterLife_api:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    # Enrutamiento al Administrador de Django
    location /admin/ {
        proxy_pass http://betterLife_api:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    # Servidor de archivos estáticos consolidados de Django (CSS/JS del Admin)
    location /static/ {
        alias /app/static/;
    }
}
```

### 4. Configuración Esencial del Backend (`settings.py`)

Para que Django funcione en este entorno seguro de producción, las siguientes variables dentro de `Better-Life-Backend/better_life_backend/settings.py` deben estar configuradas estrictamente de la siguiente forma:

```python
# Permitir peticiones entrantes desde el dominio dinámico e IPs asociadas
ALLOWED_HOSTS = ['proyectobetterlife.duckdns.org', 'localhost', '127.0.0.1', '*']

# URL pública de los estáticos (Es vital la barra diagonal inicial '/')
STATIC_URL = "/static/"

# Ruta absoluta interna donde el comando collectstatic agrupará los archivos
STATIC_ROOT = "/app/static"
```

### 5. Integración del Frontend Definitivo

Para descargar la aplicación web estática actualizada desde el repositorio privado, se clona el proyecto mediante el uso de un Personal Access Token (PAT) de GitHub:

```bash
# Clonar el frontend definitivo dentro de la estructura del proyecto
git clone https://<TU_TOKEN_GHP>@github.com/STYvel868/Better-Life-Web.git

# IMPORTANTE (Sensibilidad a Mayúsculas/Minúsculas en entornos Linux):
# Si las carpetas del diseño se subieron originalmente como CSS o JS, deben renombrarse
# obligatoriamente a minúsculas para evitar errores de carga de estilos (404 Not Found):
mv Better-Life-Web/CSS Better-Life-Web/css 2>/dev/null || true
mv Better-Life-Web/JS Better-Life-Web/js 2>/dev/null || true

# Asignar permisos correctos de lectura para que el contenedor web pueda servirlos sin restricciones
sudo chmod -R 755 Better-Life-Web
```

### 6. Orquestación del Entorno (`docker-compose.yml`)

La estructura del archivo Compose asocia correctamente las carpetas del frontend y los volúmenes del sistema de archivos estáticos consolidados:

```yaml
  frontend:
    image: nginx:alpine
    container_name: betterLife_web
    restart: always
    volumes:
      - ./Better-Life-Web:/usr/share/nginx/html:ro

  proxy:
    image: nginx:alpine
    container_name: betterLife_proxy
    restart: always
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./proxy/default.conf:/etc/nginx/conf.d/default.conf:ro
      - ./Better-Life-Backend/static:/app/static:ro
      - /etc/letsencrypt:/etc/letsencrypt:ro
    depends_on:
      - frontend
      - api
```

---

## 📅 Cronograma de Desenvolupament (8 Sprints)

### Sprint 1: Ciments i Orquestació
L'objectiu principal va ser estandarditzar l'entorn de treball per evitar conflictes de versions entre desenvolupadors:
- **Estructura de Directoris:** Organització professional de carpetes per a codi font, configuracions de servidor i persistència de dades.
- **Dockerització:** Creació del fitxer `docker-compose.yml` per gestionar contenidors lleugers basats en Alpine Linux.
- **Entorn inicial:** Desplegament d'un servidor web estàtic i una API de proves per validar la comunicació interna.

### Sprint 2: Virtualització i Control de Versions
- Configuració del repositori de GitHub per al control de versions.
- Selecció de l'entorn de desplegament inicial en entorn local.

### Sprint 3: Seguretat, Proxy i Xarxes Virtuals
Vam elevar la infraestructura a un estàndard de producció:
- **Xarxes Aïllades:** Implementació de xarxes virtuals per separar el trànsit de frontend i backend.
- **Gestió de Secrets:** Ús estricte de variables d'entorn (`.env`) i `.gitignore` per protegir dades sensibles.

### Sprint 4: Persistència i Emmagatzematge
- **Persistència Garantida:** Configuració de volums per assegurar que la informació de la base de dades sobrevisqui a reinicis del servidor.
- Resolució de conflictes de permisos en volums de Docker.

### Sprint 5: Disseny Avançat de la Base de Dades (ERD)
- Creació del model de dades detallat per a la gestió de salut, entrenaments i fisioteràpia.
- Desenvolupament del diagrama Entitat-Relació (ERD) professional.

### Sprint 6: Implementació del Motor de Dades
- **Migració a PostgreSQL 15:** Substitució de motors bàsics per una base de dades relacional robusta.
- **Esquema Professional:** Execució d'`schema.sql` amb l'ús d'identificadors UUID per a millorar la seguretat.

### Sprint 7: Proxy Invers (Nginx) i Orquestació
- Configuració de **Nginx** com a únic punt d'entrada (Port 80).
- El proxy s'encarrega de redirigir el trànsit internament, millorant la seguretat i simplificant l'accés.

### Sprint 8: Desplegament Cloud (AWS)
- Migració final de tota la infraestructura a una instància **AWS EC2**.
- Configuració de Security Groups (Tallafocs) per permetre el trànsit web públic.
- Integració final del frontend real del projecte dins de l'orquestació.

---

## 🛠️ Comandos de Operación y Mantenimiento Frecuentes

### Despliegue inicial o reconstrucción tras cambios de código

Cada vez que se modifique el código fuente o archivos de configuración como `settings.py`, se debe obligar a Docker a leer e incorporar los cambios reconstruyendo las imágenes limpias:

```bash
sudo docker compose up -d --build
```

### Consolidación y publicación de los diseños estáticos de Django

Si el panel de administración pierde sus estilos CSS tras un despliegue (se visualiza sin formato), se ejecuta la siguiente secuencia para empaquetarlos dentro de la API y exportarlos a la ruta compartida que lee el Proxy Inverso:

```bash
# 1. Ejecutar el recolector de archivos estáticos de Django internamente
sudo docker compose exec api python manage.py collectstatic --noinput

# 2. Extraer los archivos del contenedor hacia el volumen del host leído por Nginx
sudo docker cp betterLife_api:/app/static/. ./Better-Life-Backend/static/
```

### Creación de un usuario Administrador (Superuser)

Para gestionar los modelos de datos de la base de datos desde la interfaz de producción segura:

```bash
sudo docker compose exec api python manage.py createsuperuser
```

### Verificación de registros de errores (Logs)

En caso de fallos en el enrutamiento o problemas de acceso, se comprueba el estado en tiempo real del tráfico en el proxy:

```bash
sudo docker compose logs proxy
```

---

## 🛠️ Panell de Control de l'Administrador

| Acció | Comandament |
|---|---|
| Comprovar estat | `sudo docker compose ps` |
| Actualitzar des de GitHub | `git fetch origin main && git reset --hard origin/main` |
| Veure logs en temps real | `sudo docker compose logs -f proxy` |
| Accedir a la Base de Dades | `sudo docker exec -it betterLife_db psql -U admin_better -d betterLife_db` |
| Recarregar Nginx (sense parada) | `sudo docker exec betterLife_proxy nginx -s reload` |
| Aturar el sistema | `sudo docker compose stop` |

---

¡El entorno de infraestructura está configurado siguiendo los estándares de producción de alta disponibilidad, securizado por TLS y listo para producción! 🚀
