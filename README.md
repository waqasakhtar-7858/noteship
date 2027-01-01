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

## Health check

`GET /api/health` tells us if the app can really do its work. It needs no login.

| Status | Meaning |
|---|---|
| `200` | The app is running and the database answered |
| `503` | The app is running, but the database failed or did not answer in 3 seconds |

Umami also has `/api/heartbeat`. That one only shows that the web server is
running, so it stays `200` even when the database is down.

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
