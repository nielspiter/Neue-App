import SwiftUI
import SwiftData
import PhotoCore

/// Start (Leitbild F1, Platz 1 der Entwürfe Fassung 2: „Etikett-Rahmen“, Stil „Zutatenverzeichnis“, SOLL.md Abschnitt 16).
/// Oben der Titel, darunter der Etikett-Rahmen „Zutaten:“ als Kamera-Knopf (ein Tipp bis zur Kamera), der Prüfstreifen
/// „Geprüft für“ (Profil), offene Herstellerfragen, schnelles Nachschlagen und „Zuletzt geprüft“ als Textzeilen mit Urteilswort.
/// Keine Karten, keine Schatten, keine Bilder: Linien wie die Nährwerttabelle, Werte aus `ZKStyle`.
struct HomeView: View {
    @Environment(CoreServices.self) private var core
    @Query(sort: \Check.date, order: .reverse) private var checks: [Check]
    let onScan: () -> Void
    let onLookup: (String) -> Void
    let onShowShelf: () -> Void
    let onShowProfile: () -> Void

    @State private var lookup = ""
    @State private var opened: Check?

    @AppStorage(DietProfile.dietsKey) private var dietsRaw = ""
    @AppStorage(DietProfile.strictKey) private var strictRaw = ""
    private var profile: DietProfile { DietProfile.from(dietsRaw: dietsRaw, strictRaw: strictRaw) }
    private var openQuestions: [Check] { checks.filter { $0.askedMakerAt != nil && !$0.makerAnswered } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    header
                    labelFrame.padding(.top, 16)
                    checkedForStrip.padding(.top, 12)
                    if !openQuestions.isEmpty { questions.padding(.top, 20) }
                    if checks.isEmpty {
                        howItWorks.padding(.top, 20)
                    } else {
                        recent.padding(.top, 20)
                    }
                    lookupRow.padding(.top, 24)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 96)
            }
            .background(ZKStyle.paper.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .navigationTitle(T("tab.check"))
            .navigationDestination(item: $opened) { check in
                CheckDetailView(check: check)
            }
        }
    }

    // MARK: Titel

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("home.title")).font(ZKStyle.head(34))
                .foregroundStyle(ZKStyle.ink).accessibilityAddTraits(.isHeader)
            Text(T("home.subtitle")).font(ZKStyle.text(16, weight: .semibold))
                .foregroundStyle(ZKStyle.ink)
        }
    }

    // MARK: Kamera-Karte mit Mandarinen-Fläche (Markenzeichen 1)

    private var labelFrame: some View {
        Button(action: onScan) {
            VStack(alignment: .leading, spacing: 10) {
                // Blindtest v2 Nr. 4: kein Formular-Etikett „Zutaten:“ mehr, die Karte beginnt mit der Aktion.
                // Astra Runde 1: kein innerer Strich-Rahmen mehr, eine große eindeutige Aktion; die ganze Fläche ist der Knopf.
                HStack(spacing: 14) {
                    Image(systemName: "camera.viewfinder").font(.system(size: 28, weight: .regular))
                        .foregroundStyle(ZKStyle.accent)
                        .frame(width: 56, height: 56)
                        .background(ZKStyle.card, in: Circle())
                    Text(T("home.frame.tap")).font(ZKStyle.text(20, weight: .semibold)).multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(16)
                .frame(maxWidth: .infinity, minHeight: 120, alignment: .leading)
                .background(ZKStyle.marker.opacity(0.55), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                Text(T("home.frame.hint")).font(ZKStyle.text(15))
                if !core.purchases.hasAccess {
                    Text(core.gate.freeScansLeft == 1 ? T("home.free.one") : T("home.free", core.gate.freeScansLeft))
                        .font(ZKStyle.text(13, weight: .semibold)).foregroundStyle(ZKStyle.mute)
                }
            }
            .foregroundStyle(ZKStyle.ink)
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .zkCard()
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("scan.button"))
        .accessibilityHint(T("home.scan.sub"))
    }

    // MARK: Prüfstreifen „Geprüft für“ (Markenzeichen 2)

    private var checkedForStrip: some View {
        Button(action: onShowProfile) {
            // Blindtest v3 Nr. 3 (17.12.2026): schmale Chip-Leiste statt eigener Karte – eine Hauptsache (Foto), dann Ruhe.
            HStack(spacing: 8) {
                Text(T("home.checkedfor")).font(ZKStyle.label(12)).foregroundStyle(ZKStyle.mute)
                ForEach(profile.diets) { diet in
                    Text(diet.title).font(ZKStyle.text(14, weight: .semibold))
                        .padding(.horizontal, 10).padding(.vertical, 5)
                        .background(ZKStyle.card, in: Capsule())
                        .overlay(Capsule().strokeBorder(ZKStyle.line, lineWidth: 1))
                        .lineLimit(1).minimumScaleFactor(0.7)
                }
                Spacer(minLength: 6)
                Text(profile.strictness.title + " ›").font(ZKStyle.text(13)).foregroundStyle(ZKStyle.mute).lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundStyle(ZKStyle.ink)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("home.profile.hint"))
    }

    // MARK: Offene Herstellerfragen

    private var questions: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(openQuestions.count == 1 ? T("home.questions.one") : T("home.questions", openQuestions.count))
            ForEach(Array(openQuestions.prefix(3).enumerated()), id: \.element.id) { index, check in
                if index > 0 { ZKRule(weight: ZKStyle.ruleHair) }
                Button { opened = check } label: {
                    HStack(alignment: .firstTextBaseline) {
                        Text(check.displayName).font(ZKStyle.text(16, weight: .semibold)).lineLimit(2)
                        Spacer()
                        if let asked = check.askedMakerAt {
                            Text(asked, format: .dateTime.day().month()).font(ZKStyle.text(13)).foregroundStyle(ZKStyle.mute)
                        }
                    }
                    .foregroundStyle(ZKStyle.ink)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            Text(T("home.questions.hint")).font(ZKStyle.text(13)).foregroundStyle(ZKStyle.mute).padding(.top, 8)
        }
    }

    // MARK: Erster Start

    private var howItWorks: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZKRule(weight: ZKStyle.ruleMedium)
            ZKLabel(T("home.how")).padding(.vertical, 8)
            ForEach(Array([("plan.step.photo", "plan.step.photo.d"), ("plan.step.clarify", "plan.step.clarify.d"),
                           ("plan.step.shelf", "plan.step.shelf.d")].enumerated()), id: \.offset) { index, step in
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text("\(index + 1)").font(ZKStyle.head(20))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T(step.0)).font(ZKStyle.text(16, weight: .semibold))
                        Text(T(step.1)).font(ZKStyle.text(14)).foregroundStyle(ZKStyle.mute)
                    }
                }
                .foregroundStyle(ZKStyle.ink)
                .padding(.vertical, 10)
                .accessibilityElement(children: .combine)
                ZKRule(weight: ZKStyle.ruleHair)
            }
        }
    }

    // MARK: Zuletzt geprüft (Textzeilen, keine Bilder)

    private var recent: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(T("home.recent"))
            ForEach(Array(checks.prefix(4).enumerated()), id: \.element.id) { index, check in
                if index > 0 { ZKRule(weight: ZKStyle.ruleHair) }
                Button { opened = check } label: { CheckLine(check: check, profile: profile) }
                    .buttonStyle(.plain)
            }
            ZKRule(weight: ZKStyle.ruleHair)
            Button(action: onShowShelf) {
                HStack {
                    Text(T("home.all")).font(ZKStyle.text(15, weight: .semibold)).foregroundStyle(ZKStyle.accent)
                    Spacer()
                    Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(ZKStyle.mute)
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: E-Nummer nachschlagen

    private var lookupRow: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZKRule(weight: ZKStyle.ruleMedium)
            ZKLabel(T("home.lookup"))
            HStack(spacing: 0) {
                TextField(T("home.lookup.placeholder"), text: $lookup)
                    .font(ZKStyle.text(16))
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .submitLabel(.search)
                    .onSubmit(submitLookup)
                    .padding(.horizontal, 10)
                    .frame(minHeight: 44)
                    .overlay(RoundedRectangle(cornerRadius: ZKStyle.smallCorner, style: .continuous).strokeBorder(ZKStyle.line, lineWidth: 1))
                Button(action: submitLookup) {
                    Text(T("home.lookup.go")).font(ZKStyle.label(13))
                        .foregroundStyle(ZKStyle.onInk).padding(.horizontal, 14).frame(minHeight: 44)
                        .background(ZKStyle.ink)
                }
                .buttonStyle(.plain)
                .disabled(lookup.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            Text(T("home.lookup.free")).font(ZKStyle.text(13)).foregroundStyle(ZKStyle.mute)
        }
    }

    private func submitLookup() {
        let query = lookup.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return }
        onLookup(query)
        lookup = ""
    }
}

/// Eine Textzeile für ein geprüftes Produkt (Start und Verlauf): Name, darunter Datum und Hinweis, rechts das Urteilswort
/// in Großbuchstaben und Stufenfarbe (Wort zusätzlich zur Farbe, nie nur Farbe).
struct CheckLine: View {
    let check: Check
    let profile: DietProfile
    var showsDate = true

    private var status: CheckStatus { Rules.status(check, profile: profile) }
    private var waiting: Bool { check.askedMakerAt != nil && !check.makerAnswered }

    var body: some View {
        // Blindtest v2 Nr. 4: Name darf zweizeilig sein (nie abgeschnitten), Urteil als Pille in Zeile 2.
        VStack(alignment: .leading, spacing: 6) {
            Text(check.displayName).font(ZKStyle.text(17, weight: .semibold)).lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
                .foregroundStyle(ZKStyle.ink)
            HStack(spacing: 8) {
                StatusPill(status: status)
                let parts = [showsDate ? check.date.formatted(.dateTime.day().month(.abbreviated)) : nil,
                             waiting ? T("shelf.asked") : nil].compactMap { $0 }
                if !parts.isEmpty {
                    Text(parts.joined(separator: " · ")).font(ZKStyle.text(13)).foregroundStyle(ZKStyle.mute).lineLimit(1)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 10)
        .frame(minHeight: 44)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Abschnittstitel auf dem Start (15 pt halbfett statt grau-klein, Blindtest v2 Nr. 4).
struct SectionTitle: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View {
        // Blindtest v3 Nr. 4 (18.12.2026): eigenes Formelement – der Textmarker aus der Zutatenliste als Strich unter dem
        // unteren Drittel des Titels, wie mit dem Leuchtstift angestrichen. Wiederkehrend auf Start, Verlauf und Ergebnis.
        Text(text).font(ZKStyle.text(15, weight: .semibold)).foregroundStyle(ZKStyle.ink)
            .padding(.horizontal, 2)
            .background(alignment: .bottom) {
                Rectangle().fill(ZKStyle.marker).frame(height: 7).offset(y: -1).accessibilityHidden(true)
            }
            .padding(.bottom, 4)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Urteilswort in schmalen Großbuchstaben (statt Farbpunkt oder Kapsel).
struct VerdictWord: View {
    let text: String
    let color: Color
    var size: CGFloat = 13

    var body: some View {
        Text(text).font(ZKStyle.label(size))
            .foregroundStyle(color).multilineTextAlignment(.trailing)
    }
}

/// Urteil als kleine Pille: Symbol + Wort, 13 pt halbfett, Grund in Urteilsfarbe mit 12 % (Blindtest v2 Nr. 1).
struct StatusPill: View {
    let status: CheckStatus
    var body: some View {
        Label { Text(status.word).lineLimit(1) } icon: { Image(systemName: status.symbol) }
            .labelStyle(.titleAndIcon)
            .font(ZKStyle.text(13, weight: .semibold, relativeTo: .footnote))
            .foregroundStyle(status.color)
            .padding(.horizontal, 8).padding(.vertical, 3)
            .background(status.color.opacity(0.12), in: Capsule())
            .fixedSize()
            .accessibilityElement(children: .combine)
    }
}
