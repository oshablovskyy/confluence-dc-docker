# Confluence Data Center - Local Instance

This project helps you to start/manage Confluence Data Center evaluation instance using Docker Compose, so your can test your scenarios on local real Confluence DC instance.  
For example, it could be useful for development activities, backup/recovery scenarios validation, etc

## Prerequisites

- Docker Desktop (or Docker Engine + Docker Compose v2) or Rancher Desktop or other alternatives (whatever that helps you run docker and supports docker compose)
- **Docker Desktop memory: 6 GB minimum** (Settings > Resources > Memory)
- An Atlassian account for generating a free trial license

## Quick Start

### 1. Configure (optional)

```bash
cp .env.example .env
# Edit .env to customize version, ports, or memory settings
```

### 2. Start

```bash
make start
```

### 3. Setup Wizard (one time operation)

1. Open http://localhost:8090 in your browser
2. Wait for Confluence to finish starting (usual start might take up to 5 minutes or 7-10 minutes or more on first launch) 
3. Select **Trial installation**
4. When prompted for a license:
   - Go to https://my.atlassian.com/license/evaluation
   - Select **Confluence (Data Center)** as the product
   - Copy the **Server ID** shown in the setup wizard
   - Generate and paste the trial license key
5. Configure cluster: keep defaults as "Non-clustered (single node)"
6. If appears (it depends on atlassian docker version)  
On the **database configuration** page, select **Direct JDBC** and enter:
   - Driver Class Name: `org.postgresql.Driver`
   - Database URL: `jdbc:postgresql://postgres:5432/confluence`
   - User Name: `confluence`
   - Password: `confluence`

   **Important:** The hostname must be `postgres` (Docker service name),
   NOT `localhost`. Click **Next** and **wait up to 5 minutes**
   (do NOT reload the page while the database schema is being created)
7. Select **Example Site** for initial content (recommended for testing)
8. Select **Manage users and groups within Confluence**
9. Create your admin account
10. Press "Start" button
11. Create a space to store your work and publish first page
12. Confluence is ready in general. Optionally you might want to review/tune settings in Confluence administration/User profile/User settings/etc 


### Verification
Start time is vary depends on your workstation capacity, you have to wait, because **usual start might take up to 5 minutes or 7-10 minutes or more on first launch**
```bash
# First run, status before configuration wizard execution
% curl http://localhost:8090/status
{"state":"FIRST_RUN"}%
# Next runs
% curl http://localhost:8090/status
{"state":"RUNNING"}%
``` 


## Make Targets

| Target | Description |
|---|---|
| `make help` | Show all available targets |
| `make start` | Start Confluence and PostgreSQL containers |
| `make stop` | Stop all containers (data preserved) |
| `make restart` | Restart all containers |
| `make status` | Show container status and health |
| `make stats` | Show container resource usage (CPU, memory, I/O) |
| `make logs` | Follow logs for all containers |
| `make logs-confluence` | Follow Confluence container logs |
| `make logs-db` | Follow PostgreSQL container logs |
| `make clean` | Stop and remove containers (data preserved in volumes) |
| `make reset` | Stop, remove containers AND delete all data (destructive) |
| `make shell` | Open bash shell in Confluence container |
| `make db-shell` | Open psql shell in PostgreSQL container |
| `make url` | Print the Confluence URL |
| `make version` | Show Confluence image version |

## Configuration

All settings are managed through the `.env` file. Copy `.env.example`
to `.env` and adjust as needed.

| Variable | Default | Description |
|---|---|---|
| `CONFLUENCE_VERSION` | `10.2.3` | Confluence Docker image tag |
| `CONFLUENCE_PORT` | `8090` | Host port for Confluence web UI |
| `SYNCHRONY_PORT` | `8091` | Host port for Synchrony (collaborative editing) |
| `JVM_MIN_MEMORY` | `512m` | JVM minimum heap size |
| `JVM_MAX_MEMORY` | `2048m` | JVM maximum heap size |
| `POSTGRES_DB` | `confluence` | PostgreSQL database name |
| `POSTGRES_USER` | `confluence` | PostgreSQL username |
| `POSTGRES_PASSWORD` | `confluence` | PostgreSQL password |

## Data Persistence

Data is stored in Docker named volumes:

| Volume | Purpose |
|---|---|
| `confluence-home` | Confluence application data, attachments, indexes |
| `confluence-postgres-data` | PostgreSQL database files |

Data persists across `make stop` and `make clean`. Only `make reset`
deletes the volumes (with confirmation prompt).

## Troubleshooting

**Setup wizard stuck at database page** --
The DB schema creation runs in the background and takes up to 5 minutes.
Do NOT reload the page during this step. If the page shows an error,
run `make reset && make start` and try the setup wizard again from scratch.
Ensure Docker Desktop has at least 6 GB RAM allocated.

**Confluence takes too long to start** --
First startup initializes the application. Check progress with
`make logs-confluence`. Allow up to 5 minutes.

**Out of memory / stuck thread timeouts** --
Docker Desktop must have at least **6 GB RAM** allocated
(Settings > Resources > Memory). Check with `docker stats`.
You can also increase `JVM_MAX_MEMORY` in `.env` (e.g., `3072m`).

**Port conflict** --
Change `CONFLUENCE_PORT` in `.env` if port 8090 is already in use.

**Fresh start** --
Run `make reset` to destroy all data and start from scratch.
