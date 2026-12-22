import SwiftUI
import PhotoCore

/// Markenzeichen „lebender Probestreifen“: ein Foto, senkrecht in fünf Stufen geteilt. Mit dem Finger darüberziehen
/// wählt die Stufe (rastet spürbar ein), beim Loslassen füllt sie das ganze Bild. Derselbe Baustein auf Start und beim Bearbeiten.
struct LebenderStreifen: View {
    @Environment(\.accessibilityReduceMotion) private var ruhig
    let bilder: [UIImage]
    @Binding var gewaehlt: Int
    /// Die gewählte Stufe füllt das ganze Bild.
    @Binding var gefuellt: Bool
    var hoehe: CGFloat = 300

    private static let abstand: CGFloat = 2

    var body: some View {
        VStack(spacing: 8) {
            GeometryReader { geo in flaeche(geo.size) }
                .frame(height: hoehe)
                .accessibilityElement()
                .accessibilityLabel(T("streifen.name"))
                .accessibilityValue(T("streifen.stufe", BefundText.streifen(gewaehlt)))
                .accessibilityAdjustableAction { richtung in
                    waehle(gewaehlt + (richtung == .increment ? 1 : -1))
                }
            StufenWerte(gewaehlt: gewaehlt) { waehle($0) }
        }
    }

    private func flaeche(_ groesse: CGSize) -> some View {
        let w = groesse.width, h = groesse.height
        let feld = max(1, (w - 4 * Self.abstand) / 5)
        return ZStack(alignment: .topLeading) {
            if bilder.count < 5 {
                RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Farbe.flaeche)
                    .overlay { ProgressView() }
            } else {
                ForEach(0..<5, id: \.self) { i in
                    let ganz = gefuellt && i == gewaehlt
                    Image(uiImage: bilder[i])
                        .resizable()
                        .scaledToFill()
                        .frame(width: w, height: h)
                        .clipped()
                        .mask(alignment: .topLeading) {
                            RoundedRectangle(cornerRadius: ganz ? 20 : 6, style: .continuous)
                                .frame(width: ganz ? w : feld, height: h)
                                .offset(x: ganz ? 0 : CGFloat(i) * (feld + Self.abstand))
                        }
                        .zIndex(i == gewaehlt ? 1 : 0)
                }
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .strokeBorder(Farbe.cyan, lineWidth: 2)
                    .frame(width: feld, height: h)
                    .offset(x: CGFloat(gewaehlt) * (feld + Self.abstand))
                    .opacity(gefuellt ? 0 : 1)
                    .zIndex(2)
            }
        }
        .frame(width: w, height: h, alignment: .topLeading)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { wert in
                    guard bilder.count == 5 else { return }
                    setzeGefuellt(false)
                    let i = min(4, max(0, Int(wert.location.x / max(1, w / 5))))
                    if i != gewaehlt {
                        gewaehlt = i
                        Haptics.tick()
                    }
                }
                .onEnded { _ in if bilder.count == 5 { setzeGefuellt(true) } }
        )
    }

    private func waehle(_ i: Int) {
        let neu = min(4, max(0, i))
        if neu != gewaehlt { Haptics.tick() }
        gewaehlt = neu
        setzeGefuellt(true)
    }

    private func setzeGefuellt(_ wert: Bool) {
        guard gefuellt != wert else { return }
        withAnimation(ruhig ? nil : .easeOut(duration: 0.35)) { gefuellt = wert }
    }
}

/// Die fünf Werte unter einem Streifen. Kein Text liegt auf dem Foto.
struct StufenWerte: View {
    let gewaehlt: Int
    var mitte = T("streifen.mitte")
    let aktion: (Int) -> Void

    var body: some View {
        HStack(spacing: 2) {
            ForEach(0..<5, id: \.self) { i in
                Button { aktion(i) } label: {
                    Text(BefundText.streifen(i, mitte: mitte))
                        .font(.system(.footnote, design: .rounded, weight: i == gewaehlt ? .semibold : .regular))
                        .foregroundStyle(i == gewaehlt ? Farbe.cyan : Farbe.leise)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility1) // fünf Werte nebeneinander, sonst bricht das Wort ab
                        .frame(maxWidth: .infinity, minHeight: 28)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("streifen.stufe", BefundText.streifen(i, mitte: mitte)))
                .accessibilityAddTraits(i == gewaehlt ? .isSelected : [])
            }
        }
    }
}

/// Fünf kleine Belichtungsstufen in eigener Reihe unter dem Foto; ein Tipp auf ein Feld öffnet den großen Streifen mit dieser Stufe.
struct StreifenReihe: View {
    let bilder: [UIImage]
    let gewaehlt: Int
    let mitte: String
    let aktion: (Int) -> Void

    var body: some View {
        VStack(spacing: 2) {
            HStack(spacing: 2) {
                ForEach(0..<5, id: \.self) { i in
                    Button { aktion(i) } label: {
                        Farbe.flaeche
                            .frame(maxWidth: .infinity, minHeight: 56, maxHeight: 56)
                            .overlay {
                                if i < bilder.count { Image(uiImage: bilder[i]).resizable().scaledToFill() }
                            }
                            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                            .overlay {
                                RoundedRectangle(cornerRadius: 6, style: .continuous)
                                    .strokeBorder(i == gewaehlt ? Farbe.cyan : .clear, lineWidth: 2)
                            }
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityHidden(true)
                }
            }
            StufenWerte(gewaehlt: gewaehlt, mitte: mitte, aktion: aktion)
        }
    }
}
