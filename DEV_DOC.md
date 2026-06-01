# Developer Documentation (DEV_DOC.md)

## Setting up the Environment
To set up the project from scratch:
1. Ensure the host machine is a Virtual Machine running a Linux distribution (e.g., Debian) with Docker and Docker Compose installed.
2. Verify that the `secrets/` directory contains all required password files: `db_password.txt`, `db_root_password.txt`, `wp_admin_password.txt`, `wp_user_password.txt`, and `ftp_password.txt`.
3. Check `srcs/.env` to confirm the environment variables (e.g., `DOMAIN_NAME`, `WP_ADMIN_USER`, etc.). 
4. The project maps host volumes to `/home/aareslan/data/wordpress` and `/home/aareslan/data/mariadb`. The Makefile will automatically create these directories when running `make setup` or `make`.

## Building and Launching
The provided `Makefile` streamlines all Docker operations.
- `make` or `make all`: Creates the necessary data folders, builds the Docker images (calling the individual `Dockerfile` for each service), and starts them using `docker compose up -d --build`.
- `make re`: Completely removes volumes and containers, then rebuilds from scratch.

## Useful Commands
- `make ps`: Display the running containers.
- `make logs`: Stream logs for all containers.
- `docker compose -f srcs/docker-compose.yml exec <container_name> sh`: Get a shell inside a running container (e.g., `mariadb`, `wordpress`) for debugging.
- `docker system prune -af`: Clean up unused Docker resources (handled automatically in `make clean`).

## Data Persistence
The architecture separates configuration/code from persistent data.
- Data is kept alive through Docker Named Volumes linked to the host paths.
- **Database Data:** Mounted to `/var/lib/mysql` inside the MariaDB container, physically stored at `/home/aareslan/data/mariadb` on the host.
- **WordPress Files:** Mounted to `/var/www/html` inside the WordPress, Nginx, and FTP containers, physically stored at `/home/aareslan/data/wordpress` on the host.

Even if the containers are removed (`make down`), the data persists on the host. Data is only completely wiped if you run `make fclean`, which forces the removal of the `/home/aareslan/data/` directories.
