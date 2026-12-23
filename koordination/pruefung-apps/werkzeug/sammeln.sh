#!/bin/bash
# sammeln.sh <App> <Ausgabeordner> <seit, ISO>: je Bild die Fassung aus dem JÜNGSTEN Foto-Commit seit <seit> (nie aus dem Baum: Merges holen alte Bilder zurück)
a=$1; o=$2/$a; b=claude/pruef-${4:-${a,,}}; cd "$(git rev-parse --show-toplevel)"
git fetch -q origin $b; mkdir -p $o; rm -f $o/*
for c in $(git log --reverse --since="$3" --format=%h --grep='^Bildschirmfotos aktualisiert' FETCH_HEAD); do
 for f in $(git diff --name-only --diff-filter=AM $c^1 $c -- docs/screenshots | grep "/$a-.*jpg"); do git show $c:$f > $o/$(basename $f); done; echo "$c $(git log -1 --format=%ci $c)"; done
echo "$a $(ls $o | wc -l)"; find $o -type f -size -14k
