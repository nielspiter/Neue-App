import SwiftUI
import PhotoCore

/// Bild eines Worts: Ausschnitt um sein Ding im Foto. Wörter ohne Ding („morgen“, „danke“) bekommen kein Ersatzbild.
struct WortBild: View {
    @Environment(WortSpeicher.self) private var store
    let word: WordCard
    var seite: CGFloat = 50
    var radius: CGFloat = 10

    var body: some View {
        if let lage = word.lage, let bild = store.bild(word: word) {
            let umfang = word.umfang
            let ding = CGRect(x: lage.x - umfang.width / 2, y: lage.y - umfang.height / 2, width: umfang.width, height: umfang.height)
            let ganz = DingBild.mitGesicht(ding, frei: store.frei(word: word), bild: bild.size)
            DingBild(bild: bild, lage: CGPoint(x: ganz.midX, y: ganz.midY), umfang: ganz.size, seite: seite, radius: radius)
        }
    }
}

/// Fünf Stapel (Pause 1, 3, 7, 14, 30 Tage): je ein Bild, die Zahl der Wörter und ihre Pause. Antippen zeigt die Wörter.
struct MerkStapel: View {
    let stapel: [[WordCard]]
    let onStapel: (Int) -> Void
    @Environment(WortSpeicher.self) private var store
    @Environment(\.dynamicTypeSize) private var schriftgroesse

    var body: some View {
        if schriftgroesse.isAccessibilitySize { zeilen } else { spalten }
    }

    private var spalten: some View {
        // Fünf Bilder aus möglichst verschiedenen Fotos, auf denen etwas zu sehen ist: nicht nur Himmel, nicht viermal derselbe Hund.
        let vorne = Bildkontrast.vorne(stapel, ort: { store.scene(containing: $0.id)?.id }) { store.bild(word: $0) }
        return VStack(spacing: 0) {
            HStack(alignment: .top, spacing: 8) {
                ForEach(stapel.indices, id: \.self) { index in
                    knopf(index) {
                        VStack(spacing: 0) {
                            bild(index, vorn: vorne[index])
                            Text("\(stapel[index].count)")
                                .schrift(.zwischen)
                                .monospacedDigit()
                                .foregroundStyle(Stil.tinte)
                                .padding(.top, 8)
                            Text(TN("stair.days", Merktreppe.tage(stufe: index)))
                                .schrift(.klein)
                                .foregroundStyle(Stil.leise)
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }
            // Klammer unter den Stapeln ab sieben Tagen.
            GeometryReader { geo in
                let spalte = (geo.size.width + 8) / CGFloat(max(stapel.count, 1))
                let links = spalte * CGFloat(Merktreppe.sitztAb - 1)
                VStack(spacing: 5) {
                    Rectangle().fill(Stil.tinte).frame(height: 2)
                    Text(T("stair.known")).schrift(.kleinStark).foregroundStyle(Stil.tinte).lineLimit(1).minimumScaleFactor(0.7)
                }
                .frame(width: max(geo.size.width - links, 1))
                .offset(x: links)
            }
            .frame(height: 30)
            .padding(.top, 8)
            .accessibilityHidden(true)
        }
    }

    /// Größte Schrift: eine Zeile je Stapel.
    private var zeilen: some View {
        VStack(spacing: 0) {
            ForEach(stapel.indices, id: \.self) { index in
                knopf(index) {
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        Text(TN("stair.days", Merktreppe.tage(stufe: index))).schrift(.text).foregroundStyle(Stil.tinte)
                        Spacer(minLength: 8)
                        if index >= Merktreppe.sitztAb - 1 { Text(T("stair.known")).schrift(.klein).foregroundStyle(Stil.leise) }
                        Text("\(stapel[index].count)").schrift(.textStark).foregroundStyle(Stil.tinte)
                    }
                    .padding(.vertical, 12)
                    .overlay(alignment: .bottom) { Haarlinie() }
                }
            }
        }
    }

    private func knopf<Inhalt: View>(_ index: Int, @ViewBuilder inhalt: () -> Inhalt) -> some View {
        let zahl = stapel[index].count
        let sitzt = index >= Merktreppe.sitztAb - 1 ? ", " + T("stair.known") : ""
        return Button { onStapel(index) } label: { inhalt().contentShape(Rectangle()) }
            .buttonStyle(.plain)
            .disabled(zahl == 0)
            .accessibilityLabel(TN("stair.days", Merktreppe.tage(stufe: index)) + ": " + TN("scene.words", zahl) + sitzt)
    }

    private func bild(_ index: Int, vorn: WordCard?) -> some View {
        let woerter = stapel[index]
        return ZStack(alignment: .top) {
            if woerter.count > 2 {
                RoundedRectangle(cornerRadius: 8, style: .continuous).fill(Stil.rahmen).frame(width: 42, height: 20)
            }
            if woerter.count > 1 {
                RoundedRectangle(cornerRadius: 9, style: .continuous).fill(Stil.offen).frame(width: 52, height: 20).padding(.top, 5)
            }
            Group {
                if let vorn {
                    WortBild(word: vorn, seite: 62, radius: 11)
                } else {
                    RoundedRectangle(cornerRadius: 11, style: .continuous).fill(woerter.isEmpty ? Stil.flaeche : Stil.offen)
                }
            }
            .frame(width: 62, height: 62)
            .padding(.top, 10)
        }
        .frame(height: 72)
    }
}

/// Serie als sieben Felder der Woche (Montag bis Sonntag): geübt schwarz mit Haken, freier Tag umrandet, heute kräftig umrandet, solange nicht geübt ist.
struct WochenFelder: View {
    let woche: [TagStatus]

    private var kuerzel: [String] {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = AppSprache.locale
        let namen = calendar.shortStandaloneWeekdaySymbols
        // Montag zuerst (Serie nach Kalenderwoche).
        return Array(namen[1...]) + [namen[0]]
    }

    var body: some View {
        HStack(spacing: 7) {
            ForEach(Array(woche.enumerated()), id: \.offset) { index, status in
                VStack(spacing: 5) {
                    feld(status).frame(height: 30)
                    Text(index < kuerzel.count ? kuerzel[index] : "")
                        .schrift(status == .heute ? .kleinStark : .klein)
                        .foregroundStyle(status == .heute ? Stil.tinte : Stil.leise)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(a11y)
    }

    @ViewBuilder
    private func feld(_ status: TagStatus) -> some View {
        let form = RoundedRectangle(cornerRadius: 7, style: .continuous)
        switch status {
        case .geuebt:
            form.fill(Stil.tinte).overlay(Image(systemName: "checkmark").font(.system(size: 13, weight: .bold)).foregroundStyle(Stil.aufTinte))
        case .frei:
            form.strokeBorder(Stil.rahmen, lineWidth: 1.5)
                .overlay(Text(T("week.free")).schrift(.klein).foregroundStyle(Stil.leise).lineLimit(1).minimumScaleFactor(0.5).padding(.horizontal, 3))
        case .heute:
            form.strokeBorder(Stil.tinte, lineWidth: 2)
        case .offen:
            form.strokeBorder(Stil.linie, lineWidth: 1.5)
        case .kommt:
            form.fill(Stil.flaeche)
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
    var lemma = ""
    let plural: String
    let language: String
    var gender: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("hint.title")).schrift(.notizStark).foregroundStyle(Stil.tinte).accessibilityAddTraits(.isHeader)
            if !article.isEmpty { zeile(T("hint.article"), artikelText) }
            if !plural.isEmpty { zeile(T("hint.plural"), plural.gesetzt) }
            Text(T(Spickzettel.regel(language)))
                .schrift(.notiz)
                .foregroundStyle(Stil.leise)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var artikelText: String {
        guard let key = Spickzettel.geschlecht(artikel: article, lemma: lemma, mehrzahl: plural, sprache: language, angabe: gender) else { return article.gesetzt }
        return article.gesetzt + ", " + T(key)
    }

    private func zeile(_ titel: String, _ wert: String) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: 8) { teile(titel, wert) }
            VStack(alignment: .leading, spacing: 0) { teile(titel, wert) }
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func teile(_ titel: String, _ wert: String) -> some View {
        Text(titel).schrift(.notiz).foregroundStyle(Stil.leise)
        Text(wert).schrift(.notizStark).foregroundStyle(Stil.tinte)
    }
}

/// Wort mit Artikel, dahinter klein das Geschlecht, wo der Artikel es verschweigt („l’albero m.“), darunter die Übersetzung.
struct WortZeile: View {
    let display: String
    let kurz: String?
    let translation: String
    var gross = false

    var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(display.gesetzt).schrift(gross ? .titel : .textStark).foregroundStyle(Stil.tinte)
                if let kurz { Text(kurz).schrift(.klein).foregroundStyle(Stil.leise) }
            }
            Text(translation.gesetzt).schrift(gross ? .text : .notiz).foregroundStyle(gross ? Stil.tinte : Stil.leise)
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }
}

/// Satz der Seite mit rundem Knopf rechts (z. B. Suche).
struct SeitenKopf: View {
    let titel: String
    var symbol: String?
    var ansage = ""
    var action: () -> Void = {}

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(titel)
                .schrift(.kopf)
                .foregroundStyle(Stil.tinte)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .accessibilityAddTraits(.isHeader)
            if let symbol { RundKnopf(symbol: symbol, ansage: ansage, action: action) }
        }
    }
}

/// Suchfeld unter dem Seitenkopf.
struct SuchFeld: View {
    let hinweis: String
    @Binding var text: String
    var fokus: FocusState<Bool>.Binding

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass").foregroundStyle(Stil.leise).accessibilityHidden(true)
            TextField(hinweis, text: $text)
                .schrift(.text)
                .foregroundStyle(Stil.tinte)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled(true)
                .submitLabel(.search)
                .focused(fokus)
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 44)
        .background(RoundedRectangle(cornerRadius: Stil.radius, style: .continuous).fill(Stil.flaeche))
    }
}

/// Gelesene Zeilen eines Text-Fotos (Speisekarte, Schild) mit Übersetzung.
struct TextZeilen: View {
    let zeilen: [TextLine]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(TN("catch.lines", zeilen.count)).schrift(.notizStark).foregroundStyle(Stil.tinte).accessibilityAddTraits(.isHeader)
            ForEach(Array(zeilen.enumerated()), id: \.offset) { _, zeile in
                VStack(alignment: .leading, spacing: 2) {
                    Text(zeile.original).schrift(.textStark).foregroundStyle(Stil.tinte)
                    Text(zeile.translation).schrift(.notiz).foregroundStyle(Stil.leise)
                }
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityElement(children: .combine)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Schriftgröße der Schilder: wächst mit der Einstellung des iPhones, bleibt aber so klein, dass das Foto sichtbar bleibt.
enum Schildschrift {
    static func groesse(_ typ: DynamicTypeSize) -> CGFloat {
        if typ.isAccessibilitySize { return 24 }
        return typ >= .xxLarge ? 19 : 16
    }
}
