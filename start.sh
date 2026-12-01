#!/bin/bash
set -Eeuo pipefail

RDP_USER="${RDP_USER:-rdpuser}"
RDP_PASSWORD="${RDP_PASSWORD:-}"

if [[ -z "$RDP_PASSWORD" ]]; then
  echo "ERROR: Set a strong RDP_PASSWORD environment variable in Railway."
  exit 1
fi

if ! id "$RDP_USER" >/dev/null 2>&1; then
  useradd -m -s /bin/bash "$RDP_USER"
fi
echo "$RDP_USER:$RDP_PASSWORD" | chpasswd
usermod -aG audio,video,sudo "$RDP_USER" || true
mkdir -p "/home/$RDP_USER" /run/dbus /var/run/dbus /tmp/.X11-unix
chmod 1777 /tmp/.X11-unix
chown -R "$RDP_USER:$RDP_USER" "/home/$RDP_USER"
printf 'startxfce4\n' > "/home/$RDP_USER/.Xsession"
chown "$RDP_USER:$RDP_USER" "/home/$RDP_USER/.Xsession"
chmod 700 "/home/$RDP_USER/.Xsession"

# Start system services. Keep the container alive and surface logs to Railway.
dbus-daemon --system --fork || true
service xrdp-sesman start
service xrdp start

# Railway health check / log stream; xrdp remains supervised by the container.
echo "XRDP is listening on port 3389. Login user: $RDP_USER"
tail -F /var/log/xrdp.log /var/log/xrdp-sesman.log
