# Dev Environment

Docker-based local development stack for PHP projects with automatic virtual host routing.

## Requirements

- [Docker Desktop](https://www.docker.com/products/docker-desktop/) (Windows/Mac) or Docker Engine + Docker Compose (Linux)
- Ports **80**, **3306**, and **6379** available on your machine (configurable in `.env`)

## Quick Start

```bash
cd F:\
docker compose up -d --build
```

First run will build the PHP images (takes a few minutes). Subsequent starts are instant.

## URLs

Any folder inside `projects/` is automatically available as `<folder-name>.localhost`:

| URL | Description |
|-----|-------------|
| `http://localhost` | Directory listing of all projects |
| `http://<project>.localhost` | Any project folder |
| `http://phpmyadmin.localhost` | phpMyAdmin (database UI) |

Chrome resolves `*.localhost` automatically. Firefox users may need to add project hostnames to `network.dns.localDomains` in `about:config`.

## Stack

| Service | Details |
|---------|---------|
| **Nginx** | Reverse proxy with wildcard vhost routing |
| **PHP 7.4 / 8.0 / 8.2** | FPM containers with Composer, Node.js, imagick, redis, gd, intl, etc. |
| **MariaDB 10.11** | MySQL-compatible database |
| **Redis 7** | Caching and sessions |
| **phpMyAdmin** | Web-based database management |

## Web Root Detection

Nginx automatically detects the public directory per project:

- `web/index.php` found → serves from `web/` (Craft CMS)
- `public/index.php` found → serves from `public/` (Laravel)
- Neither found → serves from project root

## Assigning PHP Versions

All projects default to **PHP 8.2**. To change a project's PHP version, edit `docker/nginx/php-versions.conf`:

```nginx
"my-legacy-project"   php74:9000;
"old-craft-site"      php80:9000;
```

Then restart nginx:

```bash
docker compose restart nginx
```

## Database Access

| Context | Host | Port | User | Password |
|---------|------|------|------|----------|
| From your machine | `localhost` | `3306` | `root` | `root` |
| From project code (inside Docker) | `mysql` | `3306` | `root` | `root` |
| phpMyAdmin | `http://phpmyadmin.localhost` | — | `root` | `root` |

The root password is configurable in `.env`.

## Persistent Data

| Path | Contents |
|------|----------|
| `projects/` | Your project files (bind-mounted, edit freely) |
| `data/mysql/` | MariaDB data files |
| `data/redis/` | Redis dump |

None of this is baked into Docker images. The `data/` directory is gitignored.

## Common Commands

```bash
# Start
docker compose up -d

# Stop
docker compose down

# Rebuild after Dockerfile changes
docker compose up -d --build

# Force recreate containers (fixes "container name already in use" errors)
docker compose up --force-recreate

# View logs
docker compose logs -f nginx
docker compose logs -f php82

# Composer (specify the PHP container you need)
docker compose exec php82 composer install -d /var/www/projects/MyProject

# npm
docker compose exec php82 npm install --prefix /var/www/projects/MyProject

# Laravel artisan
docker compose exec php82 php /var/www/projects/MyProject/artisan migrate

# Craft CMS CLI
docker compose exec php82 php /var/www/projects/MySite/craft migrate/all

# MySQL CLI
docker compose exec mysql mariadb -u root -proot

# Shell into a container
docker compose exec php82 bash
```

## Configuration

Environment variables in `.env`:

| Variable | Default | Description |
|----------|---------|-------------|
| `MYSQL_ROOT_PASSWORD` | `root` | MariaDB root password |
| `HTTP_PORT` | `80` | Nginx port on host |
| `MYSQL_PORT` | `3306` | MariaDB port on host |
| `REDIS_PORT` | `6379` | Redis port on host |

## File Structure

```
F:\
├── docker-compose.yml
├── .env
├── docker/
│   ├── nginx/
│   │   ├── default.conf            # Nginx vhost config
│   │   └── php-versions.conf       # Project → PHP version mapping
│   ├── php/
│   │   ├── 7.4/Dockerfile
│   │   ├── 8.0/Dockerfile
│   │   └── 8.2/Dockerfile
│   └── mysql/
│       └── my.cnf
├── data/                            # Persistent (gitignored)
│   ├── mysql/
│   └── redis/
└── projects/                        # Your projects
```
