import SwiftUI
import SwiftData
import PhotoCore

/// Start "Prüfen" (Prüfrunde 26.12., D1): ein großer Satz, für wen geprüft wird und ohne was ("Für mich ohne Erdnüsse,
/// Sesam und Kiwi", die Person ist antippbar), darunter der Sucher "Zutatenliste fotografieren" und zwei Textverweise
/// für Speisekarte und Gericht. Jede der drei Arten öffnet ihren eigenen Ablauf (die Art geht als Hinweis an die KI).
struct ShieldView: View {
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .title) private var sentenceSize: CGFloat = 28
    @Query(sort: \Check.date, order: .reverse) private var checks: [Check]
    let onScan: (CheckKind) -> Void
    let onShowShelf: () -> Void
    let onShowProfile: () -> Void

    @AppStorage(AllergyProfile.storageKey) private var answersData = Data()
    @AppStorage(Household.extrasKey) private var extrasData = Data()
    @AppStorage(Household.activeKey) private var activeID = Person.meID
    private var people: [Person] { Household.people(answersData: answersData, extrasData: extrasData) }
    private var person: Person { Household.active(people, id: activeID) }
    private var profile: AllergyProfile { person.profile }

    private var due: [Check] { ShelfInsights.dueForRecheck(checks) }

    var body: some View {
        NavigationStack {
            ScrollView {
                // Design-Prüfung D15: höchstens sechs Gruppen; Lauf 4 D19: die Arten stehen im Sucher, darunter nur
                // noch eine Textspalte (Notfall und ruhige Zeilen in derselben Form).
                VStack(alignment: .leading, spacing: 24) {
                    sentence
                    viewfinder
                    if profile.severity == .severe || !due.isEmpty || checks.first != nil { lines }
                }
                .padding(.horizontal, AppLayout.edge)
                .padding(.top, 16)
                .padding(.bottom, 24)
            }
            .screenBackground()
            // Kein Leistentitel "Prüfen" (D15): der Satz ist die Überschrift. Der Titel bleibt für den Zurück-Knopf.
            .navigationTitle(T("home.title"))
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    // MARK: Satz

    /// "Für mich ohne …" als Satz. Mit mehreren Personen öffnet ein Tipp auf den Satz die Auswahl.
    /// Kurze Namen (D8): "Nüsse" statt "Schalenfrüchte (Nüsse)", nur in diesem Satz.
    static func sentence(for person: Person) -> String {
        let names = person.profile.allergens.map(\.shortTitle) + person.profile.customTitles
        let who = person.isMe ? T("home.sentence.me") : person.name
        if names.isEmpty { return T("home.sentence.empty", who) }
        return T("home.sentence", who, names.formatted(.list(type: .and)))
    }

    /// Verhindert Silbentrennung (D8): Zwischen die Buchstaben eines Worts kommt ein unsichtbarer Wortverbinder
    /// (U+2060), so bricht die Zeile nur an Leerzeichen. Zu lange Wörter verkleinert `minimumScaleFactor`.
    static func unhyphenated(_ text: String) -> String {
        var out = ""
        var previous: Character?
        for character in text {
            if let previous, !previous.isWhitespace, !character.isWhitespace {
                out.append("\u{2060}")
            }
            out.append(character)
            previous = character
        }
        return out
    }

    @ViewBuilder
    private var sentence: some View {
        // 28 pt fett, höchstens drei Zeilen (D8): So steht der Sucher auch bei langen Listen weit oben.
        let text = Text(ShieldView.unhyphenated(ShieldView.sentence(for: person)))
            .font(.system(size: sentenceSize, weight: .bold))
            .foregroundStyle(Palette.ink)
            .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 3)
            .minimumScaleFactor(0.85)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityLabel(ShieldView.sentence(for: person))
        if people.count > 1 {
            Menu {
                ForEach(people) { candidate in
                    Button {
                        Haptics.tick()
                        activeID = candidate.id
                    } label: {
                        if candidate.id == person.id {
                            Label(candidate.name, systemImage: "checkmark")
                        } else {
                            Text(candidate.name)
                        }
                    }
                }
            } label: {
                VStack(alignment: .leading, spacing: 6) {
                    text.multilineTextAlignment(.leading)
                    Label(T("home.sentence.switch"), systemImage: "chevron.down")
                        .font(theme.font(.footnote, weight: .semibold))
                        .foregroundStyle(theme.accent)
                }
            }
            .accessibilityHint(T("home.sentence.switch"))
        } else if profile.isEmpty {
            Button(action: onShowProfile) {
                VStack(alignment: .leading, spacing: 6) {
                    text.multilineTextAlignment(.leading)
                    Text(T("home.sentence.choose"))
                        .font(theme.font(.footnote, weight: .semibold))
                        .foregroundStyle(theme.accent)
                }
            }
            .buttonStyle(.plain)
        } else {
            text
        }
    }

    // MARK: Sucher

    /// D19 (Lauf 4): Sucher mit den beiden anderen Arten als Textzeile unten ("Speisekarte · Gericht erfragen").
    /// Die Fläche selbst startet die Zutatenliste; die Verweise sind eigene Knöpfe darüber.
    private var viewfinder: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Palette.surface)
                .contentShape(Rectangle())
                .onTapGesture { scanLabel() }
                .accessibilityHidden(true)
            ViewfinderCorners(length: 30, radius: 16)
                .stroke(Palette.ink, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                .padding(14)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            VStack(spacing: 14) {
                Button(action: scanLabel) { viewfinderLabel }
                    .buttonStyle(.plain)
                    .accessibilityElement(children: .combine)
                    .accessibilityAddTraits(.isButton)
                modeLinks
            }
            .padding(.vertical, 28)
        }
        .frame(minHeight: 220)
    }

    private func scanLabel() {
        Haptics.tap()
        onScan(.label)
    }

    private var viewfinderLabel: some View {
        VStack(spacing: 12) {
            Image(systemName: "text.viewfinder")
                .font(.system(size: 34, weight: .regular))
                .foregroundStyle(theme.accent)
            Text(T("home.scan.label"))
                .font(theme.font(.title3, weight: .semibold))
                .foregroundStyle(Palette.ink)
            Text(T("home.scan.sub"))
                .font(theme.font(.footnote))
                .foregroundStyle(Color.readableSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)
            if !core.purchases.hasAccess {
                // Gratis-Zähler im Sucher unter dem Untertitel (D15), statt als eigene Zeile.
                Text(T("home.free", core.gate.freeScansLeft))
                    .font(theme.font(.footnote))
                    .foregroundStyle(Color.readableSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 28)
            }
        }
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
    }

    /// Schriftgröße der Arten-Zeile im Sucher (D19: 15 pt halbfett, Violett).
    static let modeLinkSize: CGFloat = 15

    private var modeLinks: some View {
        HStack(spacing: 8) {
            Button(T("home.mode.menu")) { onScan(.menu) }
            Text(verbatim: "·").foregroundStyle(Color.readableSecondary).accessibilityHidden(true)
            Button(T("home.mode.dish")) { onScan(.dish) }
        }
        .font(.system(size: ShieldView.modeLinkSize, weight: .semibold))
        .tint(theme.accent)
        .buttonStyle(.borderless)
        .multilineTextAlignment(.center)
        .padding(.horizontal, 20)
    }

    // MARK: Zeilen unter dem Sucher

    /// Breite der Symbolspalte (D19): gleich dem Packungsfoto der Prüfungszeile, so stehen alle Zeilentitel auf
    /// derselben Kante.
    static let symbolColumn: CGFloat = 56

    private var lines: some View {
        VStack(alignment: .leading, spacing: 0) {
            if profile.severity == .severe {
                emergencyLine
                if !due.isEmpty || checks.first != nil { Divider() }
            }
            if !due.isEmpty {
                Button(action: onShowShelf) {
                    lineRow(symbol: "arrow.triangle.2.circlepath",
                            title: due.count == 1 ? T("home.recheck.title.one") : T("home.recheck.title", due.count),
                            detail: ShieldView.recheckDetail(count: due.count))
                }
                .buttonStyle(.plain)
                Divider()
            }
            if let last = checks.first {
                NavigationLink { CheckDetailView(check: last) } label: { CheckRow(check: last, profile: profile) }
                    .buttonStyle(.plain)
                // "Alle Prüfungen" nur, wenn die Erneut-Zeile nicht schon in den Verlauf führt (D15: ≤ 6 Gruppen).
                if due.isEmpty {
                    Divider()
                    Button(T("home.last.all"), action: onShowShelf)
                        .font(theme.font(.subheadline, weight: .semibold))
                        .tint(theme.accent)
                        .padding(.top, 12)
                }
            }
        }
    }

    /// Satz unter "erneut prüfen" in Einzahl oder Mehrzahl (D8): "Du hast es …" bei einem Produkt.
    static func recheckDetail(count: Int) -> String {
        count == 1 ? T("home.recheck.sub.one") : T("home.recheck.sub")
    }

    /// Farbe des Hinweises "Erneut prüfen" in einer Produktzeile: bei schwerer Allergie rot wie die Spuren, sonst
    /// bernstein (D6, Lauf 3 G10).
    static func recheckTint(_ severity: Severity) -> Color {
        severity.tracesMatter ? Palette.redInk : Palette.amberInk
    }

    /// Symbol der Erneut-prüfen-Zeile auf dem Start: Tinte, denn Farbe heißt in Spurenfrei nur Urteil (D15).
    static let recheckSymbolColor: Color = Palette.ink

    private func lineRow(symbol: String, title: String, detail: String, chevron: Bool = true) -> some View {
        HStack(spacing: 14) {
            Image(systemName: symbol)
                .font(.title3)
                .foregroundStyle(ShieldView.recheckSymbolColor)
                .frame(width: ShieldView.symbolColumn)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(theme.font(.body, weight: .semibold)).foregroundStyle(Palette.ink)
                Text(detail).font(theme.font(.footnote)).foregroundStyle(Color.readableSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            if chevron {
                Image(systemName: "chevron.right").font(.footnote).foregroundStyle(Color.readableSecondary)
            }
        }
        .padding(.vertical, 12)
        .contentShape(Rectangle())
    }

    // MARK: Notfall

    /// D19: gleiche Form wie die anderen Zeilen (Symbolspalte, Titel in Tinte), ohne Pfeil.
    private var emergencyLine: some View {
        lineRow(symbol: "cross.case", title: T("home.emergency.title"), detail: T("home.emergency.body"), chevron: false)
            .accessibilityElement(children: .combine)
    }
}

/// Zeile für eine Prüfung (Prüfrunde 26.12., D4): Packungsfoto 56 pt, Name, Treffer als rotes Wort, bei alten
/// Prüfungen der Hinweis "Erneut prüfen" in derselben Zeile.
struct CheckRow: View {
    @Environment(\.theme) private var theme
    let check: Check
    let profile: AllergyProfile
    /// Größe des Vorschaubilds (Produkte: 44 pt, D11).
    var thumbSize: CGFloat = 56
    /// Wie oft dieses Produkt geprüft wurde (Produkte gruppiert, D11). Ab 2 steht "4× geprüft · zuletzt …" darunter.
    var timesChecked = 1

    var body: some View {
        HStack(spacing: 14) {
            Group {
                if let data = check.photo, let image = UIImage(data: data) {
                    Image(uiImage: image).resizable().scaledToFill()
                } else {
                    ZStack { Palette.surface; Image(systemName: symbol).foregroundStyle(Color.readableSecondary) }
                }
            }
            .frame(width: thumbSize, height: thumbSize)
            .clipShape(RoundedRectangle(cornerRadius: thumbSize * 0.22, style: .continuous))
            // Heller Rand, damit helle Packungsfotos nicht in den weißen Grund laufen.
            .overlay(RoundedRectangle(cornerRadius: thumbSize * 0.22, style: .continuous).strokeBorder(Palette.line, lineWidth: 1))
            VStack(alignment: .leading, spacing: 3) {
                Text(check.displayName)
                    .font(theme.font(.body, weight: .semibold))
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1)
                if timesChecked > 1 {
                    Text(CheckRow.countLine(timesChecked, latest: check.date))
                        .font(theme.font(.caption))
                        .foregroundStyle(Color.readableSecondary)
                        .lineLimit(1)
                }
                if let verdict {
                    let line = CheckRow.line(verdict, theme: theme)
                    Text(line.text)
                        .font(theme.font(.subheadline, weight: line.marked ? .semibold : .regular))
                        .foregroundStyle(line.color)
                        .lineLimit(1)
                }
                if isDue {
                    Text(T("shelf.row.recheck"))
                        .font(theme.font(.caption, weight: .semibold))
                        .foregroundStyle(ShieldView.recheckTint(profile.severity))
                }
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").font(.footnote).foregroundStyle(Color.readableSecondary)
        }
        .padding(.vertical, 10)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var verdict: Verdict? {
        check.analysis.map { AllergenCheck.verdict(for: $0, profile: profile) }
    }

    private var isDue: Bool {
        check.kind == .label && !check.productName.isEmpty && ShelfInsights.daysSince(check.date) >= ShelfInsights.recheckDays
    }

    private var symbol: String {
        switch check.kind {
        case .dish: return "fork.knife"
        case .menu: return "menucard"
        default: return "list.bullet.rectangle.portrait"
        }
    }

    /// "4× geprüft · zuletzt 26. Dez. 2026".
    static func countLine(_ count: Int, latest: Date) -> String {
        T("shelf.row.count", count, latest.formatted(date: .abbreviated, time: .omitted))
    }

    /// Was in der Zeile unter dem Namen steht: Treffer rot, Spuren rot bei schwerer Allergie, sonst bernstein,
    /// sonst das Urteil in seiner Farbe.
    static func line(_ verdict: Verdict, theme: Theme) -> (text: String, color: Color, marked: Bool) {
        if !verdict.contains.isEmpty {
            return (verdict.contains.prefix(3).map(\.title).joined(separator: ", "), Palette.redInk, true)
        }
        if !verdict.traces.isEmpty {
            let names = verdict.traces.prefix(3).map(\.title).joined(separator: ", ")
            return (T("summary.traces", names), verdict.tracesMatter ? Palette.redInk : Palette.amberInk, true)
        }
        let style = VerdictStyle(verdict, theme: theme)
        if verdict.level == .nothingFound { return (T("verdict.none.short"), Palette.blueGrey, false) }
        if !verdict.possible.isEmpty {
            return (T("summary.possible", verdict.possible.prefix(3).map(\.title).joined(separator: ", ")),
                    verdict.tracesMatter ? Palette.redInk : Palette.amberInk, true)
        }
        return (style.title, style.color, false)
    }
}
