# WireGuardKit (Kopie)
Quelle: https://github.com/WireGuard/wireguard-apple, Tag 1.0.16-27 (Commit 2fec12a6e1f6e3460b6ee483aa00ad29cddadab1), Lizenz MIT (COPYING).
Nur `Sources/WireGuardKit*` übernommen. Einzige Änderung: Package.swift `swift-tools-version` 5.3 → 5.9, weil das aktuelle Xcode
mit 5.3 `.macOS(.v12)` / `.iOS(.v15)` ablehnt („'v12' is unavailable“, CI-Lauf 49441304359).
Go-Brücke: Apps/Heimtunnel/Tunnel/wg_go_bauen.sh baut Sources/WireGuardKitGo zu libwg-go.a.
Zweite Änderung: Sources/WireGuardKitC/WireGuardKitC.h bindet <sys/types.h> ein (Xcode 26: „declaration of 'u_int32_t' must be imported“, CI-Lauf 49441752805).
