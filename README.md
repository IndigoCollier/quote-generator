# Quote Generator

A Next.js application containerized with Docker, featuring a multi-stage production build and a docker-compose setup for local development.

---

## Project Structure

```
/app              → Next.js app router pages
/components
  /ui             → Reusable UI components
  /layout         → Layout components
/lib              → Utility functions and configs
Dockerfile        → Production build
docker-compose.yml → Development setup
.dockerignore     → Files to exclude from Docker
```

---

## Requirements

- [Docker Desktop](https://www.docker.com/products/docker-desktop/) installed and running

---

## Docker Commands

### Build the production image

```bash
docker build -t quote-generator .
```

### Run the production container

```bash
docker run -p 3000:3000 quote-generator
```

The app will be available at [http://localhost:3000](http://localhost:3000)

### Stop the container

```bash
docker ps                         # find the container ID
docker stop <container-id>
```

---

## docker-compose (Local Development)

docker-compose mounts your local files into the container, so edits are reflected instantly without rebuilding.

```bash
# Start the development server
docker-compose up

# Start in the background (detached mode)
docker-compose up -d

# Stop the containers
docker-compose down

# Rebuild the image after dependency changes
docker-compose up --build
```

The app will be available at [http://localhost:3000](http://localhost:3000)

---

## Dockerfile Stages Explained

This Dockerfile uses a **multi-stage build** to keep the final image small and secure.

| Stage | Name | Purpose |
|-------|------|---------|
| 1 | `deps` | Installs npm dependencies |
| 2 | `builder` | Copies source code and runs `npm run build` |
| 3 | `runner` | Final image — contains only what's needed to run the app |

Only the `runner` stage is shipped. Source code and dev tools are left behind, reducing image size and attack surface.

The app runs as a **non-root user** (`nextjs`) inside the container for security.

---

## Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `NODE_ENV` | `production` | Set to `development` by docker-compose automatically |
| `HOSTNAME` | `0.0.0.0` | Allows the app to accept connections from outside the container |
| `PORT` | `3000` | Port the app listens on |

To add your own environment variables, create a `.env.local` file in the project root (it is gitignored and dockerignored by default):

```bash
MY_VARIABLE=some_value
```

---

## Getting Started Without Docker

```bash
npm install
npm run dev
```

Open [http://localhost:3000](http://localhost:3000) to view the app.
