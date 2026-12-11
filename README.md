# Apples Inventory Application

A containerized Node.js application that displays apple inventory stored in MongoDB.

The infrastructure is defined as code using Docker Compose. The application runs with multiple replicas behind an Nginx reverse proxy, providing load balancing and improved availability.

## Architecture

The system consists of four logical components:

1. **Nginx** – Reverse proxy, public entry point, and load balancer.
2. **Node.js + Express** – Three application replicas serving the REST API.
3. **MongoDB** – Database storing inventory information.
4. **Docker Compose** – Defines and manages the infrastructure, networking, volumes, and services.

All containers communicate through a dedicated Docker bridge network named `apples-network`.

Only Nginx exposes a port to the host machine.

### Architecture Diagram

```text
                       Browser
                          |
                          | HTTP :80
                          v
                  +---------------+
                  |     Nginx     |
                  | Reverse Proxy |
                  | Load Balancer |
                  +---------------+
                          |
              Round Robin Load Balancing
                 /        |        \
                v         v         v
          +---------+ +---------+ +---------+
          | Node.js | | Node.js | | Node.js |
          | App #1  | | App #2  | | App #3  |
          |  :3000  | |  :3000  | |  :3000  |
          +---------+ +---------+ +---------+
                 \        |        /
                  \       |       /
                   v      v      v
                  +---------------+
                  |    MongoDB    |
                  |    :27017     |
                  +---------------+
```

### Load Balancing

Nginx distributes incoming requests between the three application replicas using the Round Robin algorithm.

The configuration uses Docker's embedded DNS resolver to dynamically resolve the application service:

- Resolver: `127.0.0.11`
- Upstream service: `app:3000`
- Load balancing algorithm: Round Robin

An `X-Upstream-Addr` response header is configured to help identify which application replica handled each request.

### Failover

The application runs with three replicas to improve service availability.

A replica failure was simulated by stopping one application container. Nginx logged an upstream connection failure and temporarily disabled the unavailable upstream.

The test also exposed a brief HTTP 502 response during the failure. Subsequent requests were served by the remaining replicas.

This demonstrates why failover behavior must be tested, monitored, and tuned rather than assuming that multiple replicas guarantee uninterrupted availability.

## Technologies

- Node.js 22
- Express.js
- MongoDB 8
- Docker
- Docker Compose v2
- Nginx
- Linux containers
- GitHub Actions
- GitHub Container Registry (GHCR)
- Shell scripting

## Prerequisites

- Docker Engine or Docker Desktop
- Docker Compose v2
- Git

## Project Structure

```text
apples-app/
├── .github/
│   └── workflows/
│       └── ci.yml
├── app/
│   ├── public/
│   │   └── index.html
│   ├── src/
│   │   ├── routes/
│   │   │   └── apples.js
│   │   ├── database.js
│   │   └── server.js
│   ├── Dockerfile
│   ├── package.json
│   └── package-lock.json
├── database/
│   └── init.js
├── nginx/
│   └── default.conf
├── scripts/
│   ├── provision.sh
│   └── deploy.sh
├── tests/
│   ├── test-api.sh
│   └── test-database.sh
├── docker-compose.yml
└── README.md
```

## Getting Started

Clone the repository:

```bash
git clone <YOUR_REPOSITORY_URL>
cd apples-app
```

Make the provisioning script executable:

```bash
chmod +x scripts/provision.sh
```

Build and start the infrastructure:

```bash
./scripts/provision.sh
```

The provisioning script:

1. Verifies that Docker is running.
2. Builds the application image.
3. Starts MongoDB, Nginx, and three application replicas.
4. Waits until all five containers report a healthy status.

Open the application:

http://localhost

## API

Endpoint:

```http
GET /api/apples
```

Example response:

```json
{
  "name": "apples",
