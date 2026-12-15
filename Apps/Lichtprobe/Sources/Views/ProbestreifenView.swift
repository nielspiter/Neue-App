import SwiftUI

/// Korrektur mit Probestreifen (Platz 1): fünf senkrechte Streifen desselben Fotos in fünf Stufen nebeneinander.
/// Antippen wählt die Stufe; Feinregler nur auf Wunsch.
struct ProbestreifenView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var pruefung: Pruefung
    let art: BefundArt
    @State private var stufen: [Korrektur] = []
    @State private var bilder: [UIImage] = []
    @State private var gewaehlt = 2
    @State private var fein = false
    @State private var feinWert = 0.0

    private var nummer: Int { (pruefung.befunde.firstIndex(where: { $0.art == art }) ?? 0) + 1 }
    private var naechste: BefundArt? {
        let rest = pruefung.befunde.filter(\.reparierbar).map(\.art)
        guard let i = rest.firstIndex(of: art), i + 1 < rest.count else { return nil }
        return rest[i + 1]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(T("streifen.kopf", nummer, T("streifen.art.\(art.rawValue)"))).etikett()
                Spacer()
                Button(T("streifen.fertig")) { dismiss() }
                    .font(Schrift.etikett)
                    .foregroundStyle(Farbe.cyan)
                    .frame(minHeight: 44)
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)

            streifen
                .padding(.top, 8)

            VStack(alignment: .leading, spacing: 8) {
                Text(T("streifen.wahl", BefundText.streifen[gewaehlt]))
                    .font(Schrift.kopf)
                    .foregroundStyle(Farbe.tinte)
                Text(T("streifen.erklaerung.\(art.rawValue)"))
                    .font(Schrift.klein)
                    .foregroundStyle(Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
                Button {
                    fein.toggle()
                } label: {
                    Text(T("streifen.feinregler")).etikett(Farbe.leise).frame(minHeight: 44)
                }
                if fein {
                    Slider(value: $feinWert, in: -1...1, step: 0.1)
                        .tint(Farbe.cyan)
                        .accessibilityLabel(T("streifen.feinregler"))
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 14)

            Spacer(minLength: 12)

            HauptKnopf(titel: naechste == nil ? T("streifen.uebernehmen") : T("streifen.weiter", nummer + 1)) { uebernehmen() }
                .padding(.horizontal, 18)
                .padding(.bottom, 12)
        }
        .laborGrund()
        .task { berechnen() }
        .onChange(of: feinWert) { _, _ in if fein { berechnen(mitte: feinWert) } }
    }

    private var streifen: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height, breite = w / 5
            ZStack(alignment: .topLeading) {
                ForEach(0..<bilder.count, id: \.self) { i in
                    Image(uiImage: bilder[i])
                        .resizable()
                        .scaledToFill()
                        .frame(width: w, height: h)
                        .clipped()
                        .mask(alignment: .topLeading) {
                            Rectangle().frame(width: breite, height: h).offset(x: CGFloat(i) * breite)
                        }
                }
                HStack(spacing: 0) {
                    ForEach(0..<5, id: \.self) { i in
                        Button { gewaehlt = i } label: {
                            ZStack(alignment: .bottomLeading) {
                                Color.clear
                                Text(BefundText.streifen[i])
                                    .font(.system(.subheadline, design: .rounded, weight: .medium))
                                    .padding(.horizontal, 7).padding(.vertical, 3)
                                    .background(Color.black.opacity(0.62), in: Capsule())
                                    .foregroundStyle(.white)
                                    .padding(6)
                            }
                            .contentShape(Rectangle())
                            .overlay(Rectangle().stroke(i == gewaehlt ? Farbe.cyan : .clear, lineWidth: 3).padding(1.5))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(T("streifen.stufe", BefundText.streifen[i]))
                        .accessibilityAddTraits(i == gewaehlt ? .isSelected : [])
                    }
                }
            }
        }
        .frame(maxHeight: 440)
    }

    /// Fünf Stufen um den Vorschlag (oder um den Feinregler-Wert) berechnen.
    private func berechnen(mitte: Double = 0) {
        guard let vorschau = pruefung.vorschau else { return }
        var basis = pruefung.korrektur
        if mitte != 0 {
            switch art {
            case .horizont: basis.drehungGrad += mitte
            case .dunkel, .hell: basis.belichtung += mitte
            case .gesichtImSchatten: basis.schatten = min(1, max(0, basis.schatten + mitte / 4))
            case .zuBlau, .zuWarm: basis.waerme += mitte * 400
            case .unscharf: break
            }
        }
        stufen = Korrektur.probestreifen(basis, art: art)
        let klein = Bildwerk.verkleinert(vorschau, kante: 900)
        bilder = stufen.compactMap { Bildwerk.ui(Bildwerk.labor.anwenden($0, auf: klein)) }
    }

    private func uebernehmen() {
        if gewaehlt < stufen.count { pruefung.korrektur = stufen[gewaehlt] }
        // Nächster Punkt oder „fertig“: Die Startseite öffnet den nächsten Streifen bzw. richtet das Foto.
        let ziel = naechste?.rawValue ?? "fertig"
        dismiss()
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 450_000_000)
            NotificationCenter.default.post(name: .naechsterPunkt, object: ziel)
        }
    }
}

extension Notification.Name {
    static let naechsterPunkt = Notification.Name("lichtprobe.naechsterPunkt")
}
