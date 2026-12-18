# Review instructions

Failure in this repo means paying users lose VPN access, or one user can read another user's subscription or keys. That's always Important.

- A claim about behavior needs a file and a line as evidence.
- If a bug is part of a pattern, say so, so every case gets fixed.
- When subscription templates or xray config generation change, check the output still validates for every client type.
- When auth or internal-source checks change, check nothing internal became reachable from outside.
- When the diff touches upstream files, check `UPSTREAM.md` records the divergence.
- Skip lockfiles, generated Prisma client, and anything `scripts/check.sh` already checks.
- Style and naming are a Nit. Report five of those at most.
