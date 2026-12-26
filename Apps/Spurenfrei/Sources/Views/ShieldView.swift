import SwiftUI
import SwiftData
import PhotoCore

/// Start "Prüfen" (Prüfrunde 26.12., D1): ein großer Satz, für wen geprüft wird und ohne was ("Für mich ohne Erdnüsse,
/// Sesam und Kiwi", die Person ist antippbar), darunter der Sucher "Zutatenliste fotografieren" und zwei Textverweise
/// für Speisekarte und Gericht. Jede der drei Arten öffnet ihren eigenen Ablauf (die Art geht als Hinweis an die KI).
struct ShieldView: View {
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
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
                VStack(alignment: .leading, spacing: 24) {
                    sentence
                    viewfinder
                    modeLinks
                    if !core.purchases.hasAccess {
                        Text(T("home.free", core.gate.freeScansLeft))
                            .font(theme.font(.footnote))
                            .foregroundStyle(Color.readableSecondary)
                    }
                    if !due.isEmpty || checks.first != nil { quietLines }
                    if profile.severity == .severe { emergencyLine }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(T("home.title"))
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    // MARK: Satz

    /// "Für mich ohne …" als Satz. Mit mehreren Personen öffnet ein Tipp auf den Satz die Auswahl.
    static func sentence(for person: Person) -> String {
        let names = person.profile.allergens.map(\.title) + person.profile.customTitles
        let who = person.isMe ? T("home.sentence.me") : person.name
        if names.isEmpty { return T("home.sentence.empty", who) }
        return T("home.sentence", who, names.formatted(.list(type: .and)))
    }

    @ViewBuilder
    private var sentence: some View {
        let text = Text(ShieldView.sentence(for: person))
            .font(.largeTitle.bold())
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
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

    private var viewfinder: some View {
        Button {
            Haptics.tap()
            onScan(.label)
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Palette.surface)
                ViewfinderCorners(length: 30, radius: 16)
                    .stroke(Palette.ink, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                    .padding(14)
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
                }
            }
            .frame(height: 220)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    private var modeLinks: some View {
        HStack(spacing: 22) {
            Button(T("home.mode.menu")) { onScan(.menu) }
            Button(T("home.mode.dish")) { onScan(.dish) }
            Spacer(minLength: 0)
        }
        .font(theme.font(.body, weight: .semibold))
        .tint(theme.accent)
    }

    // MARK: Ruhige Zeilen

    private var quietLines: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !due.isEmpty {
                Button(action: onShowShelf) {
                    lineRow(symbol: "arrow.triangle.2.circlepath",
                            title: due.count == 1 ? T("home.recheck.title.one") : T("home.recheck.title", due.count),
                            detail: T("home.recheck.sub"))
                }
                .buttonStyle(.plain)
                Divider()
            }
            if let last = checks.first {
                NavigationLink { CheckDetailView(check: last) } label: { CheckRow(check: last, profile: profile) }
                    .buttonStyle(.plain)
                Divider()
                Button(T("home.last.all"), action: onShowShelf)
                    .font(theme.font(.subheadline, weight: .semibold))
                    .tint(theme.accent)
                    .padding(.top, 12)
            }
        }
    }

    private func lineRow(symbol: String, title: String, detail: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: symbol)
                .font(.title3)
                .foregroundStyle(Palette.amberInk)
                .frame(width: 32)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(theme.font(.body, weight: .semibold)).foregroundStyle(Palette.ink)
                Text(detail).font(theme.font(.footnote)).foregroundStyle(Color.readableSecondary)
            }
            Spacer()
            Image(systemName: "chevron.right").font(.footnote).foregroundStyle(Color.readableSecondary)
        }
        .padding(.vertical, 12)
        .contentShape(Rectangle())
    }

    // MARK: Notfall

    private var emergencyLine: some View {
        Label {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("home.emergency.title")).font(theme.font(.subheadline, weight: .semibold))
                Text(T("home.emergency.body")).font(theme.font(.footnote)).foregroundStyle(Color.readableSecondary)
            }
        } icon: {
            Image(systemName: "cross.case").foregroundStyle(Palette.ink)
        }
    }
}

/// Zeile für eine Prüfung (Prüfrunde 26.12., D4): Packungsfoto 56 pt, Name, Treffer als rotes Wort, bei alten
/// Prüfungen der Hinweis "Erneut prüfen" in derselben Zeile.
struct CheckRow: View {
    @Environment(\.theme) private var theme
    let check: Check
    let profile: AllergyProfile

    var body: some View {
        HStack(spacing: 14) {
            Group {
                if let data = check.photo, let image = UIImage(data: data) {
                    Image(uiImage: image).resizable().scaledToFill()
                } else {
                    ZStack { Palette.surface; Image(systemName: symbol).foregroundStyle(Color.readableSecondary) }
                }
            }
            .frame(width: 56, height: 56)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            VStack(alignment: .leading, spacing: 3) {
                Text(check.displayName)
                    .font(theme.font(.body, weight: .semibold))
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1)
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
                        .foregroundStyle(Palette.amberInk)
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

    /// Was in der Zeile unter dem Namen steht: Treffer rot, nur Spuren bernstein, sonst das Urteil in seiner Farbe.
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
            return (T("summary.possible", verdict.possible.prefix(3).map(\.title).joined(separator: ", ")), Palette.amberInk, true)
        }
        return (style.title, style.color, false)
    }
}
