#!/bin/bash


name="my-machine.my-tailnet.ts.net"
cert="/etc/ssl/tailscale/$name.crt"
key="/etc/ssl/tailscale/$name.key"


if ! tailscale cert --cert-file "$cert" --key-file "$key" "$name"; then
  echo "Certificate renewal failed"
  exit 1 
fi


if ! nginx -t 2>/dev/null; then
    echo "$(date '+%Y-%m-%d %H:%M') | nginx config test FAILED, not reloading" >> /var/log/renew-cert.log
    exit 1 
fi

systemctl reload nginx
echo "$(date '+%Y-%m-%d %H:%M') | renew check ok, nginx reloaded" >> /var/log/renew-cert.log
 
