# linux-cron-automation

Cron-based Linux automation toolkit — DB backups, system health logging, log rotation, S3 sync, basic security audit and notifications.

**Purpose:** practical automation examples for DevOps/Linux tasks. Good as a portfolio piece.

## Features
- Daily MySQL backup (with rotation)
- System health snapshot every 5 minutes (CPU, memory, disk, top, docker stats if present)
- Daily log rotation & compression
- Sync logs/backups to AWS S3
- Weekly lightweight security audit (script checks common issues)
- Slack/Discord notifications for critical failures
- Config driven via `config/*.conf` (use `.example` files as templates)

## Quickstart

1. Clone repo:
```
git clone https://github.com/NahidCSERU/linux-cron-automation.git
cd linux-cron-automation
```
2. Create config files from examples:
```
cp config/db.conf.example config/db.conf
cp config/aws.conf.example config/aws.conf
cp config/slack.conf.example config/slack.conf
```

Edit `config/*.conf` and fill placeholders (do **not** commit real secrets).

3. Make scripts executable:
```
chmod +x scripts/*.sh
```

4. Prepare directories (script will create if not present, but run once manually):
```
mkdir -p logs/health logs/backup logs/security reports/health_reports reports/security_reports
```

5. Optional: install required tools

- `mysqldump` (from `mysql-client`), `awscli` (v2), `jq`, `gzip`, `tar`, `curl`, `find`, `df`, `free`, `top` (normally present).

- Security audit uses `lynis` if available; otherwise basic checks.

6. Crontab example (open crontab/crontab.example), then install via:
```
crontab crontab/crontab.example
```
## Files overview

See `scripts/` for bash scripts. Each script writes logs into logs/ and reports into reports/.

## Notes

- Keep `config/*.conf` out of git. Add this repo's `.gitignore` to exclude them.

- Test scripts manually before enabling via cron.