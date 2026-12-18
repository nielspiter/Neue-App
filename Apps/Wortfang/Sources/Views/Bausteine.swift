import SwiftUI
import PhotoCore

/// Merktreppe: fünf nach rechts ansteigende Stufen (1 – 3 – 7 – 14 – 30 Tage), auf jeder eine Kapsel mit der Wortzahl.
/// Zahlen als zart getönte Kapseln, die oberste Stufe (sitzt) in Mohnrot. Ersetzt Ring und Balken.
struct MerktreppeBild: View {
    let stufen: [Int]
    let faellig: Int
    @ScaledMetric(relativeTo: .body) private var stufenHoehe: CGFloat = 19
    @ScaledMetric(relativeTo: .body) private var grundHoehe: CGFloat = 66

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .bottom, spacing: 6) {
                ForEach(Array(stufen.enumerated()), id: \.offset) { index, zahl in
                    stufe(index: index, zahl: zahl)
                }
            }
            HStack {
                Text(T("stair.due", faellig))
                Spacer(minLength: 8)
                Text(T("stair.top"))
            }
            .schrift(.notiz)
            .foregroundStyle(Stil.leise)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(a11y)
    }

    private func stufe(index: Int, zahl: Int) -> some View {
        VStack(spacing: 4) {
            // Zahl als Kapsel: oberste Stufe (sitzt) in Mohnrot, die anderen zart getönt – Rot heißt hier nie „falsch“.
            Text("\(zahl)")
                .schrift(.bandZahl)
                .monospacedDigit()
                .foregroundStyle(index == 4 ? Stil.aufAkzent : Stil.tinte)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(maxWidth: .infinity, minHeight: 32)
                .background(Capsule(style: .continuous).fill(index == 4 ? Stil.akzent : Stil.hauch))
                .padding(.horizontal, 4)
            Text(T("stair.step", index + 1))
                .schrift(.notizStark)
                .foregroundStyle(Stil.leise)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(index == 0 ? T("stair.tomorrow") : T("stair.days", Merktreppe.tage(stufe: index)))
                .schrift(.notizStark)
                .foregroundStyle(Stil.leise)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        // Ohne Spacer und mit fester Höhe je Stufe: sonst zieht die Zeile alle Stufen auf die Höhe der höchsten
        // (Bildschirmfotos 18.12.: fünf gleich hohe Kästen statt einer Treppe).
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, minHeight: grundHoehe + stufenHoehe * CGFloat(index), alignment: .top)
        .padding(.top, 6)
        .background(RoundedRectangle(cornerRadius: Stil.radiusKlein, style: .continuous).fill(Stil.karte))
        .overlay(RoundedRectangle(cornerRadius: Stil.radiusKlein, style: .continuous).stroke(Stil.linie, lineWidth: Stil.strich))
    }

    private var a11y: String {
        let teile = stufen.enumerated().map { index, zahl in
            T("stair.a11y.step", index + 1, zahl, Merktreppe.tage(stufe: index))
        }
        return ([T("stair.title")] + teile).joined(separator: ", ")
    }
}

/// Serie als sieben Kästchen der Woche (Montag bis Sonntag): geübt schwarz, freier Tag rot, heute blau.
struct WochenKaestchen: View {
    let woche: [TagStatus]
    var gross = true

    private var kuerzel: [String] {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = AppSprache.locale
        let namen = calendar.shortStandaloneWeekdaySymbols
        // Montag zuerst (Serie nach Kalenderwoche).
        return Array(namen[1...]) + [namen[0]]
    }

    var body: some View {
        HStack(spacing: gross ? 8 : 3) {
            ForEach(Array(woche.enumerated()), id: \.offset) { index, status in
                if gross {
                    VStack(spacing: 2) {
                        Text(index < kuerzel.count ? kuerzel[index] : "")
                            .schrift(.etikett)
                        Text(unterzeile(status))
                            .schrift(.notizStark)
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                    }
                    .foregroundStyle(schriftFarbe(status))
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .background(RoundedRectangle(cornerRadius: Stil.radiusKlein, style: .continuous).fill(flaeche(status)))
                    .overlay(RoundedRectangle(cornerRadius: Stil.radiusKlein, style: .continuous).stroke(Stil.linie, lineWidth: Stil.strich))
                } else {
                    Capsule(style: .continuous)
                        .fill(flaeche(status))
                        .frame(width: 9, height: 18)
                        .overlay(RoundedRectangle(cornerRadius: Stil.radiusKlein, style: .continuous).stroke(Stil.linie, lineWidth: Stil.strich))
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(a11y)
    }

    private func flaeche(_ status: TagStatus) -> Color {
        switch status {
        case .geuebt: return Stil.tinte
        case .frei: return Stil.rot
        case .heute: return gross ? Stil.akzent : Color.clear
        case .offen, .kommt: return Color.clear
        }
    }

    private func schriftFarbe(_ status: TagStatus) -> Color {
        switch status {
        case .geuebt: return Stil.papier
        case .frei, .heute: return Stil.aufAkzent
        case .offen, .kommt: return Stil.leise
        }
    }

    private func unterzeile(_ status: TagStatus) -> String {
        switch status {
        case .geuebt: return "✓"
        case .frei: return T("week.free")
        case .heute: return T("week.today")
        case .offen: return "–"
        case .kommt: return " "
        }
    }

    private var a11y: String {
        woche.enumerated().map { index, status in
            let tag = index < kuerzel.count ? kuerzel[index] : ""
            switch status {
            case .geuebt: return tag + " " + T("week.a11y.done")
            case .frei: return tag + " " + T("week.free")
            case .heute: return tag + " " + T("week.today")
            case .offen: return tag + " " + T("week.a11y.missed")
            case .kommt: return tag
            }
        }.joined(separator: ", ")
    }
}

/// Foto einer Szene (oder Platzhalter ohne Foto) mit Wort-Etiketten an den Dingen.
/// `nummern`: statt Wörtern nummerierte Marken (Ergebnis nach dem Foto).
struct SzenenFoto: View {
    let bild: UIImage?
    let woerter: [(text: String, lage: CGPoint?)]
    var nummern = false
    var hoehe: CGFloat = 104
    /// Ganz zeigen (Ergebnis) statt füllend beschnitten (Vorschau).
    var ganz = false
    var hervorgehoben: Int?

    /// Ersatz-Lagen, wenn die KI keine geliefert hat (Startpaket, ältere Fotos).
    private static let ersatz: [CGPoint] = [
        CGPoint(x: 0.28, y: 0.3), CGPoint(x: 0.6, y: 0.62), CGPoint(x: 0.72, y: 0.25),
        CGPoint(x: 0.25, y: 0.75), CGPoint(x: 0.5, y: 0.45), CGPoint(x: 0.8, y: 0.8)
    ]

    var body: some View {
        Group {
            if let bild {
                if ganz {
                    // Marken auf das Bild selbst legen, nicht auf den breiteren Rahmen: sonst stehen sie neben den Dingen
                    // (Bildschirmfotos 18.12.: Hochformat-Foto in breitem Feld, Marke 5 links außerhalb des Bildes).
                    Image(uiImage: bild)
                        .resizable()
                        .scaledToFit()
                        .overlay { marken }
                        .frame(maxWidth: .infinity, maxHeight: hoehe)
                } else {
                    Color.clear
                        .frame(maxWidth: .infinity)
                        .frame(height: hoehe)
                        .background {
                            Image(uiImage: bild).resizable().scaledToFill()
                        }
                        .clipped()
                        .overlay { marken(fuellend: bild.size) }
                }
            } else {
                Stil.fotoGrund
                    .frame(maxWidth: .infinity)
                    .frame(height: hoehe)
                    .overlay { marken }
            }
        }
        .clipped()
    }

    private var marken: some View { marken(fuellend: nil) }

    /// `fuellend`: Größe des Bildes, das den Rahmen füllend beschnitten zeigt; die Lage wird dann auf den sichtbaren Ausschnitt umgerechnet.
    private func marken(fuellend bildGroesse: CGSize?) -> some View {
        GeometryReader { geo in
            ForEach(Array(woerter.prefix(nummern ? 12 : 3).enumerated()), id: \.offset) { index, wort in
                let lage = wort.lage ?? Self.ersatz[index % Self.ersatz.count]
                let punkt = Self.punkt(lage, rahmen: geo.size, bild: bildGroesse)
                marke(index: index, text: wort.text)
                    .fixedSize()
                    .position(x: min(max(punkt.x, 24), max(geo.size.width - 24, 24)),
                              y: min(max(punkt.y, 14), max(geo.size.height - 14, 14)))
            }
        }
        .accessibilityHidden(true)
    }

    /// Lage (0…1 im Foto) → Punkt im Rahmen. Ohne Bildgröße deckt das Bild den Rahmen genau ab.
    static func punkt(_ lage: CGPoint, rahmen: CGSize, bild: CGSize?) -> CGPoint {
        guard let bild, bild.width > 0, bild.height > 0 else {
            return CGPoint(x: rahmen.width * lage.x, y: rahmen.height * lage.y)
        }
        let massstab = max(rahmen.width / bild.width, rahmen.height / bild.height)
        let breite = bild.width * massstab, hoehe = bild.height * massstab
        return CGPoint(x: (rahmen.width - breite) / 2 + lage.x * breite, y: (rahmen.height - hoehe) / 2 + lage.y * hoehe)
    }

    @ViewBuilder
    private func marke(index: Int, text: String) -> some View {
        if nummern {
            Text("\(index + 1)")
                .schrift(.textStark)
                .foregroundStyle(Stil.aufAkzent)
                .frame(minWidth: 26, minHeight: 26)
                .background(RoundedRectangle(cornerRadius: Stil.radiusKlein, style: .continuous).fill(hervorgehoben == index ? Stil.rot : Stil.akzent))
                .overlay(RoundedRectangle(cornerRadius: Stil.radiusKlein, style: .continuous).stroke(Stil.linie, lineWidth: Stil.strich))
        } else {
            PraegeBand(text: text)
        }
    }
}

/// Markierung des geübten Dings im eigenen Foto (Tagesrunde): rotes Quadrat an der Stelle.
struct FotoMarke: View {
    let bild: UIImage
    let lage: CGPoint?
    var hoehe: CGFloat = 200

    var body: some View {
        Image(uiImage: bild)
            .resizable()
            .scaledToFit()
            .overlay {
                if let lage {
                    GeometryReader { geo in
                        let seite = min(geo.size.width, geo.size.height) * 0.3
                        RoundedRectangle(cornerRadius: Stil.radiusKlein, style: .continuous)
                            .stroke(Color.white, lineWidth: 3)
                            .shadow(color: .black.opacity(0.35), radius: 3)
                            .frame(width: seite, height: seite)
                            .position(x: geo.size.width * lage.x, y: geo.size.height * lage.y)
                    }
                }
            }
            // Rahmen erst nach der Markierung: sie sitzt auf dem Bild, nicht auf dem breiteren Feld.
            .frame(maxWidth: .infinity, maxHeight: hoehe)
            .clipped()
            .accessibilityHidden(true)
    }
}

/// Mini-Stapel: so viele Striche, wie Wörter fällig sind (höchstens fünf).
struct MiniStapel: View {
    let zahl: Int

    var body: some View {
        VStack(spacing: 2) {
            ForEach(0..<min(zahl, 5), id: \.self) { _ in
                Capsule()
                    .fill(Stil.akzent)
                    .frame(width: 28, height: 5)
            }
        }
        .frame(width: 30)
        .accessibilityHidden(true)
    }
}

/// Spickzettel zu einem Wort: Artikel mit Geschlecht, Mehrzahl und die Regel der Lernsprache.
struct SpickzettelBox: View {
    let article: String
    let plural: String
    let language: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Etikett(T("hint.title"))
            if !article.isEmpty {
                zeile(T("hint.article"), artikelText)
            }
            if !plural.isEmpty {
                zeile(T("hint.plural"), plural)
            }
            Text(T(Spickzettel.regel(language)))
                .schrift(.notiz)
                .foregroundStyle(Stil.tinte)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(Stil.abstand)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(RoundedRectangle(cornerRadius: Stil.radiusKlein, style: .continuous).strokeBorder(Stil.leise.opacity(0.5), style: StrokeStyle(lineWidth: 1.5, dash: [6, 5])))
    }

    private var artikelText: String {
        guard let key = Spickzettel.geschlecht(artikel: article, sprache: language) else { return article }
        return article + " · " + T(key)
    }

    private func zeile(_ titel: String, _ wert: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(titel).schrift(.etikett).foregroundStyle(Stil.leise)
            Text(wert).schrift(.textStark).foregroundStyle(Stil.tinte)
        }
    }
}

/// Seitentitel (z. B. „Szenen“) mit optionalem Zusatz rechts.
struct SeitenKopf: View {
    let titel: String
    var zusatz: String?

    var body: some View {
        HStack(alignment: .lastTextBaseline) {
            Text(titel)
                .schrift(.kopf)
                .foregroundStyle(Stil.tinte)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 8)
            if let zusatz { Etikett(zusatz) }
        }
    }
}
