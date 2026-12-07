# Odoo ERP Boilerplate

> 🌐 [Baca dalam Bahasa Indonesia](README-id.md)

Odoo is a suite of web based open source business apps.

The main Odoo Apps include an Open Source CRM, Website Builder, eCommerce, Warehouse Management, Project Management, Billing & Accounting, Point of Sale, Human Resources, Marketing, Manufacturing, ...

Odoo Apps can be used as stand-alone applications, but they also integrate seamlessly so you get
a full-featured <a href="https://www.odoo.com">Open Source ERP</a> when you install several Apps.

This boilerplate provides Docker configuration for running Odoo 19 (default) with PostgreSQL already installed on the host. The Odoo version is set with `ODOO_VERSION` in `.env`.

## 🚀 Features
- Uses **Docker Compose** for service management.
- Database configuration via `.env` file.
- Support for additional modules with the `addons` folder.
- **PgBouncer** (optional) - Connection pooling for PostgreSQL.

## 🔌 PgBouncer (Optional)

PgBouncer is a lightweight connection pooler for PostgreSQL that helps manage database connections more efficiently.

By default Odoo connects **directly** to PostgreSQL and the `pgbouncer` service is not started. This is the recommended setup for a single Odoo instance: Odoo already keeps its own connection pool (`db_maxconn`), and in `session` mode PgBouncer does not reduce the number of PostgreSQL connections.

### When to use PgBouncer:
- Many Odoo instances or workers share one PostgreSQL server and the total approaches `max_connections`
- PostgreSQL is a managed service with a low connection limit
- You want a single endpoint so the database server can be moved or failed over without changing every Odoo configuration

### Enabling PgBouncer:
1. Set `db_host = pgbouncer` (and `db_port = 5432`) in `config/odoo.conf`.
2. Start the stack with the `pgbouncer` profile:
   ```sh
   docker compose --profile pgbouncer up -d
   ```

### Benefits of Using PgBouncer:
- **Reduces connection overhead** - Limits the number of direct connections to PostgreSQL
- **Improves performance** - Reuses existing connections
- **Better scalability** - Supports more concurrent users
- **Session Pooling Mode** - Required for Odoo: the bus (Discuss, live chat, realtime notifications) relies on `LISTEN/NOTIFY`, which does not work in `transaction` mode

### PgBouncer Configuration:
Configuration files are located in the `pgbouncer/` folder:
- `pgbouncer.ini` - Main PgBouncer configuration
- `userlist.txt` - User and password list for authentication

> [!NOTE]
> **Docker Desktop (Windows/macOS):** `host.docker.internal` resolves to both an IPv4 and an IPv6 address inside the container. PgBouncer may try the unreachable IPv6 address first and wait `server_login_retry` seconds before retrying, which makes new connections slow. This boilerplate sets `server_login_retry = 1` to limit the delay. To avoid it completely, use the IPv4 address as `host=` in `pgbouncer/pgbouncer.ini`:
> ```sh
> docker compose exec pgbouncer grep docker.internal /etc/hosts
> ```

### Environment Variables (docker-compose.yml):
| Variable | Default Value | Description |
|----------|---------------|-------------|
| `POOL_MODE` | `session` | Pooling mode (session/transaction/statement) |
| `MAX_CLIENT_CONN` | `200` | Maximum client connections |
| `DEFAULT_POOL_SIZE` | `50` | Default pool size per database |
| `AUTH_TYPE` | `scram-sha-256` | Authentication method |
| `SERVER_LOGIN_RETRY` | `1` | Seconds to wait before retrying a failed server connection |

## 📂 Folder Structure
```
📦 odoo-boilerplate
├── 📜 docker-compose.yml   # Docker Compose configuration
├── 📜 docker-compose.override.yml.example  # Example of per-project customization
├── 📜 Dockerfile           # Optional image with extra Python dependencies
├── 📜 .env.example         # Environment configuration example
├── 📂 addons               # Folder for additional modules
├── 📂 config               # Folder for Odoo configuration
│   ├── 📜 odoo.conf.example  # Odoo configuration example file
│   └── 📜 odoo.conf          # Odoo configuration file (created from example)
├── 📂 data                 # Folder for Odoo data (filestore, sessions)
├── 📂 log                  # Folder for Odoo logs
└── 📂 pgbouncer            # PgBouncer configuration folder
    ├── 📜 pgbouncer.ini      # PgBouncer configuration
    └── 📜 userlist.txt       # User list for authentication
```

## 🛠 Preparation
1. **Copy the environment file**:
   ```sh
   cp .env.example .env
   ```
2. **Edit the `.env` file** according to your host database configuration. Set a unique `COMPOSE_PROJECT_NAME` if more than one stack runs on the same host.

3. **Copy the Odoo configuration file**:
   ```sh
   cp config/odoo.conf.example config/odoo.conf
   ```
4. **Edit `config/odoo.conf`**: set the database host, user and password.

> [!WARNING]
> Odoo refuses to start with `db_user = postgres` ("Using the database user 'postgres' is a security risk"). Create a dedicated PostgreSQL role instead:
> ```sql
> CREATE ROLE odoo LOGIN CREATEDB PASSWORD 'your_password';
> ```

## 🚀 Running Odoo
You can start Odoo in two ways:
1. **Run with log output in terminal:**
   ```sh
   docker compose up
   ```
2. **Run in background (detached mode):**
   ```sh
   docker compose up -d
   ```
Odoo will run at **http://localhost:8069**.

## 📦 Adding Additional Modules
1. Extract the module into the `addons/` folder.
2. Restart Odoo:
   ```sh
   docker compose restart odoo
   ```
3. Login to Odoo → **Apps** → **Update Apps List** → **Search & Install Module**.

## 🧩 Using This Boilerplate for a Project

Keep the boilerplate and your module repositories side by side, and put everything project-specific in `docker-compose.override.yml`. Docker Compose merges it automatically with `docker-compose.yml`, so the boilerplate files stay untouched and can still be updated with `git pull`.

```
📦 my-project
├── 📂 docker        # clone of this boilerplate
├── 📂 my-addons     # your custom modules (own repository)
└── 📂 third-party   # third-party modules
```

1. **Create the override file** (ignored by git) and adjust it:
   ```sh
   cp docker-compose.override.yml.example docker-compose.override.yml
   ```
2. **Module folders outside `./addons`:** mount each folder under `volumes` in the override file, then add its container path to `addons_path` in `config/odoo.conf`:
   ```ini
   addons_path = /usr/lib/python3/dist-packages/odoo/addons,/mnt/extra-addons,/mnt/addons/my-addons
   ```
3. **Extra Python dependencies:** the `build` section in the override file builds an image from `Dockerfile`, which installs `requirements.txt` on top of `odoo:${ODOO_VERSION}`. Put `requirements.txt` in this folder, or point `context` at the module repository that contains it. If you do not need this, remove the `build` and `image` lines from the override file. System packages needed during the build (for example `git` for `git+https://` entries) can be added with the `APT_PACKAGES` build argument.
   ```sh
   docker compose build
   ```
4. **Set a unique `COMPOSE_PROJECT_NAME`** and free ports in `.env`, then start the stack:
   ```sh
   docker compose up -d
   ```

## 🛑 Stopping Odoo
```sh
docker compose down
```

## 🛠 Custom Configuration

The Odoo configuration file is located at `config/odoo.conf`.

```bash
[options]
.
.
.
proxy_mode = True
#dbfilter = ^%h$
DBFILTER=.*
list_db = False
```


| Variable | Description |
|---|---|
| `proxy_mode` | Use this option if you want to use Multi-Database Based on Domain |
| `list_db` | To show or hide the 'Manage Database' feature |
| `dbfilter` | Database list display filter<br>`.*`: show all databases<br>`^%h$`: show based on domain |

## 🔐 Permission (REQUIRED on Linux)

On Linux, bind-mounted folders must be owned by the user the container runs as. In the `odoo:19.0` image Odoo runs as UID 100 / GID 101, and PgBouncer runs as UID 70 / GID 70:

```sh
sudo chown -R 100:101 data addons log
sudo chown -R 70:70 pgbouncer log/pgbouncer
sudo chmod -R 755 data addons log pgbouncer
```

The UID can differ between image versions. Check it whenever you change `ODOO_VERSION`:

```sh
docker run --rm --entrypoint id odoo:19.0 odoo
docker run --rm --entrypoint id edoburu/pgbouncer:latest
```

> [!NOTE]
> This is not needed on Docker Desktop (Windows/macOS), where bind mounts do not enforce Linux file ownership.

> [!WARNING]
> If permissions are not set correctly, you will encounter this error:
> ```
> Permission denied: filestore
> ```

## 📦 File Upload Location

Odoo uploaded files will be stored on the host at:

```
./data/.local/share/Odoo/filestore/<database_name>/
```

## 🧪 Validate Bind Mount (REQUIRED CHECK)

Verify that the bind mount is working correctly:

```sh
docker compose exec odoo bash
touch /var/lib/odoo/BIND_OK
exit
ls data/BIND_OK
```

If the file `data/BIND_OK` exists, the bind mount is working correctly.

## 🧰 Backup (Recommended)

**Data Backup:**
```sh
tar czvf odoo-data-$(date +%F).tar.gz data/
```

**Database Backup:**
Backup separately from the PostgreSQL server.

## ♻️ Restore Database

An Odoo backup (`.zip`) contains `dump.sql`, `manifest.json` and a `filestore/` folder. It can be restored from the Database Manager (`/web/database/manager`, requires `list_db = True`) or manually.

> [!WARNING]
> **PostgreSQL on Windows:** restoring from the Database Manager fails with *Internal Server Error*. Odoo creates the database with `LC_COLLATE 'C'` while `LC_CTYPE` follows the server template, and PostgreSQL on Windows rejects that combination:
> ```
> FATAL: collations with different collate and ctype values are not supported on this platform
> ```
> Use the manual restore below. A failed attempt leaves an empty, unusable database behind; remove it first with `DROP DATABASE <database_name>;`.

### Manual restore

1. **Extract the backup** to a temporary folder:
   ```sh
   unzip backup.zip -d backup/
   ```
2. **Stop Odoo**, so cron jobs do not run on a half-restored database:
   ```sh
   docker compose stop odoo
   ```
3. **Create the database** with matching collate and ctype, owned by the Odoo database user (run as a PostgreSQL superuser):
   ```sql
   -- PostgreSQL 17 or newer
   CREATE DATABASE <database_name> OWNER <odoo_db_user> TEMPLATE template0 ENCODING 'UTF8'
     LOCALE_PROVIDER builtin BUILTIN_LOCALE 'C.UTF-8' LC_COLLATE 'C' LC_CTYPE 'C';

   -- PostgreSQL 16 or older
   CREATE DATABASE <database_name> OWNER <odoo_db_user> TEMPLATE template0 ENCODING 'UTF8'
     LC_COLLATE 'C' LC_CTYPE 'C';
   ```
4. **Load the dump** as the Odoo database user:
   ```sh
   psql -h localhost -U <odoo_db_user> -d <database_name> -q -f backup/dump.sql
   ```
5. **Copy the filestore** (on Linux, fix the ownership afterwards, see [Permission](#-permission-required-on-linux)):
   ```sh
   mkdir -p data/.local/share/Odoo/filestore
   cp -r backup/filestore data/.local/share/Odoo/filestore/<database_name>
   ```
6. **Neutralize the database** if the backup comes from production and has not been neutralized yet (disables crons, mail servers, payment providers, etc.):
   ```sh
   docker compose run --rm odoo odoo neutralize -d <database_name>
   ```
7. **Make sure every custom module** listed in `manifest.json` is available in `addons/`, then start Odoo:
   ```sh
   docker compose up -d
   ```
