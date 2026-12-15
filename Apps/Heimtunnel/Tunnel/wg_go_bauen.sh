#!/bin/sh
# Baut libwg-go.a (wireguard-go als C-Archiv) für WireGuardKit. Wird vom Ziel „WireGuardGoBridge“ (External Build, project.yml)
# vor der Erweiterung aufgerufen; Xcode übergibt PLATFORM_NAME, ARCHS, SDKROOT, CONFIGURATION_BUILD_DIR usw.
# Anpassungen gegenüber dem Makefile von WireGuardKit: Simulator (GOOS ios), Go-Suche auf dem CI-Mac,
# Laufzeit-Patch (Zeit im Ruhezustand) darf bei neuerem Go scheitern – dann nur Warnung.
set -e
AKTION="${1:-build}"
[ -z "$AKTION" ] && AKTION=build
WG="${SRCROOT:-$(cd "$(dirname "$0")/.." && pwd)}/Vendor/WireGuardKit/Sources/WireGuardKitGo"
if [ ! -d "$WG" ]; then
  echo "error: WireGuardKit-Quellen nicht gefunden: $WG" >&2
  exit 1
fi
export PATH="$PATH:/opt/homebrew/bin:/usr/local/bin:/usr/local/go/bin:$HOME/go/bin"
for d in /Users/runner/hostedtoolcache/go/*/*/bin; do [ -x "$d/go" ] && export PATH="$PATH:$d"; done
if ! command -v go >/dev/null 2>&1; then
  echo "warning: Go fehlt – installiere über Homebrew"
  brew install go >/dev/null
fi
echo "Go: $(go version)"
if [ "$AKTION" = "clean" ]; then
  make -C "$WG" clean
  exit 0
fi
# Nur die gerade gebaute Architektur (Simulator-Läufe), sonst alle aus ARCHS.
if [ "$ONLY_ACTIVE_ARCH" = "YES" ] && [ -n "$NATIVE_ARCH_ACTUAL" ] && [ "$PLATFORM_NAME" = "iphonesimulator" ]; then
  export ARCHS="$NATIVE_ARCH_ACTUAL"
fi
BUILDDIR="${CONFIGURATION_TEMP_DIR:-$WG/.tmp}/wireguard-go-bridge"
GR="$BUILDDIR/goroot"
if [ ! -f "$GR/.prepared" ]; then
  mkdir -p "$GR"
  rsync -a --delete --exclude=pkg/obj/go-build "$(go env GOROOT)/" "$GR/"
  if ! cat "$WG"/goruntime-*.diff | patch -p1 -f -N -r- -d "$GR"; then
    echo "warning: Go-Laufzeit-Patch nicht anwendbar (neueres Go) – Tunnel läuft, Zeitgeber zählen den Ruhezustand nicht mit."
  fi
  touch "$GR/.prepared"
fi
make -C "$WG" build GOOS_iphonesimulator=ios BUILDDIR="$BUILDDIR"
