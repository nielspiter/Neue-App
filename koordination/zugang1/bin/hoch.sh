#!/bin/bash
# hoch.sh: cznay1 abgleichen (Titel mit [skip ci]), Anhänge-Zusammenstöße mit beiden Seiten lösen, hochladen.
cd "${CZNAY1_DIR:?CZNAY1_DIR = Arbeitskopie von cznay1}" || exit 1
for i in 1 2 3; do
  git fetch -q origin claude/project-thread-cznay1
  git merge -q --no-edit -m "Abgleich cznay1 [skip ci]" FETCH_HEAD >/dev/null 2>&1
  for f in $(git diff --name-only --diff-filter=U); do echo "Zusammenstoß: $f"; python3 "$(dirname "$0")/beide.py" "$f"; done
  git add -A; git commit -q -m "Abgleich cznay1 [skip ci]" 2>/dev/null
  if grep -rl '^<<<<<<< \|^>>>>>>> ' docs koordination >/dev/null 2>&1; then echo "Marken übrig"; exit 1; fi
  git push -q origin HEAD:claude/project-thread-cznay1 && { git log --oneline -1; exit 0; }
  sleep 3
done
exit 1
