# Apples Inventory Application

A containerized Node.js application that displays apple inventory from MongoDB.

The entire infrastructure is defined as code using Docker Compose.

## Architecture

The system consists of three independent containers:

1. **Nginx** – Reverse proxy and public entry point.
2. **Node.js + Express** – Backend application and REST API.
3. **MongoDB** – Database storing inventory information.

All containers communicate through a dedicated Docker bridge network named `apples-network`.

Only Nginx exposes a port to the host machine.

```text
             Browser
                |
                | HTTP :80
                v
          +-----------+
          |   Nginx   |
          |  Port 80  |
          +-----------+
                |
                | HTTP :3000
                v
          +-----------+
          |  Node.js  |
          |  Express  |
          +-----------+
                |
                | MongoDB Protocol :27017
                v
          +-----------+
          |  MongoDB  |
          |  Database |
          +-----------+
```

## Technologies

- Node.js
- Express.js
- MongoDB
- Docker
- Docker Compose
- Nginx
- Linux containers

## Prerequisites

- Docker Engine or Docker Desktop
- Docker Compose v2
- Git

## Project Structure

```text
apples-app/
├── app/
│   ├── public/
│   ├── src/
│   │   ├── routes/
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
│   └── test-api.sh
├── tests/
│   └── test-api.sh
├── docker-compose.yml
└── README.md
```

## Getting Started

Clone the repository:

```bash
git clone <YOUR_REPOSITORY_URL>
cd apples-app
```

Build and start the infrastructure:

```bash
./scripts/provision.sh
```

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
  "qty": 5
}
```

## Database

MongoDB database: `applesdb`

Collection: `inventory`

Initial inventory:

| Item | Quantity | Rating |
|---|---:|---:|
| Apples | 5 | 3 |
| Bananas | 7 | 1 |
| Oranges | 6 | 2 |
| Avocados | 3 | 5 |

The database is initialized automatically when MongoDB starts with an empty data directory.

## Networking

The containers use a dedicated Docker bridge network.

Internal service communication:

- Nginx → `app:3000`
- Application → `mongodb:27017`

Only port 80 is published to the host.

MongoDB data is persisted using a named Docker volume.

## Health Checks

Docker Compose defines health checks for all services:

- MongoDB: verifies database availability using `mongosh`.
- Application: verifies the apples API endpoint.
- Nginx: verifies the API through the reverse proxy.

The application waits for MongoDB to become healthy before starting.

## Running Tests

Run the API integration test:

```bash
./tests/test-api.sh
```

## Stopping the Infrastructure

```bash
docker compose down
```

To remove containers and the database volume:

```bash
docker compose down -v
```

**Warning:** Removing the volume deletes persisted database data.

## Security Considerations

- MongoDB is not published to the host.
- The Node.js application is not published directly to the host.
- Nginx is the only public entry point.
- The database uses a persistent named volume.
- Containers run on a dedicated Docker network.

## Future Improvements

- GitHub Actions CI/CD pipeline.
- Automated unit and integration tests.
- Multiple application replicas.
- Load balancing.
- Monitoring and centralized logging.
