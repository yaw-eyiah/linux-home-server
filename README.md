# Linux Home Server

An old Dell Inspiron running Ubuntu, set up as a home server and managed with bash scripts and cron. I built it while learning Linux, to practice real admin tasks instead of only following tutorials.

I used an AI assistant as a tutor for code and explanations. I ran everything on my own hardware and debugged the errors myself.

## What it does

- Serves a website over HTTPS with nginx and a Tailscale certificate
- Accepts key-only SSH logins, behind a firewall
- Backs itself up nightly
- Watches its own health and sends me a Telegram message when something goes wrong
- Publishes two status pages that refresh automatically

## Scripts

| Script | Purpose |
| --- | --- |
| `count.sh` | Counts files in a folder by extension |
| `backup.sh` | Makes a dated backup and deletes ones older than 7 days |
| `analyze.sh` | Summarizes the nginx access log |
| `report-html.sh` | Publishes that summary as a web page |
| `health.sh` | Logs temperature, memory, disk and service status |
| `health-report.sh` | Publishes the health log as a web page |
| `alert.sh` | Sends a Telegram alert when a limit is crossed |
| `renew-cert.sh` | Renews the HTTPS certificate and reloads nginx safely |

Scripts run from cron and assume the username `yaw`, so replace `/home/yaw` with your own home folder. Alerts read a bot token from `~/.alert.conf`, which is not in this repo.

## What I learned

- Read the error message first. "Timed out" and "refused" mean different things.
- Test before applying: `nginx -t` before a reload, and a restore before trusting a backup.
- Most failures were small typos, like `wc -1` instead of `wc -l`.

## Limits

The server runs behind a phone hotspot, so it is only reachable through Tailscale. Its alerts can't report a loss of internet.
