# 🏋️ ConInf — AppGym

> App web en PHP puro para administrar rutinas de entrenamiento, registrar progreso y ver tu historial.

![PHP](https://img.shields.io/badge/PHP-8.0+-777BB4?style=flat-square&logo=php&logoColor=white)
![MySQL](https://img.shields.io/badge/MySQL-5.7+-4479A1?style=flat-square&logo=mysql&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?style=flat-square&logo=docker&logoColor=white)
![CSS](https://img.shields.io/badge/CSS-Vanilla-1572B6?style=flat-square&logo=css3&logoColor=white)
![License](https://img.shields.io/badge/license-GPLv3-blue?style=flat-square)

---

## ✨ Funcionalidades

| Módulo | Descripción |
|--------|-------------|
| 🔐 **Autenticación** | Registro y login multi-usuario con contraseñas hasheadas (bcrypt) |
| 🏃 **Entrenar** | Sesión en vivo (libre o asociada a rutina/día): registrá cada serie con peso, repeticiones/tiempo y detección de PR |
| 📋 **Rutinas** | Creá rutinas organizadas por **días**, **bloques** (`TRADITIONAL`, `CIRCUIT`, `SUPERSET`) y ejercicios con subgrupos (`A1`, `B1`, etc.), reps/tiempo, peso y RPE objetivo |
| 💪 **Ejercicios** | Biblioteca personalizada por usuario con grupo muscular, equipamiento y notas |
| 📊 **Historial** | Todas tus sesiones con volumen total, duración y detalle por ejercicio |
| 🏆 **Mejor marca** | Al entrenar te muestra tu mejor marca anterior y el objetivo prescrito para cada ejercicio |

---

## 🚀 Instalación

### Requisitos

- **Con Docker:** Docker y Docker Compose (incluye `nginx:stable`, `php:8.2-fpm` con `pdo_mysql`/`opcache` y `mysql:5.7`)
- **Sin Docker:** PHP 8.0+, MySQL 5.7+ o MariaDB 10.3+ y extensión PDO + `pdo_mysql` habilitada

### 1. Clonar el repositorio

```bash
git clone https://github.com/ejm1972/app-gym.git
cd app-gym
```

### 2. Opción A — Levantar con Docker (desarrollo)

1. Copiá el archivo de variables de entorno y ajustá los valores si hace falta:

```bash
cp docker/.env.example docker/.env
```

2. Creá el volumen y la red externa requeridos por `docker/docker-compose.dev.yml` (solo la primera vez):

```bash
docker volume create app-gym_mysql_data
docker network create nginx-proxy_net
```

3. Levantá los contenedores:

```bash
docker compose -f docker/docker-compose.dev.yml --env-file docker/.env up -d --build
```

4. Creá la configuración de base de datos desde la plantilla (ver paso 3 de la Opción B):

```bash
cp config/database_ejemplo.php config/database.php
```

5. Importá el esquema en MySQL (expuesto en el puerto `${DB_EXTERNAL_PORT}`, por defecto `3406`, o ejecutando dentro del contenedor `app-gym_db`):

```bash
docker exec -i app-gym_db mysql -u root -p app_gym < bd/01_schema.sql
```

> Si no importás los scripts de `bd/`, podés crear únicamente el usuario `admin` ejecutando `docker exec -it app-gym_php php docker/init_admin.php`.

> **Nota para producción/VPS:** En `docker/` también se incluyen `setup.sh`, `deploy.sh`, `docker-compose.prod.yml` y `prod.dockerfile` pensados para desplegar detrás de `nginx-proxy` + `acme-companion`.

### 3. Opción B — Instalación local sin Docker

#### Crear la base de datos

```bash
mysql -u root -p < bd/01_schema.sql
```

O importar `bd/01_schema.sql` desde phpMyAdmin / DBeaver.

#### Datos de llenado (idempotentes, opcional)

En `bd/` hay scripts pensados para poblar datos sin duplicar registros aunque se ejecuten múltiples veces (editando `@USERNAME` si querés poblar otro usuario):

1. `bd/02_datos_llenado_usuario_ejercicios.sql` — Crea el usuario (por defecto `admin`) si no existe y carga el catálogo unificado de 41 ejercicios.
2. `bd/03_datos_llenado_rutina_pre_operatoria.sql` — Carga la "Rutina Pre Operatoria" para ese usuario (requiere el paso 1).
3. `bd/04_datos_llenado_rutina_202608.sql` — Carga la "Rutina Pre-Operatoria 202608" para ese usuario (requiere el paso 1).

#### Configurar la conexión

Copiá el archivo plantilla y ajustá las variables de entorno o los valores por defecto:

```bash
cp config/database_ejemplo.php config/database.php
```

```php
// config/database.php lee las credenciales desde variables de entorno
// y usa estos valores por defecto si no están definidas:
define('DB_HOST', getenv('DB_HOST') ?: 'localhost');
define('DB_PORT', getenv('DB_PORT') ?: '3306');
define('DB_NAME', getenv('DB_NAME') ?: 'app_gym');
define('DB_USER', getenv('DB_USER') ?: 'root');
define('DB_PASS', getenv('DB_PASS') ?: '');
define('DB_CHARSET', getenv('DB_CHARSET') ?: 'utf8mb4');
```

#### Levantar el servidor

**Desarrollo (PHP built-in):**
```bash
php -S localhost:8080
```
Abrí → [http://localhost:8080](http://localhost:8080)

**XAMPP / Laragon:**
Colocá la carpeta en `htdocs/` (o configurá un VirtualHost apuntando a la raíz del proyecto, ya que las rutas usan `/` absoluto).

**Apache / Nginx (producción):**
Apuntá el `DocumentRoot` a la carpeta del proyecto (en `docker/nginx.dev.conf` y `docker/nginx.prod.conf` tenés ejemplos de configuración para Nginx).

---

## 📁 Estructura del proyecto

```
app-gym/
├── assets/
│   └── css/
│       └── style.css               # Sistema de diseño completo
├── bd/
│   ├── 01_schema.sql                               # Esquema de la base de datos (reinicia tablas)
│   ├── 02_datos_llenado_usuario_ejercicios.sql     # Llenado idempotente: usuario + 41 ejercicios
│   ├── 03_datos_llenado_rutina_pre_operatoria.sql  # Llenado idempotente: Rutina Pre Operatoria
│   └── 04_datos_llenado_rutina_202608.sql          # Llenado idempotente: Rutina Pre-Operatoria 202608
├── config/
│   ├── database.php                # ⚠️ No commiteado (.gitignore)
│   └── database_ejemplo.php        # Plantilla de configuración (variables de entorno)
├── docker/
│   ├── .env.example                # Plantilla de variables para Docker
│   ├── dev.dockerfile              # Imagen PHP 8.2-FPM para desarrollo
│   ├── prod.dockerfile             # Imagen PHP 8.2-FPM para producción
│   ├── docker-compose.dev.yml      # Stack desarrollo (nginx + php + mysql 5.7)
│   ├── docker-compose.prod.yml     # Stack producción
│   ├── nginx.dev.conf              # Configuración Nginx dev
│   ├── nginx.prod.conf             # Configuración Nginx prod
│   ├── php-config.dev.ini          # Configuración PHP dev
│   ├── php-config.prod.ini         # Configuración PHP prod
│   ├── init_admin.php              # Script CLI para crear usuario admin
│   ├── setup.sh                    # Setup inicial en VPS
│   └── deploy.sh                   # Script de deploy al VPS
├── includes/
│   ├── auth.php                    # Login, registro, CSRF, sesiones
│   ├── header.php                  # Layout: sidebar + HTML head
│   └── footer.php                  # Cierre HTML
├── index.php                       # Login / Registro
├── dashboard.php                   # Panel principal con stats
├── exercises.php                   # CRUD de ejercicios
├── routines.php                    # Gestión de rutinas, días, bloques y ejercicios
├── workout.php                     # Sesión de entrenamiento en vivo
├── save_set.php                    # Endpoint JSON para guardar series y detectar PR
├── history.php                     # Historial de sesiones
├── logout.php                      # Cierre de sesión
├── LICENSE                         # Licencia GNU GPL v3
└── README.md
```

---

## 🗄️ Esquema de base de datos

```text
users
  ├── exercises                     (biblioteca por usuario)
  ├── routines                      (rutinas de entrenamiento)
  │     └── routine_days            (días de cada rutina)
  │           └── routine_blocks    (bloques: TRADITIONAL, CIRCUIT, SUPERSET)
  │                 └── routine_exercises (ejercicios, series, reps/tiempo, peso, RPE, subgrupo)
  └── workout_sessions              (sesiones iniciadas, ligadas opcionalmente a rutina y día)
        └── session_sets            (series registradas con peso, reps, RPE e indicador is_pr)
```

---

## 🔒 Seguridad

- Contraseñas hasheadas con `password_hash()` — bcrypt (`PASSWORD_BCRYPT` en registro / `PASSWORD_DEFAULT` en seed CLI)
- Protección CSRF en todos los formularios (`verifyCsrf()`)
- Queries con PDO y prepared statements — previene SQL injection
- Validación de pertenencia por `user_id` en las operaciones del usuario

---

## 🛠️ Tecnologías

- **Backend:** PHP 8+ (PHP 8.2 en Docker) puro — sin frameworks
- **Base de datos:** MySQL 5.7+ / MariaDB con PDO
- **Frontend:** HTML5 + CSS vanilla + JavaScript vanilla (sin librerías externas)
- **Tipografía:** Bebas Neue + DM Sans (Google Fonts)
- **Contenedores (opcional):** Docker Compose + Nginx + PHP-FPM

---

## 📝 Licencia

GNU General Public License v3.0 (GPL-3.0) — ver el archivo [LICENSE](LICENSE) para más detalles.
