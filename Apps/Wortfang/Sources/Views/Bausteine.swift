import SwiftUI
import PhotoCore

/// Merktreppe: fünf ansteigende Stufen (1, 3, 7, 14, 30 Tage), auf jeder die Zahl der Wörter, die gerade so lange warten.
/// Die oberste Stufe (sitzt) ist mohnrot. Ersetzt Ring und Balken.
struct MerktreppeBild: View {
    let stufen: [Int]

    var body: some View {
        HStack(alignment: .bottom, spacing: 6) {
            ForEach(Array(stufen.enumerated()), id: \.offset) { index, zahl in
                VStack(spacing: 6) {
                    Text("\(zahl)")
                        .font(.system(.title2, design: .rounded).weight(.medium))
                        .monospacedDigit()
                        .foregroundStyle(index == stufen.count - 1 ? Stil.aufAkzent : Stil.tinte)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .padding(.top, 8)
                        .frame(maxWidth: .infinity, alignment: .top)
                        .frame(height: 44 + 16 * CGFloat(index), alignment: .top)
                        .background(RoundedRectangle(cornerRadius: Stil.radiusKlein, style: .continuous)
                            .fill(index == stufen.count - 1 ? Stil.schildPunkt : Stil.stufe))
                    Text(TN("stair.days", Merktreppe.tage(stufe: index)))
                        .font(.caption)
                        .foregroundStyle(Stil.leise)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
        }
        // Fünf Spalten nebeneinander: Ab hier bliebe den Zahlen kein Platz mehr. VoiceOver liest alles vor.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(a11y)
    }

    private var a11y: String {
        let teile = stufen.enumerated().map { index, zahl in
            TN("stair.days", Merktreppe.tage(stufe: index)) + ": " + TN("scene.words", zahl)
        }
        return ([T("stair.title")] + teile).joined(separator: ", ")
    }
}

/// Serie als sieben Kästchen der Woche (Montag bis Sonntag): geübt schwarz, freier Tag grau, heute mit rotem Rand.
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
                    .overlay(RoundedRectangle(cornerRadius: Stil.radiusKlein, style: .continuous)
                        .stroke(status == .heute ? Stil.akzent : Stil.linie, lineWidth: status == .heute ? 1.5 : Stil.strich))
                } else {
                    Capsule(style: .continuous)
                        .fill(flaeche(status))
                        .frame(width: 9, height: 18)
                        .overlay(Capsule(style: .continuous)
                            .stroke(status == .heute ? Stil.akzent : Stil.linie, lineWidth: status == .heute ? 1.5 : Stil.strich))
                }
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(a11y)
    }

    private func flaeche(_ status: TagStatus) -> Color {
        switch status {
        case .geuebt: return Stil.tinte
        case .frei: return Stil.stufe
        case .heute, .offen, .kommt: return Color.clear
        }
    }

    private func schriftFarbe(_ status: TagStatus) -> Color {
        switch status {
        case .geuebt: return Stil.papier
        case .heute: return Stil.akzentText
        case .frei: return Stil.tinte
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
        .wortFlaeche()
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
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .lastTextBaseline) {
                name.fixedSize()
                Spacer(minLength: 8)
                if let zusatz { Etikett(zusatz).fixedSize() }
            }
            VStack(alignment: .leading, spacing: 2) {
                name
                if let zusatz { Etikett(zusatz) }
            }
        }
    }

    private var name: some View {
        Text(titel)
            .schrift(.kopf)
            .foregroundStyle(Stil.tinte)
            .accessibilityAddTraits(.isHeader)
    }
}
