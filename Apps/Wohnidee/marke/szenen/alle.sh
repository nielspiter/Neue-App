#!/bin/bash
# Alle Bilder neu rechnen (etwa 45 Minuten auf 4 Kernen): bash alle.sh <Arbeitsordner>
# Braucht Python 3.11 mit bpy, numpy und pillow; anderer Pfad über PYTHON=...
set -e
Z=$(realpath -m "${1:?Arbeitsordner fehlt}"); cd "$(dirname "$0")"; P=${PYTHON:-python3}; mkdir -p "$Z/roh" "$Z/fertig"
for n in vorher zwischenstand nachher bett; do $P szenen.py $n "$Z/roh/$n.png" 1400 90; done
for n in scandinavian japandi industrial country modern boho midcentury minimal classic mediterranean artdeco natural coastal cozy colorful loft; do $P szenen.py $n "$Z/roh/$n.png" 900 60; done
$P post.py "$Z/roh" "$Z/fertig"
echo fertig
