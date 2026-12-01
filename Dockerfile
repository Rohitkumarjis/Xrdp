FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive \
    TZ=Asia/Kolkata

RUN apt-get update && apt-get install -y --no-install-recommends \
    xrdp xorgxrdp xfce4 xfce4-goodies dbus-x11 dbus \
    xauth x11-xserver-utils xserver-xorg-core \
    sudo curl wget ca-certificates nano vim-tiny \
    pulseaudio pulseaudio-utils procps iproute2 \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# Configure Xorg access and XFCE session for the RDP user.
RUN mkdir -p /var/run/dbus /run/dbus /tmp/.X11-unix \
    && chmod 1777 /tmp/.X11-unix \
    && printf 'allowed_users=anybody\nneeds_root_rights=yes\n' > /etc/X11/Xwrapper.config \
    && adduser xrdp ssl-cert \
    && sed -i 's/^#\?use_vsock=.*/use_vsock=false/' /etc/xrdp/xrdp.ini \
    && printf '#!/bin/sh\nif [ -r "$HOME/.Xsession" ]; then\n  exec "$HOME/.Xsession"\nfi\nexec startxfce4\n' > /etc/xrdp/startwm.sh \
    && chmod 755 /etc/xrdp/startwm.sh

COPY start.sh /usr/local/bin/start-rdp
RUN chmod 755 /usr/local/bin/start-rdp

EXPOSE 3389
CMD ["/usr/local/bin/start-rdp"]
