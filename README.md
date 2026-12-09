# Linux Home Server

An old Dell Inspiron running Ubuntu, set up as a home server and managed with bash scripts and cron. I built it while learning Linux, to practice real admin tasks instead of only following tutorials.

I used an AI assistant as a tutor for code and explanations. I ran everything on my own hardware and debugged the errors myself.

## What it does

- Serves a website over HTTPS with nginx and a Tailscale certificate
- Accepts key-only SSH logins, behind a firewall
- Backs itself up nightly
- Watches its own health and sends me a Telegram message naming whatever is wrong
- Tells me when it restarts after a power cut, and how long it was off
- Publishes two status pages that refresh automatically
- Rebuilds from this repo with one script

## Rebuild it

On a fresh Ubuntu Server install, copy this repo over and run:

```
sudo ./setup.sh <username> <tailscale-machine-name>
```

It installs the packages, copies the scripts, adds the cron jobs, sets up the firewall and, once a certificate exists, turns on HTTPS. Every step is safe to run twice. I tested it on a blank virtual machine, then ran it again to confirm nothing was duplicated.

A few things stay manual on purpose: installing Tailscale and logging in, the Telegram token in `~/.alert.conf` (never committed), and adding an SSH key. The script only disables password login once a key is in place, so it can't lock you out.

## Scripts

| Script | Purpose |
| --- | --- |
| `setup.sh` | Rebuilds the server on a fresh Ubuntu install |
| `count.sh` | Counts files in a folder by extension |
| `backup.sh` | Makes a dated backup and deletes ones older than 7 days |
| `analyze.sh` | Summarizes the nginx access log |
| `report-html.sh` | Publishes that summary as a web page |
| `health.sh` | Logs temperature, memory, disk and service status |
| `health-report.sh` | Publishes the health log as a web page |
| `alert.sh` | Sends a Telegram alert naming the failing service or the limit crossed |
| `boot-alert.sh` | Sends a Telegram message after a restart, with the downtime |
| `renew-cert.sh` | Renews the HTTPS certificate and reloads nginx safely |

`setup.sh` rewrites the home folder and the machine name in the scripts for you, so they don't have to match my setup.

## What I learned

- Read the error message first. "Timed out" and "refused" mean different things.
- Test before applying: `nginx -t` before a reload, and a restore before trusting a backup.
- Most failures were small typos, like `wc -1` instead of `wc -l`.
- A health check has to tell "stopped" from "never installed", or it raises false alarms forever.
- Cron does not catch up after a power cut, so I added a boot alert to find out when it happens.
- Test a setup script on a throwaway virtual machine, and run it twice.

## Limits

- The server sits behind a phone hotspot, so it is only reachable through Tailscale and drops when the hotspot does.
- Alerts need internet to reach Telegram, so they can't report an outage of the connection itself.
- Power cuts skip scheduled jobs. Missed backups and certificate checks are not rerun.
- All alert types share one cooldown flag, so a second kind of alert within the hour is logged but not sent. 
