---
name: fxdocker
description: Guidelines to write a docker compose file for local development. Use when the user asks for a docker compose or a local database/service in Docker.
metadata:
  version: "1.0.0"
---

# fxdocker

If I ask for a docker compose, it is for development, so:

- First check whether the service is already running with `docker ps`.
- If the port is taken by another service, use the next free port.
- Don't use volumes.
- Use the latest image of the service.
