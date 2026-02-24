# 🏗️ Better Life - Infraestructura de Microservicios (ASIX)

¡Bienvenidos al entorno de desarrollo! Este repositorio contiene la infraestructura necesaria para que el equipo de **DAW** y **DAM** pueda trabajar en un entorno profesional, escalable y seguro.

---

## 🚀 GUÍA RÁPIDA: Cómo empezar a trabajar (Para el Equipo)

Si acabas de unirte al proyecto o necesitas desplegar el entorno en una máquina nueva, sigue estos pasos:

### 1. Clonar el repositorio
Abre tu terminal en la carpeta de destino y ejecuta:
```bash
git clone [https://github.com/Romanmunozsoto/Better-Life-Infraestructure.git](https://github.com/Romanmunozsoto/Better-Life-Infraestructure.git)
cd Better-Life-Infraestructure

2. Configurar el entorno (.env)
Por seguridad, las contraseñas no se suben a GitHub. Crea un archivo llamado .env en la raíz del proyecto y pega el siguiente contenido:

DB_NAME=betterlife_db
DB_USER=admin_better
DB_PASSWORD=Life_pass_secure

3. Desplegar con Docker
Asegúrate de tener Docker Desktop abierto y lanza el comando:

docker compose up -d

4. Direcciones de acceso local

Web (Frontend): http://localhost

API (Backend): http://localhost/api

Base de Datos: Acceso por puerto 5432 (PostgreSQL)


Sprint 1: Cimientos y Orquestación
El objetivo principal fue estandarizar el entorno de trabajo para evitar conflictos de versiones entre desarrolladores:

Estructura de Directorios: Organización profesional de carpetas para código fuente, configuraciones de servidor y persistencia de datos.

Dockerización: Creación del archivo docker-compose.yml para gestionar contenedores ligeros basados en Alpine Linux.

Entorno inicial: Despliegue de un servidor web estático y una API de pruebas para validar la comunicación interna.


Sprint 2: Seguridad, Proxy y Persistencia de Datos
En esta fase, elevamos la infraestructura a un estándar de producción:

Migración a PostgreSQL 15: Sustituimos motores básicos por una base de datos relacional robusta, configurada para soportar las cargas de trabajo del equipo.

Implementación de Proxy Inverso (Nginx): Configuramos Nginx como único punto de entrada (Puerto 80). El proxy se encarga de redirigir el tráfico internamente, mejorando la seguridad y simplificando el acceso.

Hardening y Seguridad: * Gestión de secretos mediante variables de entorno.

Uso estricto de .gitignore para proteger la carpeta de datos (data/) y el archivo de claves (.env).

Persistencia Garantizada: Configuración de volúmenes para asegurar que la información de la base de datos sobreviva a reinicios o paradas del servidor.


Panel de Control del Administrador
Usa estos comandos en la terminal para gestionar y auditar el sistema:

Acción	                            Comando
Comprobar estado	        docker compose ps
Ver logs en tiempo real	    docker compose logs -f proxy
Acceder a la Base de Datos	docker exec -it betterLife_db psql -U admin_better -d betterLife_db
Recargar Nginx (sin parada)	docker exec betterLife_proxy nginx -s reload
Detener el sistema	        docker compose stop


Responsable Técnico: Román - Especialidad ASIX (Administración de Sistemas Informáticos en Red)