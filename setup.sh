#!/bin/bash
# setup.sh - rebuild the home server on a fresh Ubuntu install.
#
# Usage:   sudo ./setup.sh <username> <tailscale-machine-name>
# Example: sudo ./setup.sh yaw my-machine.my-tailnet.ts.net
#
# Run it from the repo folder, next to the scripts/ folder.
# Every step is safe to run twice. Secrets and logins stay manual.

if [ "$EUID" -ne 0 ]; then
    echo "Run this with sudo."
    exit 1
fi

user="$1"
name="$2"

if [ -z "$user" ] || [ -z "$name" ]; then
    echo "Usage: sudo $0 <username> <tailscale-machine-name>"
    exit 1
fi

if ! id "$user" > /dev/null 2>&1; then
    echo "Error: user $user does not exist"
    exit 1
fi

home=$(getent passwd "$user" | cut -d: -f6)
src="$(cd "$(dirname "$0")" && pwd)/scripts"

if [ ! -d "$src" ]; then
    echo "Error: $src not found. Run this from the repo folder."
    exit 1
fi

step() {
    echo
    echo "== $1 =="
}

# add_cron <user> <line>: adds the line to that user's crontab only if missing
add_cron() {
    local u="$1" line="$2" current
    current=$(crontab -u "$u" -l 2> /dev/null)
    if echo "$current" | grep -qF -- "$line"; then
        echo "  already there: $line"
    else
        { echo "$current"; echo "$line"; } | crontab -u "$u" -
        echo "  added: $line"
    fi
}

step "1. Packages"
apt-get update -qq
apt-get install -y openssh-server nginx lm-sensors ufw

step "2. Folders"
mkdir -p "$home/scripts" "$home/backups" /etc/ssl/tailscale
chown "$user:$user" "$home/scripts" "$home/backups"

step "3. Scripts"
for f in "$src"/*.sh; do
    dest="$home/scripts/$(basename "$f")"
    cp "$f" "$dest"
    sed -i -e "s|/home/yaw|$home|g" -e "s|my-machine.my-tailnet.ts.net|$name|g" "$dest"
    chmod +x "$dest"
    chown "$user:$user" "$dest"
    echo "  installed $(basename "$f")"
done

step "4. PATH"
path_line='export PATH="$HOME/scripts:$PATH"'
touch "$home/.bashrc"
if grep -qxF "$path_line" "$home/.bashrc"; then
    echo "  already in .bashrc"
else
    echo "$path_line" >> "$home/.bashrc"
    echo "  added to .bashrc"
fi

step "5. Keep running with the lid closed"
mkdir -p /etc/systemd/logind.conf.d
cat > /etc/systemd/logind.conf.d/lid.conf << 'LIDCONF'
[Login]
HandleLidSwitch=ignore
HandleLidSwitchExternalPower=ignore
HandleLidSwitchDocked=ignore
LIDCONF
systemctl kill -s HUP systemd-logind
echo "  lid settings written"

step "6. SSH keys-only login"
mkdir -p /etc/ssh/sshd_config.d
if [ -s "$home/.ssh/authorized_keys" ]; then
    echo "PasswordAuthentication no" > /etc/ssh/sshd_config.d/00-keys-only.conf
    if sshd -t; then
        systemctl reload ssh
        echo "  password login disabled"
    else
        rm -f /etc/ssh/sshd_config.d/00-keys-only.conf
        echo "  sshd test failed, change undone"
    fi
else
    echo "  skipped: $home/.ssh/authorized_keys is empty or missing"
    echo "  Add your public key first (ssh-copy-id), then run this script again."
fi

step "7. Cron jobs"
echo " user crontab:"
add_cron "$user" "0 20 * * * $home/scripts/backup.sh"
add_cron "$user" "*/5 * * * * $home/scripts/health.sh"
add_cron "$user" "*/5 * * * * $home/scripts/alert.sh"
echo " root crontab:"
add_cron root "*/5 * * * * $home/scripts/report-html.sh"
add_cron root "*/5 * * * * $home/scripts/health-report.sh"
add_cron root "0 3 * * 1 $home/scripts/renew-cert.sh"

step "8. nginx HTTPS and redirect"
cert="/etc/ssl/tailscale/$name.crt"
site="/etc/nginx/sites-available/default"
if [ -f "$cert" ]; then
    [ -f "$site.bak" ] || cp "$site" "$site.bak"
    cat > "$site" << 'NGINXCONF'
server {
    listen 80 default_server;
    listen [::]:80 default_server;
    server_name _;
    return 301 https://@NAME@$request_uri;
}

server {
    listen 443 ssl default_server;
    listen [::]:443 ssl default_server;
    ssl_certificate /etc/ssl/tailscale/@NAME@.crt;
    ssl_certificate_key /etc/ssl/tailscale/@NAME@.key;
    root /var/www/html;
    index index.html index.htm index.nginx-debian.html;
    server_name @NAME@;
    location / {
        try_files $uri $uri/ =404;
    }
}
NGINXCONF
    sed -i "s|@NAME@|$name|g" "$site"
    if nginx -t 2> /dev/null; then
        systemctl reload nginx
        echo "  nginx reloaded"
    else
        cp "$site.bak" "$site"
        echo "  nginx test failed, original config restored"
    fi
else
    echo "  skipped: no certificate yet at $cert"
fi

step "9. Firewall (last, so a mistake cannot lock you out earlier)"
ufw allow OpenSSH
ufw allow 80/tcp
ufw allow 443/tcp
ufw --force enable
ufw status

echo
echo "== Still to do by hand =="
if ! command -v tailscale > /dev/null 2>&1; then
    echo "- Install Tailscale, then run: sudo tailscale up"
fi
if [ ! -f "$cert" ]; then
    echo "- Get the certificate: sudo $home/scripts/renew-cert.sh"
    echo "  then run this script again to turn on HTTPS"
fi
if [ ! -f "$home/.alert.conf" ]; then
    echo "- Create $home/.alert.conf with BOT_TOKEN and CHAT_ID, then chmod 600 it"
fi
echo "- Put your own index.html in /var/www/html/"
