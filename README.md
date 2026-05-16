# 🚀 Better Life - Infraestructura Completa del Projecte

Aquest repositori unifica la infraestructura de **microserveis** (ASIX), la configuració del proxy invers, el contenidor de frontend estàtic i el backend desenvolupat en Django per al projecte **Better Life**. Tot l'entorn està completament dockeritzat i securitzat per a entorns de producció reals o laboratoris d'avaluació avançada (com AWS Academy).

---

## 🏗️ Arquitectura del Sistema

El desplegament s'organitza mitjançant **Docker Compose**, actuant un servidor **Nginx** com a Proxy Invers centralitzat que gestiona el trànsit xifrat i redirigeix les peticions segons l'endpoint:

```
          [ Client (Navegador) ]
                     │
              (Port 80 / 443)
                     ▼
       [ Proxy Invers (Nginx + SSL) ]
 ┌───────────────────┼───────────────────┐
 ▼                   ▼                   ▼
[/] (Frontend)  [/api/] [/admin/]   [/static/] (Estàtics)
Better-Life-Web  Better-Life-API    Servits directament
(Nginx Estàtic)  (Django Gunicorn)     pel Proxy
```

### Components principals:

1. **Domini Públic:** Gestionat mitjançant un DNS dinàmic gratuït a [DuckDNS](https://www.duckdns.org/) apuntant a la IP Elàstica de la instància EC2 (`proyectobetterlife.duckdns.org`).
2. **Proxy Invers (`proxy`):** Nginx configurat amb suport per a HTTP/2 i SSL, encarregat de la terminació TLS, redirecció forçosa de HTTP a HTTPS i distribució de càrrega/rutes.
3. **Servidor Frontend (`frontend`):** Un contenidor Nginx lleuger (`nginx:alpine`) aïllat que exposa la interfície d'usuari definitiva del projecte, sincronitzada des del repositori de disseny.
4. **Servidor Backend (`api`):** Nucli de l'aplicació desenvolupat en Django que exposa la lògica de negoci i el panell d'administració.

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

| Servei | URL / Accés | Descripció |
|---|---|---|
| 🌐 **Plataforma Web (Frontend)** | [https://proyectobetterlife.duckdns.org](https://proyectobetterlife.duckdns.org) | Interfície d'usuari definitiva amb disseny complet (SSL Segur). |
| ⚙️ **API del Sistema (Backend)** | [https://proyectobetterlife.duckdns.org/api/](https://proyectobetterlife.duckdns.org/api/) | Endpoint base per a les peticions de dades del sistema. |
| 🗄️ **Panell d'Administració** | [https://proyectobetterlife.duckdns.org/admin/](https://proyectobetterlife.duckdns.org/admin/) | Panell de control i gestió dels models de Django. |

---

## 📋 Requisits Previs

Abans d'aixecar l'entorn en una màquina nova, assegura't de tenir:

- **Docker** i **Docker Compose** instal·lats i actualitzats.
- Una **IP Elàstica** associada a la teva instància EC2 a AWS.
- Accés al panell de **Grups de Seguretat d'AWS** per obrir els ports de xarxa.
- Un **Personal Access Token (Classic)** de GitHub amb àmbit (`scope`) de `repo` per descarregar components de repositoris privats.

---

## 🛠️ Guia de Configuració Pas a Pas

### 1. Configuració de Xarxa i Seguretat (AWS)

A la consola d'AWS, dins del **Security Group** assignat a la teva instància EC2, has d'obrir explícitament les següents regles d'entrada (*Inbound Rules*):

- **SSH (Port 22):** Per a la teva IP d'administració.
- **HTTP (Port 80):** Origen `0.0.0.0/0` (Qualsevol lloc). Necessari per a la validació inicial del certificat i redireccions.
- **HTTPS (Port 443):** Origen `0.0.0.0/0` (Qualsevol lloc). Necessari per al trànsit xifrat segur (cadenat verd).

### 2. Generació del Certificat SSL Segur (Let's Encrypt)

Per obtenir un certificat vàlid i gratuït signat per una autoritat certificadora oficial, s'utilitza la imatge oficial de **Certbot** en mode independent (*standalone*):

```bash
# 1. Aturar temporalment el proxy si està actiu ocupant el port 80
sudo docker compose stop proxy

# 2. Sol·licitar el certificat oficial a Let's Encrypt
sudo docker run -it --rm -p 80:80 \
  -v "/etc/letsencrypt:/etc/letsencrypt" \
  certbot/certbot certonly --standalone \
  -d proyectobetterlife.duckdns.org \
  -m tu_correo@email.com --agree-tos --no-eff-email
```

Els certificats resultants es guardaran de forma persistent a la ruta de l'host `/etc/letsencrypt/live/proyectobetterlife.duckdns.org/`.

### 3. Configuració del Proxy Invers (`proxy/default.conf`)

El fitxer de configuració de Nginx gestiona de forma segura les rutes i els certificats enllaçats mitjançant volums:

```nginx
server {
    listen 80;
    server_name proyectobetterlife.duckdns.org;
    # Forçar redirecció neta a HTTPS
    return 301 https://$host$request_uri;
}

server {
    listen 443 ssl;
    server_name proyectobetterlife.duckdns.org;

    # Certificats SSL mapejats
    ssl_certificate /etc/letsencrypt/live/proyectobetterlife.duckdns.org/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/proyectobetterlife.duckdns.org/privkey.pem;

    # Enrutament al Frontend Estàtic
    location / {
        proxy_pass http://betterLife_web:80;
        proxy_set_header Host $host;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    # Enrutament a l'API del Backend (Django)
    location /api/ {
        proxy_pass http://betterLife_api:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    # Enrutament a l'Administrador de Django
    location /admin/ {
        proxy_pass http://betterLife_api:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    # Servidor de fitxers estàtics consolidats de Django (CSS/JS de l'Admin)
    location /static/ {
        alias /app/static/;
    }
}
```

### 4. Configuració Essencial del Backend (`settings.py`)

Perquè Django funcioni en aquest entorn segur de producció, les següents variables dins de `Better-Life-Backend/better_life_backend/settings.py` han d'estar configurades estrictament de la manera següent:

```python
# Permetre peticions entrants des del domini dinàmic i IPs associades
ALLOWED_HOSTS = ['proyectobetterlife.duckdns.org', 'localhost', '127.0.0.1', '*']

# URL pública dels estàtics (És vital la barra diagonal inicial '/')
STATIC_URL = "/static/"

# Ruta absoluta interna on el comandament collectstatic agruparà els fitxers
STATIC_ROOT = "/app/static"
```

### 5. Integració del Frontend Definitiu

Per descarregar l'aplicació web estàtica actualitzada des del repositori privat, es clona el projecte mitjançant l'ús d'un Personal Access Token (PAT) de GitHub:

```bash
# Clonar el frontend definitiu dins de l'estructura del projecte
git clone https://<TU_TOKEN_GHP>@github.com/STYvel868/Better-Life-Web.git

# IMPORTANT (Sensibilitat a Majúscules/Minúscules en entorns Linux):
# Si les carpetes del disseny es van pujar originalment com CSS o JS, s'han de reanomenar
# obligatòriament a minúscules per evitar errors de càrrega d'estils (404 Not Found):
mv Better-Life-Web/CSS Better-Life-Web/css 2>/dev/null || true
mv Better-Life-Web/JS Better-Life-Web/js 2>/dev/null || true

# Assignar permisos correctes de lectura perquè el contenidor web els pugui servir sense restriccions
sudo chmod -R 755 Better-Life-Web
```

### 6. Orquestació de l'Entorn (`docker-compose.yml`)

L'estructura del fitxer Compose associa correctament les carpetes del frontend i els volums del sistema de fitxers estàtics consolidats:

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

## 📅 Historial de Sprints i Evolució del Projecte

### Sprint 1: Fonaments i Orquestació Inicial
L'objectiu principal va ser estandarditzar l'entorn de treball per evitar conflictes de versions entre desenvolupadors:
* **Estructura de Directoris:** Organització professional de carpetes per a codi font, configuracions de servidor i persistència de dades.
* **Dockerització:** Creació del fitxer `docker-compose.yml` inicial per gestionar contenidors lleugers basats en Alpine Linux.
* **Control de Versions:** Configuració del repositori de GitHub i establiment de les regles de branques.

### Sprint 2: Disseny Avançat de la Base de Dades (ERD)
Definició de l'estructura de dades central que suportarà tota la lògica del negoci:
* **Model d'Entitats:** Creació del model de dades detallat per a la gestió d'usuaris, salut, entrenaments i fisioteràpia.
* **Diagrama ERD:** Desenvolupament del diagrama Entitat-Relació professional per mapejar les claus primàries i foranes.
* **Gestió de Secrets:** Ús estricte de variables d'entorn (`.env`) i `.gitignore` per protegir les credencials de connexió.

### Sprint 3: Implementació del Motor de Dades i Persistència
Aixecament del sistema d'emmagatzematge de dades segur i robust:
* **Migració a PostgreSQL:** Substitució de motors bàsics de proves per una imatge oficial de PostgreSQL.
* **Esquema Professional:** Execució del fitxer `schema.sql` utilitzant identificadors UUID per millorar la seguretat dels registres.
* **Persistència Garantida:** Configuració de volums de Docker per assegurar que la informació sobrevisqui a reinicis del servidor.

### Sprint 4: Desenvolupament i Conexió del Backend (API)
Creació del nucli funcional de l'aplicació en entorn de desenvolupament local:
* **Backend de Django:** Configuració de l'entorn base de la API i els models interns connectats a PostgreSQL.
* **Xarxes Aïllades:** Implementació de xarxes virtuals internament a Docker per separar i protegir el trànsit de la base de dades del backend.
* **Panell d'Administració:** Activació de la interfície de gestió de Django per a operacions internes.

### Sprint 5: Desplegament Cloud (AWS EC2)
Migració de tota la infraestructura local cap a un entorn cloud real:
* **Instància AWS EC2:** Creació, configuració i connexió SSH a la màquina virtual en el núvol (AWS Academy).
* **IP Elàstica i DNS:** Associació d'una IP fixa i enllaç amb el domini dinàmic gratuït de DuckDNS (`proyectobetterlife.duckdns.org`).
* **Tallafocs (Security Groups):** Obertura inicial del port 22 (SSH) i port 80 (HTTP) per permetre el trànsit web públic.

### Sprint 6: Proxy Invers (Nginx) i Enrutament
Configuració del director d'orquestra del trànsit de la nostra xarxa a AWS:
* **Punt d'Entrada Únic:** Configuració de Nginx per escoltar pel port 80 de la màquina de producció.
* **Rutes de l'Arquitectura:** Redirecció interna de les peticions cap al contenidor del frontend (`/`) i cap al backend (`/api/` i `/admin/`).
* **Servidor Estàtic:** Aïllament d'un contenidor Nginx independent per començar a servir les primeres proves del frontend.

### Sprint 7: Seguretat Avançada (SSL / HTTPS)
Protecció i xifrat de dades de l'usuari final mitjançant estàndards professionals:
* **Implementació de Certbot:** Generació i validació d'un certificat SSL/TLS gratuït i oficial signat per Let's Encrypt.
* **Nginx Securitzat:** Modificació de `default.conf` per obrir el port 443 (HTTPS) i mapejar els fitxers `.pem` del certificat.
* **Redirecció Forçosa:** Configuració de Nginx per redirigir automàticament qualsevol intent d'accés per HTTP (port 80) cap a la via segura (HTTPS).

### Sprint 8: Integració del Frontend Definitiu i Git Privat
Acoblament del disseny web definitiu programat per l'equip de DAW:
* **Accés amb Personal Access Tokens:** Configuració de claus temporals `ghp_` a GitHub per poder descarregar el repositori privat de frontend des de la línia de comandes d'AWS.
* **Resolució de Conflictes en Linux:** Correcció del sistema de majúscules/minúscules de les carpetes dels fitxers del disseny (`CSS`/`JS` a `css`/`js`) per evitar errors 404 de visualització.
* **Permisos d'Usuari:** Assignació de permisos de lectura `755` sobre la nova carpeta del frontend perquè Nginx la pugui servir.

### Sprint Final: Consolidació i Lliurament
Tancament, optimització i preparació final del sistema per a la seva avaluació:
* **Resolució d'Estàtics (Collectstatic):** Configuració de les variables `STATIC_ROOT` i `STATIC_URL` a Django per agrupar i exportar correctament els fitxers CSS del panell d'administració de producció.
* **Persistència de dades reals:** Creació del Superusuari de control de la plataforma cloud.
* **Auditoria de Codi:** Reconstrucció final amb `--build` de tots els contenidors Docker per assegurar estabilitat i pujada final del repositori net i documentat a GitHub.

---

## 🛠️ Comandaments d'Operació i Manteniment Freqüents

### Desplegament inicial o reconstrucció després de canvis de codi

Cada vegada que es modifiqui el codi font o fitxers de configuració com `settings.py`, cal forçar Docker a llegir i incorporar els canvis reconstruint les imatges netes:

```bash
sudo docker compose up -d --build
```

### Consolidació i publicació dels estàtics de Django

Si el panell d'administració perd els seus estils CSS després d'un desplegament (es visualitza sense format), s'executa la seqüència següent per empaquetar-los dins de l'API i exportar-los a la ruta compartida que llegeix el Proxy Invers:

```bash
# 1. Executar el recol·lector de fitxers estàtics de Django internament
sudo docker compose exec api python manage.py collectstatic --noinput

# 2. Extreure els fitxers del contenidor cap al volum de l'host llegit per Nginx
sudo docker cp betterLife_api:/app/static/. ./Better-Life-Backend/static/
```

### Creació d'un usuari Administrador (Superuser)

Per gestionar els models de dades de la base de dades des de la interfície de producció segura:

```bash
sudo docker compose exec api python manage.py createsuperuser
```

### Verificació de registres d'errors (Logs)

En cas de fallades en l'enrutament o problemes d'accés, es comprova l'estat en temps real del trànsit al proxy:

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

L'entorn d'infraestructura està configurat seguint els estàndards de producció d'alta disponibilitat, securitzat per TLS i llest per a producció!
