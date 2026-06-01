# User Documentation (USER_DOC.md)

## Services Provided
The Inception stack provides the following services:
- **NGINX:** The main web server acting as the single entrypoint (via port 443 over HTTPS).
- **WordPress:** A fully functional content management system served by NGINX.
- **MariaDB:** The underlying database storing WordPress data.
- **Bonus Services:**
  - **Redis:** An in-memory cache to improve WordPress performance.
  - **FTP Server:** Allows file transfer access to the WordPress files.
  - **Adminer:** A web-based database management tool accessible on port `8080`.
  - **Static Website:** A custom static HTML/CSS/JS portfolio hosted on port `8081`.

## Starting and Stopping the Project
- **Start the project:** Run `make` in your terminal at the root of the project.
- **Stop the project:** Run `make stop` to halt the containers without destroying them. You can resume them with `make start`.
- **Tear down the project:** Run `make down` to remove the running containers and network. 

## Accessing the Websites
Before accessing the sites, ensure your local `/etc/hosts` file (or equivalent hosts file on Windows) redirects `aareslan.42.fr` to `127.0.0.1`.

- **Main WordPress Site:** Open `https://aareslan.42.fr` in your web browser. (You will get a warning about self-signed certificates. You can safely bypass it).
- **WordPress Admin Panel:** Open `https://aareslan.42.fr/wp-admin/` and log in.
- **Adminer:** Open `http://localhost:8080`.
- **Static Portfolio:** Open `http://localhost:8081`.

## Locating and Managing Credentials
Credentials and secrets are securely stored in the `secrets/` directory at the root of the project.
- `wp_admin_password.txt`: Password for the WordPress administrator.
- `wp_user_password.txt`: Password for the standard WordPress user.
- `db_password.txt`: Password for the WordPress database user.
- `db_root_password.txt`: MariaDB root password.
- `ftp_password.txt`: Password for FTP access.

You can update these text files *before* building the images to change credentials securely. Do NOT commit the `secrets/` folder to Git.

## Checking Service Status
To ensure that the services are running correctly:
1. Run `make ps` (or `docker compose -f srcs/docker-compose.yml ps`) to see the status of all containers. They should all say `Up`.
2. Run `make logs` to follow the live output from all containers to diagnose any warnings or errors.
