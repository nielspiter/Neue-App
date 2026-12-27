import SwiftUI
import UIKit
import PhotoCore

/// Markenzeichen: ein Motiv, senkrecht in fünf gleich breite Felder geteilt, von falsch nach richtig. Ohne Lücke, mit feinen weißen Linien.
/// Reine Anzeige (Start, Bezahlseite). Zum Auswählen: `StreifenWahl`.
struct FotoStreifen: View {
    let bilder: [UIImage]
    /// Die Trennlinien beginnen erst unter der Uhr.
    var linienAb: CGFloat = 58
    /// Senkrechte Lage des Ausschnitts, 0.5 = Mitte, 1 = unten.
    var ausschnitt: CGFloat = 0.5

    @Environment(\.accessibilityReduceMotion) private var ruhig
    @State private var sichtbar = 0

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height, feld = w / 5
            ZStack(alignment: .topLeading) {
                Farbe.rahmen
                ForEach(0..<min(5, bilder.count), id: \.self) { i in
                    let r = FotoMass.gefuellt(bilder[i].size, in: geo.size)
                    Image(uiImage: bilder[i])
                        .resizable()
                        .frame(width: r.width, height: r.height)
                        .offset(x: r.minX, y: (h - r.height) * ausschnitt)
                        .frame(width: w, height: h, alignment: .topLeading)
                        .mask(alignment: .leading) { Rectangle().frame(width: feld + 0.5).offset(x: CGFloat(i) * feld) }
                        .opacity(i < sichtbar ? 1 : 0)
                }
                StreifenLinien().fill(Color.white).weicherAnfang(ab: linienAb)
            }
            .frame(width: w, height: h, alignment: .topLeading)
            .clipped()
        }
        .task(id: bilder.count) { await einblenden() }
        .accessibilityHidden(true)
    }

    /// Von links nach rechts, je 0,12 Sekunden. Mit „Bewegung reduzieren“ sofort.
    private func einblenden() async {
        guard bilder.count == 5, sichtbar < 5 else { return }
        if ruhig { sichtbar = 5; return }
        for i in 1...5 {
            withAnimation(.easeOut(duration: 0.12)) { sichtbar = i }
            try? await Task.sleep(for: .milliseconds(120))
            if Task.isCancelled { sichtbar = 5; return }
        }
    }
}

/// Ein ganzes Foto als Zähler: Von den fünf Streifen sind die übrigen rechts farbig, die verbrauchten links blass.
/// Der Rahmen hat die Form des Fotos (`ProfileScreen`), darum wird nichts abgeschnitten.
struct WochenStreifen: View {
    let bild: UIImage?
    /// Wie viele Streifen noch frei sind (0 bis 5).
    let offen: Int

    var body: some View {
        GeometryReader { geo in
            let g = geo.size
            ZStack(alignment: .topLeading) {
                Farbe.flaeche
                if let bild {
                    foto(bild, g).opacity(0.22)
                    foto(bild, g).mask(alignment: .trailing) { Rectangle().frame(width: g.width * CGFloat(min(5, max(0, offen))) / 5) }
                }
                StreifenLinien().fill(Farbe.grund)
            }
            .frame(width: g.width, height: g.height, alignment: .topLeading)
            .clipped()
        }
        .accessibilityHidden(true)
    }

    private func foto(_ b: UIImage, _ g: CGSize) -> some View {
        Image(uiImage: b).resizable().frame(width: g.width, height: g.height)
    }
}

/// Während geprüft wird: Das Foto steht schon da und wird Streifen für Streifen hell. Mit „Bewegung reduzieren“ stehen nur die Linien.
struct StreifenLauf: View {
    var linienAb: CGFloat = 58
    @Environment(\.accessibilityReduceMotion) private var ruhig

    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.28)) { zeit in
            let takt = Int(zeit.date.timeIntervalSinceReferenceDate / 0.28) % 6
            HStack(spacing: 0) {
                ForEach(0..<5, id: \.self) { i in
                    Color.black.opacity(ruhig || i < takt ? 0 : 0.45)
                }
            }
            .animation(ruhig ? nil : .easeOut(duration: 0.2), value: takt)
        }
        .overlay { StreifenLinien().fill(Color.white).weicherAnfang(ab: linienAb) }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Vier senkrechte Linien zwischen fünf Feldern.
struct StreifenLinien: Shape {
    func path(in r: CGRect) -> Path {
        Path { p in
            for i in 1...4 { p.addRect(CGRect(x: r.width * CGFloat(i) / 5 - 1, y: 0, width: 2, height: r.height)) }
        }
    }
}

extension View {
    /// Linien auf einem Foto beginnen erst bei `ab` (unter Uhr und Knöpfen) und blenden dort weich ein. 0 = ganz sichtbar.
    func weicherAnfang(ab: CGFloat) -> some View {
        mask {
            VStack(spacing: 0) {
                Color.clear.frame(height: max(0, ab))
                LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom).frame(height: ab > 0 ? 36 : 0)
                Color.black
            }
        }
    }
}

/// Fünf Streifen des geprüften Fotos zum Auswählen. Tipp auf einen Streifen: Das ganze Foto steht in dieser Fassung da;
/// noch ein Tipp zeigt wieder alle fünf. Mit dem Finger darüberziehen wählt ebenfalls.
struct StreifenWahl: View {
    let bilder: [UIImage]
    /// nil = eine eigene Zwischenstufe aus dem Schieber.
    @Binding var gewaehlt: Int?
    /// Die gewählte Fassung füllt das ganze Bild.
    @Binding var gefuellt: Bool
    /// Fassung aus dem Schieber, liegt dann über allem.
    var eigene: UIImage?
    var art: BefundArt
    var vorschlag: Double
    /// Die Trennlinien beginnen erst unter der Uhr.
    var linienAb: CGFloat = 58

    @Environment(\.accessibilityReduceMotion) private var ruhig
    private static let laenger: CGFloat = 14

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .topLeading) {
                if bilder.count == 5 {
                    ForEach(0..<5, id: \.self) { streifen($0, geo.size) }
                    linien(geo.size)
                    if let eigene, gewaehlt == nil { ganzesFoto(eigene, geo.size).zIndex(3) }
                } else {
                    Farbe.flaeche.overlay { ProgressView() }
                }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
            .clipped()
            .contentShape(Rectangle())
            .onTapGesture(coordinateSpace: .local) { tippen($0.x, geo.size.width) }
            .simultaneousGesture(DragGesture(minimumDistance: 14).onChanged { ziehen($0, geo.size.width) })
        }
        .accessibilityElement()
        .accessibilityLabel(T("streifen.name"))
        .accessibilityValue(gewaehlt.map { BefundText.gewaehlt($0, art: art, vorschlag: vorschlag) } ?? T("streifen.eigene"))
        .accessibilityAdjustableAction { richtung in
            waehle((gewaehlt ?? 2) + (richtung == .increment ? 1 : -1))
            setzeGefuellt(true)
        }
    }

    private var ganz: Bool { gefuellt && gewaehlt != nil }

    private func ganzesFoto(_ b: UIImage, _ g: CGSize) -> some View {
        FotoGanz(bild: b, groesse: g)
    }

    private func streifen(_ i: Int, _ g: CGSize) -> some View {
        let feld = g.width / 5, dieser = i == gewaehlt, voll = ganz && dieser
        return ganzesFoto(bilder[i], g)
            .mask(alignment: .topLeading) {
                Rectangle()
                    .frame(width: voll ? g.width : feld + 0.5, height: dieser ? g.height : g.height - Self.laenger)
                    .offset(x: voll ? 0 : CGFloat(i) * feld)
            }
            .zIndex(dieser ? 1 : 0)
    }

    /// Trennlinien und der Balken unter dem gewählten Feld.
    private func linien(_ g: CGSize) -> some View {
        ZStack(alignment: .topLeading) {
            StreifenLinien().fill(Color.white)
                .shadow(color: .black.opacity(0.55), radius: 1) // sonst verschwindet die Linie vor hellem Himmel
                .frame(height: g.height - Self.laenger)
                .weicherAnfang(ab: linienAb)
            if let gewaehlt {
                Rectangle().fill(Farbe.akzent)
                    .frame(width: g.width / 5, height: 6)
                    .offset(x: CGFloat(gewaehlt) * g.width / 5, y: g.height - 6)
            }
        }
        .opacity(ganz ? 0 : 1)
        .allowsHitTesting(false)
        .zIndex(2)
    }

    private func tippen(_ x: CGFloat, _ breite: CGFloat) {
        guard bilder.count == 5 else { return }
        if gefuellt || gewaehlt == nil {
            if gewaehlt == nil { gewaehlt = feld(x, breite) }
            setzeGefuellt(false)
        } else {
            waehle(feld(x, breite))
            setzeGefuellt(true)
        }
    }

    private func ziehen(_ wert: DragGesture.Value, _ breite: CGFloat) {
        // Senkrechtes Wischen gehört dem Rollen der Seite.
        guard bilder.count == 5, abs(wert.translation.width) > abs(wert.translation.height) else { return }
        setzeGefuellt(false)
        waehle(feld(wert.location.x, breite))
    }

    private func feld(_ x: CGFloat, _ breite: CGFloat) -> Int { min(4, max(0, Int(x / max(1, breite / 5)))) }

    private func waehle(_ i: Int) {
        let neu = min(4, max(0, i))
        guard neu != gewaehlt, bilder.count == 5 else { return }
        Haptics.tick()
        gewaehlt = neu
    }

    private func setzeGefuellt(_ wert: Bool) {
        guard gefuellt != wert else { return }
        withAnimation(ruhig ? nil : .easeOut(duration: 0.35)) { gefuellt = wert }
    }
}

/// Unter den Streifen: Original, Vorschlag und dazwischen Wörter („etwas heller“). Zahlen stehen erst beim Schieber, nur Winkel bleiben Zahlen.
struct StreifenWorte: View {
    let gewaehlt: Int?
    let art: BefundArt
    let vorschlag: Double

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(0..<5, id: \.self) { i in
                VStack(spacing: 0) {
                    if art == .horizont {
                        // Von Hand gedreht steht unter dem Winkel die Richtung.
                        ForEach(Array(zeilen(i).enumerated()), id: \.offset) { nr, zeile in
                            Text(zeile).schrift(nr == 0 ? (i == gewaehlt ? .nebenStark : .neben) : (i == gewaehlt ? .feinStark : .fein))
                        }
                        if i == 2 && vorschlag != 0 { Text(T("streifen.mitte")).schrift(i == gewaehlt ? .feinStark : .fein) }
                    } else {
                        // Zwei Zeilen, getrennt am letzten Leerzeichen: So bricht kein Wort mittendrin.
                        ForEach(Array(zeilen(i).enumerated()), id: \.offset) { _, zeile in
                            Text(zeile).schrift(i == gewaehlt ? .feinStark : .fein)
                        }
                    }
                }
                .foregroundStyle(i == gewaehlt ? Farbe.akzent : Farbe.leise)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .padding(.horizontal, 2)
                .frame(maxWidth: .infinity)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxLarge) // fünf Wörter nebeneinander, sonst werden sie unlesbar gequetscht
        .accessibilityHidden(true)
    }

    private func zeilen(_ i: Int) -> [String] {
        let text = BefundText.streifen(i, art: art, vorschlag: vorschlag)
        // Beim Winkel steht die Zahl oben, darunter die Richtung („2,0°“, „links“).
        guard let luecke = art == .horizont ? text.firstIndex(of: " ") : text.lastIndex(of: " ") else { return [text] }
        return [String(text[..<luecke]), String(text[text.index(after: luecke)...])]
    }
}
