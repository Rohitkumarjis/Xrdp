# Debian XFCE + XRDP for Railway

A Docker-based Debian Bookworm desktop with XFCE, XRDP and Xorg. Intended for a personal, authorized remote desktop.

## Railway deployment

1. Push this folder to a **new GitHub repository**.
2. In Railway, create a project and deploy the repository as a service. Railway detects the `Dockerfile` automatically.
3. Add these service variables:
   - `RDP_PASSWORD` = a long, unique password (required)
   - `RDP_USER` = `rdpuser` (optional)
4. In the service Settings → Networking, create a **TCP Proxy** for container port `3389`.
5. Connect using the TCP proxy hostname and port shown by Railway, from Microsoft Remote Desktop or another RDP client.

Do not use the Railway-generated HTTP domain for an RDP connection. RDP needs TCP proxy networking.

## Persistence

Attach a Railway Volume at `/home/rdpuser` if you want files in that user's home directory to survive container replacement/redeployment. If you change `RDP_USER`, mount the volume at `/home/<your-user>` instead. The container filesystem outside the mounted volume is ephemeral.

## Important

- Set your own strong password; there is no hard-coded default password.
- Do not expose RDP without a strong password.
- Railway resource limits and TCP proxy availability depend on your Railway plan/account. This repository cannot guarantee free or unlimited runtime.
- This is a containerized Linux desktop, not a full dedicated VPS. Some system-level operations requiring privileged access will not work.

## Railway persistence note

The Dockerfile intentionally does not declare a Docker `VOLUME` instruction because Railway's Dockerfile validator rejects it. If you want persistent user files, attach a Railway Volume in the service settings and mount it at `/home/rdpuser` (or the matching `/home/<RDP_USER>` path if you change `RDP_USER`).
