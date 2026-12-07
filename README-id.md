# Odoo ERP Boilerplate

> 🌐 [Read in English](README.md)

Odoo is a suite of web based open source business apps.

The main Odoo Apps include an Open Source CRM, Website Builder, eCommerce, Warehouse Management, Project Management, Billing & Accounting, Point of Sale, Human Resources, Marketing, Manufacturing, ...

Odoo Apps can be used as stand-alone applications, but they also integrate seamlessly so you get
a full-featured <a href="https://www.odoo.com">Open Source ERP</a> when you install several Apps.

Boilerplate ini menyediakan konfigurasi Docker untuk menjalankan Odoo 19 (default) dengan PostgreSQL yang sudah terpasang di host. Versi Odoo diatur lewat `ODOO_VERSION` di file `.env`.

## 🚀 Fitur
- Menggunakan **Docker Compose** untuk manajemen layanan.
- Konfigurasi database melalui file `.env`.
- Dukungan untuk modul tambahan dengan folder `addons`.
- **PgBouncer** (opsional) - Connection pooling untuk PostgreSQL.

## 🔌 PgBouncer (Opsional)

PgBouncer adalah connection pooler ringan untuk PostgreSQL yang membantu mengelola koneksi database dengan lebih efisien.

Secara default Odoo terhubung **langsung** ke PostgreSQL dan service `pgbouncer` tidak dijalankan. Ini setup yang disarankan untuk satu instance Odoo: Odoo sudah punya connection pool sendiri (`db_maxconn`), dan di mode `session` PgBouncer tidak mengurangi jumlah koneksi ke PostgreSQL.

### Kapan memakai PgBouncer:
- Banyak instance atau worker Odoo memakai satu server PostgreSQL dan totalnya mendekati `max_connections`
- PostgreSQL berupa layanan terkelola dengan batas koneksi kecil
- Anda butuh satu endpoint agar server database bisa dipindah atau di-failover tanpa mengubah konfigurasi tiap Odoo

### Mengaktifkan PgBouncer:
1. Isi `db_host = pgbouncer` (dan `db_port = 5432`) di `config/odoo.conf`.
2. Jalankan stack dengan profile `pgbouncer`:
   ```sh
   docker compose --profile pgbouncer up -d
   ```

### Keuntungan Menggunakan PgBouncer:
- **Mengurangi beban koneksi** - Membatasi jumlah koneksi langsung ke PostgreSQL
- **Meningkatkan performa** - Reuse koneksi yang sudah ada
- **Skalabilitas lebih baik** - Mendukung lebih banyak pengguna bersamaan
- **Mode Session Pooling** - Wajib untuk Odoo: bus (Discuss, live chat, notifikasi realtime) memakai `LISTEN/NOTIFY`, yang tidak berfungsi di mode `transaction`

### Konfigurasi PgBouncer:
File konfigurasi berada di folder `pgbouncer/`:
- `pgbouncer.ini` - Konfigurasi utama PgBouncer
- `userlist.txt` - Daftar user dan password untuk autentikasi

> [!NOTE]
> **Docker Desktop (Windows/macOS):** di dalam container, `host.docker.internal` punya alamat IPv4 dan IPv6. PgBouncer bisa mencoba alamat IPv6 yang tidak terjangkau lebih dulu, lalu menunggu `server_login_retry` detik sebelum mencoba lagi, sehingga koneksi baru menjadi lambat. Boilerplate ini memakai `server_login_retry = 1` untuk membatasi jedanya. Untuk menghindarinya sepenuhnya, isi `host=` di `pgbouncer/pgbouncer.ini` dengan alamat IPv4:
> ```sh
> docker compose exec pgbouncer grep docker.internal /etc/hosts
> ```

### Environment Variables (docker-compose.yml):
| Variabel | Nilai Default | Deskripsi |
|----------|---------------|-----------|
| `POOL_MODE` | `session` | Mode pooling (session/transaction/statement) |
| `MAX_CLIENT_CONN` | `200` | Maksimum koneksi client |
| `DEFAULT_POOL_SIZE` | `50` | Ukuran pool default per database |
| `AUTH_TYPE` | `scram-sha-256` | Metode autentikasi |
| `SERVER_LOGIN_RETRY` | `1` | Jeda (detik) sebelum mencoba ulang koneksi server yang gagal |

## 📂 Struktur Folder
```
📦 odoo-boilerplate
├── 📜 docker-compose.yml   # Konfigurasi Docker Compose
├── 📜 docker-compose.override.yml.example  # Contoh penyesuaian per project
├── 📜 Dockerfile           # Image opsional dengan dependensi Python tambahan
├── 📜 .env.example         # Contoh konfigurasi environment
├── 📂 addons               # Folder untuk modul tambahan
├── 📂 config               # Folder untuk konfigurasi Odoo
│   ├── 📜 odoo.conf.example  # Contoh file konfigurasi Odoo
│   └── 📜 odoo.conf          # File konfigurasi Odoo (dibuat dari example)
├── 📂 data                 # Folder untuk data Odoo (filestore, sessions)
├── 📂 log                  # Folder untuk log Odoo
└── 📂 pgbouncer            # Folder konfigurasi PgBouncer
    ├── 📜 pgbouncer.ini      # Konfigurasi PgBouncer
    └── 📜 userlist.txt       # User list untuk autentikasi
```

## 🛠 Persiapan
1. **Salin file environment**:
   ```sh
   cp .env.example .env
   ```
2. **Edit file `.env`** sesuai dengan konfigurasi database yang ada di host. Isi `COMPOSE_PROJECT_NAME` dengan nama unik jika ada lebih dari satu stack di host yang sama.

3. **Salin file konfigurasi Odoo**:
   ```sh
   cp config/odoo.conf.example config/odoo.conf
   ```
4. **Edit file `config/odoo.conf`**: isi host, user, dan password database.

> [!WARNING]
> Odoo menolak start dengan `db_user = postgres` ("Using the database user 'postgres' is a security risk"). Buat role PostgreSQL khusus:
> ```sql
> CREATE ROLE odoo LOGIN CREATEDB PASSWORD 'your_password';
> ```

## 🚀 Menjalankan Odoo
Anda dapat memulai Odoo dengan dua cara:
1. **Menjalankan dengan output log di terminal:**
   ```sh
   docker compose up
   ```
2. **Menjalankan di background (detached mode):**
   ```sh
   docker compose up -d
   ```
Odoo akan berjalan di **http://localhost:8069**.

## 📦 Menambahkan Modul Tambahan
1. Ekstrak modul ke dalam folder `addons/`.
2. Restart Odoo:
   ```sh
   docker compose restart odoo
   ```
3. Login ke Odoo → **Apps** → **Perbarui Daftar Aplikasi** → **Cari & Install Modul**.

## 🧩 Memakai Boilerplate Ini untuk Sebuah Project

Letakkan boilerplate dan repo modul Anda berdampingan, dan taruh semua kekhususan project di `docker-compose.override.yml`. Docker Compose menggabungkannya otomatis dengan `docker-compose.yml`, sehingga file boilerplate tidak perlu diubah dan tetap bisa diperbarui dengan `git pull`.

```
📦 my-project
├── 📂 docker        # clone boilerplate ini
├── 📂 my-addons     # modul custom Anda (repo tersendiri)
└── 📂 third-party   # modul pihak ketiga
```

1. **Buat file override** (di-ignore git) lalu sesuaikan:
   ```sh
   cp docker-compose.override.yml.example docker-compose.override.yml
   ```
2. **Folder modul di luar `./addons`:** mount tiap folder di bagian `volumes` pada file override, lalu tambahkan path container-nya ke `addons_path` di `config/odoo.conf`:
   ```ini
   addons_path = /usr/lib/python3/dist-packages/odoo/addons,/mnt/extra-addons,/mnt/addons/my-addons
   ```
3. **Dependensi Python tambahan:** bagian `build` di file override membangun image dari `Dockerfile`, yang memasang `requirements.txt` di atas `odoo:${ODOO_VERSION}`. Taruh `requirements.txt` di folder ini, atau arahkan `context` ke repo modul yang memuatnya. Jika tidak perlu, hapus baris `build` dan `image` dari file override. Paket sistem yang dibutuhkan saat build (misalnya `git` untuk entri `git+https://`) bisa ditambahkan lewat argumen build `APT_PACKAGES`.
   ```sh
   docker compose build
   ```
4. **Isi `COMPOSE_PROJECT_NAME` dengan nama unik** dan port yang kosong di `.env`, lalu jalankan stack:
   ```sh
   docker compose up -d
   ```

## 🛑 Menghentikan Odoo
```sh
docker compose down
```

## 🛠 Custom Konfigurasi

File konfigurasi odoo berada di `config/odoo.conf`.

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


| Variabel | Deskripsi |
|---|---|
| `proxy_mode` | Gunakan pilihan ini jika akan menggunakan Multi-Database Berdasarkan Domain |
| `list_db` | Untuk menampilkan atau menyembunyikan fitur 'Manage Database' |
| `dbfilter` | Filter tampilan daftar database<br>`.*`: menampilkan semua database<br>`^%h$`: menampilkan berdasarkan domain |

## 🔐 Permission (WAJIB di Linux)

Di Linux, folder yang di-bind mount harus dimiliki oleh user yang dipakai container. Pada image `odoo:19.0` Odoo berjalan sebagai UID 100 / GID 101, dan PgBouncer berjalan sebagai UID 70 / GID 70:

```sh
sudo chown -R 100:101 data addons log
sudo chown -R 70:70 pgbouncer log/pgbouncer
sudo chmod -R 755 data addons log pgbouncer
```

UID bisa berbeda antar versi image. Cek ulang setiap kali mengganti `ODOO_VERSION`:

```sh
docker run --rm --entrypoint id odoo:19.0 odoo
docker run --rm --entrypoint id edoburu/pgbouncer:latest
```

> [!NOTE]
> Langkah ini tidak diperlukan di Docker Desktop (Windows/macOS), karena bind mount di sana tidak menerapkan kepemilikan file Linux.

> [!WARNING]
> Jika permission tidak diatur dengan benar, Anda akan mendapatkan error:
> ```
> Permission denied: filestore
> ```

## 📦 Lokasi File Upload

File upload Odoo akan tersimpan di host pada:

```
./data/.local/share/Odoo/filestore/<nama_database>/
```

## 🧪 Validasi Bind Mount (WAJIB CEK)

Pastikan bind mount berfungsi dengan benar:

```sh
docker compose exec odoo bash
touch /var/lib/odoo/BIND_OK
exit
ls data/BIND_OK
```

Jika file `data/BIND_OK` ada, berarti bind mount sudah berfungsi dengan benar.

## 🧰 Backup (Disarankan)

**Backup Data:**
```sh
tar czvf odoo-data-$(date +%F).tar.gz data/
```

**Backup Database:**
Backup secara terpisah dari server PostgreSQL.

## ♻️ Restore Database

Backup Odoo (`.zip`) berisi `dump.sql`, `manifest.json`, dan folder `filestore/`. Backup bisa di-restore lewat Database Manager (`/web/database/manager`, butuh `list_db = True`) atau secara manual.

> [!WARNING]
> **PostgreSQL di Windows:** restore lewat Database Manager gagal dengan *Internal Server Error*. Odoo membuat database dengan `LC_COLLATE 'C'` sementara `LC_CTYPE` mengikuti template server, dan PostgreSQL di Windows menolak kombinasi itu:
> ```
> FATAL: collations with different collate and ctype values are not supported on this platform
> ```
> Gunakan restore manual di bawah. Percobaan yang gagal meninggalkan database kosong yang tidak bisa dipakai; hapus dulu dengan `DROP DATABASE <nama_database>;`.

### Restore manual

1. **Ekstrak backup** ke folder sementara:
   ```sh
   unzip backup.zip -d backup/
   ```
2. **Hentikan Odoo**, agar cron tidak berjalan di database yang baru setengah ter-restore:
   ```sh
   docker compose stop odoo
   ```
3. **Buat database** dengan collate dan ctype yang cocok, dimiliki user database Odoo (jalankan sebagai superuser PostgreSQL):
   ```sql
   -- PostgreSQL 17 atau lebih baru
   CREATE DATABASE <nama_database> OWNER <user_db_odoo> TEMPLATE template0 ENCODING 'UTF8'
     LOCALE_PROVIDER builtin BUILTIN_LOCALE 'C.UTF-8' LC_COLLATE 'C' LC_CTYPE 'C';

   -- PostgreSQL 16 atau lebih lama
   CREATE DATABASE <nama_database> OWNER <user_db_odoo> TEMPLATE template0 ENCODING 'UTF8'
     LC_COLLATE 'C' LC_CTYPE 'C';
   ```
4. **Muat dump** sebagai user database Odoo:
   ```sh
   psql -h localhost -U <user_db_odoo> -d <nama_database> -q -f backup/dump.sql
   ```
5. **Salin filestore** (di Linux, perbaiki kepemilikannya setelah itu, lihat [Permission](#-permission-wajib-di-linux)):
   ```sh
   mkdir -p data/.local/share/Odoo/filestore
   cp -r backup/filestore data/.local/share/Odoo/filestore/<nama_database>
   ```
6. **Netralkan database** jika backup berasal dari production dan belum dinetralkan (menonaktifkan cron, mail server, payment provider, dll.):
   ```sh
   docker compose run --rm odoo odoo neutralize -d <nama_database>
   ```
7. **Pastikan semua modul custom** yang tercantum di `manifest.json` tersedia di `addons/`, lalu jalankan Odoo:
   ```sh
   docker compose up -d
   ```
