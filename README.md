*This project has been created as part of the 42 curriculum by aareslan.*

# Inception

## Description

This project aims to broaden knowledge of system administration using Docker. It involves setting up a small infrastructure composed of multiple services running in dedicated containers. The infrastructure includes:

- **NGINX** - Web server and reverse proxy
- **WordPress** - Content management system
- **MariaDB** - Relational database
- **Bonus Services** - Redis (caching), FTP (file transfer), Adminer (database management), and a custom static portfolio website

Each service runs in its own container with specific configurations, forming a complete web infrastructure.

## Instructions

### Prerequisites
- Docker and Docker Compose must be installed on your system

### Running the Project

```bash
# Build and start all containers
make

# Stop containers (without removing them)
make stop

# Remove containers and networks
make down

# Remove everything including volumes
make fclean
```

The infrastructure will be fully operational after running `make`. Access the services through your browser or configured ports.

## Project Details

### Docker Architecture

This project uses Docker to containerize each service, providing isolation, scalability, and consistency across environments. The `docker-compose.yml` orchestrates all containers, defining their configurations, networks, and volumes.

**Main Design Choices:**
- Each service runs in its own container for isolation and modularity
- Named Docker volumes store persistent data (databases, WordPress files)
- A custom bridge network enables secure inter-container communication
- Environment-specific configurations are stored in separate Dockerfiles and configuration files
- Secrets are stored as files rather than environment variables for enhanced security

### Technical Comparisons

#### Virtual Machines vs Docker

| Aspect | Virtual Machines | Docker |
|--------|------------------|--------|
| **Virtualization** | Full OS virtualization with hypervisor | OS-level containerization |
| **Kernel** | Each VM has its own kernel | Containers share host kernel |
| **Performance** | Slower startup, higher overhead | Lightweight, fast startup |
| **Resource Usage** | Significant (multiple GBs) | Minimal (MBs) |
| **Use Case** | Full OS isolation | Application isolation |

#### Secrets vs Environment Variables

**Environment Variables:**
- Easily readable in logs and via `docker inspect`
- Appear in process listings
- Not suitable for sensitive credentials

**Docker Secrets:**
- Securely mounted as read-only files in container memory
- Not exposed in environment or logs
- Better suited for passwords, API keys, database credentials
- Used in this project for database passwords and admin credentials

#### Docker Network vs Host Network

**Docker Bridge Network (Used in this project):**
- Creates isolated subnet for containers
- Containers communicate via internal DNS
- Ports not exposed to host unless explicitly defined
- Secure and flexible inter-container communication

**Host Network:**
- Container shares host's network stack
- All ports directly accessible on the host
- No isolation between container and host networking
- Less secure but lower latency

#### Docker Volumes vs Bind Mounts

**Docker Volumes (Used in this project):**
- Managed entirely by Docker
- Stored in Docker's managed directory
- Easier to backup and migrate
- Isolated from host filesystem
- Consistent across platforms

**Bind Mounts:**
- Directly link host filesystem paths to container paths
- Dependent on host directory structure
- Require proper permissions management
- More direct but less portable

This project uses named Docker volumes with local bind drivers to persistently store database data and WordPress files while maintaining security and portability.

## Resources

### Documentation & References
- [Official Docker Documentation](https://docs.docker.com/)
- [Docker Compose Reference](https://docs.docker.com/compose/compose-file/)
- [NGINX Configuration Guide](https://nginx.org/en/docs/)
- [WordPress CLI Documentation](https://developer.wordpress.org/cli/commands/)
- [MariaDB Official Documentation](https://mariadb.com/docs/)

### AI Usage

AI was used as a learning tool only:
- **Used for:** Understanding Docker concepts, explaining system administration principles, verifying implementation correctness
- **Not used for:** Debugging, code development, configuration implementation, or troubleshooting
- All debugging, implementation, and code development were completed manually
- AI was used to validate understanding and check learning completeness
