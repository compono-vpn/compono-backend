---
name: verify
description: Run compono-backend from a fresh clone and check a change end to end. Use before saying a change is done.
---

1. From a fresh clone: `npm ci`, then `npm run migrate:generate`.
2. Run `bash scripts/check.sh`. It must pass.
3. Start Postgres and Redis: `docker compose -f docker-compose-db-local.yml up -d`, then follow `DEVELOPMENT.md` to apply migrations and start the app.
4. Call the endpoint you changed. For subscription or xray config changes, fetch a subscription for a test user and check the generated config parses and matches what the change claims.
5. Paste the commands and their output in your report.
