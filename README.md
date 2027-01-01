# NoteShip

**Automated CI/CD Pipeline with Kubernetes Deployment for a Web Analytics App**

NoteShip is our semester project for DevOps and Cloud Computing Foundations
(CSC-341, Fall 2026). We take a real open-source application and build the
DevOps work around it: containers, a pipeline, deployment and monitoring.

## Team

- Waqas Akhtar
- Huraira Adnan
- Abdullah Aamir

## The application

The application is [Umami](https://github.com/umami-software/umami), version
3.5.1. It is a website analytics tool: it counts visits and page views and shows
them on a dashboard. It is written in TypeScript with Next.js, and it stores its
data in PostgreSQL.

## Run it with Docker

You need [Docker Desktop](https://www.docker.com/products/docker-desktop/) and
about 4 GB of free memory for the first build.

1. Create your settings file, then replace every `change-me` in it:

   ```
   cp .env.example .env
   ```

2. Build the image and start the app and its database:

   ```
   docker compose up --build -d
   ```

3. Wait until both containers show `healthy`:

   ```
   docker compose ps
   ```

4. Open http://localhost:3000. Umami creates a first user, `admin` with the
   password `umami`. Change this password after the first login.

| Command | What it does |
|---|---|
| `docker compose logs -f app` | Shows the app's log |
| `docker compose down` | Stops and removes the containers. The data stays. |
| `docker compose down -v` | Also deletes the database volume, with **all data** |

### How it works

- **`Dockerfile`** builds the app in separate stages. Only the finished app goes
  into the final image, and it runs as a normal user, not as root.
- **`docker/entrypoint.sh`** creates or updates the database tables, then starts
  the web server.
- **`compose.yaml`** starts PostgreSQL first, waits until it is healthy, and then
  starts the app. The data is stored in the named volume `db-data`.
- **`.env`** holds the passwords. Git ignores it, so it is never pushed.

## Credit and license

We did not write the application. All credit for it goes to Umami Software, Inc.
and its contributors. It is used under the MIT license, which is kept in
[LICENSE](LICENSE).

The original project has its own Dockerfile, Compose, Podman, hosting and GitHub
Actions files. We left those out of the import, because writing the DevOps files
is our work in this project.

## Use of AI

We used Claude, an AI assistant, to help write the DevOps files and documentation.
Commits made with its help have a `Co-Authored-By` line.
