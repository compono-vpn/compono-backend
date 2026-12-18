# compono-backend

Compono VPN's panel backend: a fork of Remnawave backend (NestJS, Prisma, Postgres, Redis), rebranded and extended.

- Checks: `bash scripts/check.sh` (Prisma generate, type check, lint, unit tests). The Stop hook and CI both run it.
- Before saying a change works, use the `verify` skill.
- This is a fork. Keep Compono changes small and isolated so the next upstream rebase stays cheap, and record every divergence in `UPSTREAM.md`.
- `package.json`'s version is stuck at the upstream base and means nothing; releases use git tags.
- Users in Russia depend on this for access. A change that breaks subscription links or node config cuts paying users off, so treat those paths as critical.
