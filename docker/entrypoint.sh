#!/bin/sh
# Runs every time the container starts.
# Stop at the first error, so a broken start is easy to see in the logs.
set -e

# 1. Create or update the database tables. Migrations that already ran are skipped.
echo "Applying database migrations..."
cd /migrate
./node_modules/.bin/prisma migrate deploy

# 2. Start the web server. "exec" makes it the main process of the container,
#    so it gets the stop signal from Docker or Kubernetes directly.
echo "Starting Umami..."
cd /app
exec node server.js
