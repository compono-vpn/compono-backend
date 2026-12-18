#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
[ -d node_modules ] || npm ci
npm run migrate:generate
npx tsc --noEmit -p tsconfig.json
npm run lint
npx ts-node --transpile-only -P tsconfig.json src/modules/nodes/utils/reconcile-diff.test.ts
npx ts-node --transpile-only -P tsconfig.json src/common/utils/network/is-trusted-internal-source.test.ts
npx ts-node --transpile-only -P tsconfig.json src/modules/subscription-template/generators/xray.generator.service.test.ts
npx ts-node -r tsconfig-paths/register --transpile-only -P tsconfig.json src/common/helpers/xray-config/xray-config.validator.test.ts
npx ts-node --transpile-only -P tsconfig.json src/common/database/build-database-url.test.ts
