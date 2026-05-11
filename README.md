# 🏗️ Better Life - Infraestructura de Microserveis (ASIX)

Benvinguts a l'entorn de desenvolupament! Aquest repositori conté la infraestructura necessària perquè l'equip de **DAW** i **DAM** pugui treballar en un entorn professional, escalable i segur, ara totalment desplegat al núvol mitjançant **AWS**.

---

## 🚀 Guia Ràpida: Com Començar a Treballar

Si t'acabes d'unir al projecte o necessites desplegar l'entorn en una màquina nova, segueix aquests passos:

---

### 1. Clonar el repositori

Obre la teva terminal a la carpeta de destí i executa:

```bash
git clone https://github.com/Romanmunozsoto/Better-Life-Infraestructure.git
cd Better-Life-Infraestructure
```

---

### 2. Configurar l'entorn (`.env`)

> ⚠️ Per seguretat, les contrasenyes **no es pugen a GitHub**. Crea un fitxer anomenat `.env` a l'arrel del projecte amb el següent contingut:

```env
DB_NAME=betterlife_db
DB_USER=admin_better
DB_PASSWORD=Life_pass_secure
```

---

### 3. Desplegar amb Docker

Assegura't de tenir Docker instal·lat i llança el comandament:

```bash
sudo docker compose up -d
```

---

### 4. Adreces d'accés (Producció AWS)

| Servei | URL / Accés |
|---|---|
| 🌐 Web (Frontend) | http://52.90.88.152 |
| ⚙️ API (Backend) | http://52.90.88.152/api |
| 🗄️ Base de Dades | Port `5432` (PostgreSQL) |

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
- Integració final del frontend real del projecte dins de l'orquestració.

---

## 🛠️ Panell de Control de l'Administrador

Utilitza aquests comandaments a la terminal per gestionar i auditar el sistema:

| Acció | Comandament |
|---|---|
| Comprovar estat | `sudo docker compose ps` |
| Actualitzar des de GitHub | `git fetch origin main && git reset --hard origin/main` |
| Veure logs en temps real | `sudo docker compose logs -f proxy` |
| Accedir a la Base de Dades | `sudo docker exec -it betterLife_db psql -U admin_better -d betterLife_db` |
| Recarregar Nginx (sense parada) | `sudo docker exec betterLife_proxy nginx -s reload` |
| Aturar el sistema | `sudo docker compose stop` |