#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
cd "$REPO_ROOT"

for command in corepack go docker; do
  if ! command -v "$command" >/dev/null 2>&1; then
    echo "Missing prerequisite: $command" >&2
    exit 1
  fi
done

if [[ ! -f .env.worktree ]]; then
  bash scripts/init-worktree-env.sh .env.worktree
fi

set -a
# shellcheck disable=SC1091
. .env.worktree
set +a

corepack pnpm install --frozen-lockfile
bash scripts/ensure-postgres.sh .env.worktree
(cd server && go run ./cmd/migrate up)
