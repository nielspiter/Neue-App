#!/usr/bin/env bash
# Holt den vollen tasteskill-Stand (Assets + Prüfskripte) zum Lesen nach /tmp – nie ins Repo.
# Fester Stand, damit keine ungeprüfte neue Fassung hereinkommt.
set -euo pipefail
STAND=952435f63acece7d2fcb4b4d3c1786c1c43603e0
ZIEL=${1:-/tmp/taste-skill}
if [ ! -d "$ZIEL/.git" ]; then
  GIT_LFS_SKIP_SMUDGE=1 git clone -q --filter=blob:none https://github.com/Leonxlnx/taste-skill.git "$ZIEL"
fi
git -C "$ZIEL" -c advice.detachedHead=false checkout -q "$STAND"
echo "tasteskill unter $ZIEL/skills/taste-skill (Stand ${STAND:0:7}). Prüfskript: node $ZIEL/skills/taste-skill/scripts/gate.mjs --help"
