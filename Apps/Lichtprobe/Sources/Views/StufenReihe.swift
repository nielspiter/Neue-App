import SwiftUI
import UIKit
import PhotoCore

/// Direkt unter dem Befund, wenn es nur eine Sache gibt: fünf Fassungen zum Antippen, vom Original bis zum Doppelten des Vorschlags.
/// Beim Licht fünf Streifen desselben Ausschnitts, beim Horizont eine Winkelskala. Das große Foto zeigt sofort die gewählte Fassung.
struct StufenReihe: View {
    let art: BefundArt
    let vorschlag: Double
    /// Fünf Fassungen des Fotos; leer, solange gerechnet wird.
    let bilder: [UIImage]
    /// Gesicht (0…1, Ursprung unten links): Der Ausschnitt der Streifen liegt dort.
    var gesicht: CGRect?
    @Binding var gewaehlt: Int

    var body: some View {
        VStack(spacing: 6) {
            GeometryReader { geo in
                Group {
                    if art == .horizont { WinkelSkala(gewaehlt: gewaehlt) } else { streifen(geo.size) }
                }
                .frame(width: geo.size.width, height: geo.size.height)
                .contentShape(Rectangle())
                .onTapGesture(coordinateSpace: .local) { waehle(Self.feld($0.x, geo.size.width)) }
                .simultaneousGesture(DragGesture(minimumDistance: 10).onChanged { wert in
                    // Senkrechtes Wischen gehört dem Rollen der Seite.
                    guard abs(wert.translation.width) > abs(wert.translation.height) else { return }
                    waehle(Self.feld(wert.location.x, geo.size.width))
                })
            }
            .frame(height: art == .horizont ? 48 : 84)
            StreifenWorte(gewaehlt: gewaehlt, art: art, vorschlag: vorschlag)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("streifen.name"))
        .accessibilityValue(BefundText.gewaehlt(gewaehlt, art: art, vorschlag: vorschlag))
        .accessibilityAdjustableAction { waehle(gewaehlt + ($0 == .increment ? 1 : -1)) }
    }

    /// Welches der fünf Felder an dieser Stelle liegt.
    nonisolated static func feld(_ x: CGFloat, _ breite: CGFloat) -> Int { min(4, max(0, Int(x / max(1, breite / 5)))) }

    private func waehle(_ i: Int) {
        let neu = min(4, max(0, i))
        guard neu != gewaehlt, bilder.count == 5 else { return }
        Haptics.tick()
        gewaehlt = neu
    }

    // MARK: Streifen

    private func streifen(_ g: CGSize) -> some View {
        let feld = g.width / 5
        return ZStack(alignment: .topLeading) {
            Farbe.flaeche
            ForEach(Array(bilder.enumerated()), id: \.offset) { i, bild in
                let r = Self.ausschnitt(bild.size, gesicht: gesicht, feld: CGSize(width: feld, height: g.height))
                Image(uiImage: bild).resizable()
                    .frame(width: r.width, height: r.height)
                    .offset(x: r.minX, y: r.minY)
                    .frame(width: feld, height: g.height, alignment: .topLeading)
                    .clipped()
                    .offset(x: CGFloat(i) * feld)
            }
            StreifenLinien().fill(Farbe.grund)
            Rectangle().fill(Farbe.akzent)
                .frame(width: feld, height: 6)
                .offset(x: CGFloat(gewaehlt) * feld, y: g.height - 6)
        }
        .frame(width: g.width, height: g.height, alignment: .topLeading)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    /// Wo das ganze Foto liegt, damit ein Feld gefüllt ist und das Gesicht (sonst die Bildmitte) darin steht.
    nonisolated static func ausschnitt(_ bild: CGSize, gesicht: CGRect?, feld: CGSize) -> CGRect {
        guard bild.width > 0, bild.height > 0 else { return CGRect(origin: .zero, size: feld) }
        var s = max(feld.width / bild.width, feld.height / bild.height)
        var mitte = CGPoint(x: 0.5, y: 0.5)
        if let gesicht, gesicht.height > 0 {
            // Das Gesicht füllt gut die halbe Höhe des Felds.
            s = max(s, feld.height * 0.6 / (gesicht.height * bild.height))
            mitte = CGPoint(x: gesicht.midX, y: 1 - gesicht.midY)
        }
        let w = bild.width * s, h = bild.height * s
        return CGRect(x: min(0, max(feld.width - w, feld.width / 2 - mitte.x * w)),
                      y: min(0, max(feld.height - h, feld.height / 2 - mitte.y * h)), width: w, height: h)
    }
}

/// Winkelskala: feine Teilung, fünf lange Striche für die fünf Fassungen, ein Zeiger auf der gewählten.
struct WinkelSkala: View {
    let gewaehlt: Int
    @Environment(\.accessibilityReduceMotion) private var ruhig

    var body: some View {
        GeometryReader { geo in
            let feld = geo.size.width / 5, h = geo.size.height
            ZStack(alignment: .topLeading) {
                // Je Feld zehn Teile; der lange Strich steht über der Zahl darunter.
                ForEach(0..<41, id: \.self) { i in
                    let lang = i % 10 == 0
                    Capsule()
                        .fill(lang ? Farbe.tinte : Farbe.leise.opacity(0.5))
                        .frame(width: lang ? 2 : 1, height: lang ? 22 : 12)
                        .offset(x: feld / 2 + CGFloat(i) * feld / 10 - (lang ? 1 : 0.5), y: h - (lang ? 26 : 16))
                }
                Capsule()
                    .fill(Farbe.akzent)
                    .frame(width: 4, height: h - 4)
                    .offset(x: feld * (CGFloat(gewaehlt) + 0.5) - 2)
                    .animation(ruhig ? nil : .easeOut(duration: 0.2), value: gewaehlt)
            }
        }
        .allowsHitTesting(false)
    }
}
