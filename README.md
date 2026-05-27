*This project has been created as part of the 42 curriculum by aareslan.*

# Inception 

## Description
This project aims to broaden knowledge of system administration by using Docker. It involves setting up a small infrastructure composed of different services running in dedicated containers. The infrastructure includes NGINX, WordPress, MariaDB, and additional bonus services (Redis, FTP, Adminer, and a custom static portfolio website).

## Instructions

To start the project:
1. Ensure Docker and Docker Compose are installed.
2. Clone this repository.
3. Run `make` at the root of the directory to build the images and start the containers in detached mode.
4. To stop the containers, use `make stop`.
5. To tear down the infrastructure and remove the containers, use `make down`.
6. To clean up everything including volumes, use `make fclean`.

## Resources and AI Usage
- **Resources:**
  - Official Docker documentation: https://docs.docker.com/
  - NGINX configuration guide: https://nginx.org/en/docs/
  - WordPress CLI documentation: https://developer.wordpress.org/cli/commands/
- **AI Usage:** AI was used to assist in structuring this documentation, verifying configuration requirements (like enforcing TLSv1.2/1.3 and Docker networking rules), and ensuring that all prerequisites of the 42 Inception subject were met successfully.

## Technical Explanations

### Virtual Machines vs Docker
Virtual Machines (VMs) virtualize an entire operating system, including the hardware, requiring a hypervisor and significant overhead. Docker, on the other hand, relies on OS-level virtualization. Containers share the host system's kernel, making them lightweight, faster to start, and less resource-intensive compared to VMs.

### Secrets vs Environment Variables
Environment variables are commonly used to pass configuration parameters to containers but can be insecure for sensitive data, as they might be exposed in logs or inspected via `docker inspect`. Docker Secrets provide a more secure mechanism by securely mounting credentials as read-only files within the container's memory, ensuring they are not persistently written to disk or exposed in the environment.

### Docker Network vs Host Network
Using the host network (`network_mode: host`) binds the container's network stack directly to the host machine, bypassing network isolation. Using a dedicated Docker Network (like bridge networks) creates an isolated subnet for containers, allowing them to communicate with each other securely using internal DNS resolution without exposing all their ports to the host by default.

### Docker Volumes vs Bind Mounts
Bind mounts link a specific path on the host system to a path inside a container. They are dependent on the host's directory structure and permissions. Docker Volumes are entirely managed by Docker, stored within Docker's managed storage directory on the host. They are easier to back up, migrate, and isolate from the core host file system compared to bind mounts. In this project, named Docker volumes with local bind options are used to securely store persistent database and web files.
