import SwiftUI

/// Korrektur mit Probestreifen (Platz 1): fünf senkrechte Streifen desselben Fotos in fünf Stufen nebeneinander,
/// darunter fünf gleiche Motivausschnitte zum Vergleichen.
/// Antippen wählt die Stufe; Feinregler nur auf Wunsch.
struct ProbestreifenView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var pruefung: Pruefung
    let art: BefundArt
    @State private var stufen: [Korrektur] = []
    @State private var bilder: [UIImage] = []
    /// Fünf gleiche Motivausschnitte (Gesicht bzw. Bildmitte) in den fünf Stufen – damit die Stufen wirklich vergleichbar sind (Claude + Astra, Runde 1).
    @State private var proben: [UIImage] = []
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

            probenReihe
                .padding(.horizontal, 18)
                .padding(.top, 10)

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
        .frame(maxHeight: 380)
    }

    private var probenReihe: some View {
        HStack(spacing: 6) {
            ForEach(0..<proben.count, id: \.self) { i in
                Button { gewaehlt = i } label: {
                    VStack(spacing: 4) {
                        // Fester Rahmen, Bild darin: sonst gibt scaledToFill seine volle Breite an die Zeile weiter
                        // und schiebt das ganze Blatt über den Bildschirmrand (Bildschirmfoto 18.12.).
                        Color.clear
                            .frame(maxWidth: .infinity, minHeight: 60, maxHeight: 60)
                            .overlay {
                                Image(uiImage: proben[i])
                                    .resizable()
                                    .scaledToFill()
                            }
                            .clipped()
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .stroke(i == gewaehlt ? Farbe.cyan : Farbe.linie, lineWidth: i == gewaehlt ? 2.5 : 1))
                        Text(BefundText.streifen[i])
                            .font(.system(.footnote, design: .rounded))
                            .foregroundStyle(i == gewaehlt ? Farbe.tinte : Farbe.leise)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityHidden(true)
            }
        }
    }

    /// Ausschnitt um das Gesicht (bei Licht-Befunden) oder die Bildmitte.
    private func ausschnitt(_ bild: UIImage) -> UIImage {
        guard let cg = bild.cgImage else { return bild }
        let w = CGFloat(cg.width), h = CGFloat(cg.height)
        var rahmen = CGRect(x: w * 0.3, y: h * 0.3, width: w * 0.4, height: h * 0.4)
        if art != .horizont, let g = pruefung.messung?.gesichtRahmen, g.width > 0 {
            // Vision misst von unten links, das Bild beginnt oben links.
            rahmen = CGRect(x: g.minX * w, y: (1 - g.maxY) * h, width: g.width * w, height: g.height * h)
                .insetBy(dx: -g.width * w * 0.6, dy: -g.height * h * 0.6)
        }
        rahmen = rahmen.intersection(CGRect(x: 0, y: 0, width: w, height: h)).integral
        guard !rahmen.isEmpty, let teil = cg.cropping(to: rahmen) else { return bild }
        return UIImage(cgImage: teil)
    }

    /// Fünf Stufen um den Vorschlag (oder um den Feinregler-Wert) berechnen.
    private func berechnen(mitte: Double = 0) {
        guard let vorschau = pruefung.vorschau else { return }
        var basis = pruefung.korrektur
        // Farbstich wird nicht vorab gerichtet: die Mitte des Streifens ist trotzdem der Vorschlag.
        if art.istFarbe && basis.waerme == 0 {
            basis.waerme = Korrektur.vorschlag(fuer: pruefung.befunde).waerme
        }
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
        proben = bilder.map(ausschnitt)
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
