#!/bin/bash
# Zeigt je offenem PR: Basis, Titel, Mac-Bau (App bauen …) getrennt, Doku-only-Kennzeichen
for n in $(gh api "repos/nielspiter/Neue-App/pulls?state=open&per_page=100" --jq '.[]|select(.number>7)|.number'); do
  sha=$(gh api repos/nielspiter/Neue-App/pulls/$n --jq .head.sha)
  bau=$(gh api "repos/nielspiter/Neue-App/commits/$sha/check-runs?per_page=100" --jq '[.check_runs[]|select(.name|startswith("App bauen"))|"\(.conclusion // .status)"]|unique|join(",")')
  swift=$(gh api "repos/nielspiter/Neue-App/pulls/$n/files?per_page=100" --jq '[.[]|select(.filename|test("\\.(swift|yml|plist|txt)$"))]|length')
  echo "PR $n $(gh api repos/nielspiter/Neue-App/pulls/$n --jq '.base.ref[15:]+" "+.title|.[0:55]') | Bau: ${bau:-KEINER} | Code-Dateien: $swift"
done
