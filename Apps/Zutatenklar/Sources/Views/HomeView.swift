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
            Text(T("home.title")).font(ZKStyle.head(34)).textCase(.uppercase)
                .foregroundStyle(ZKStyle.ink).accessibilityAddTraits(.isHeader)
            Text(T("home.subtitle")).font(ZKStyle.text(13)).textCase(.uppercase).tracking(0.6)
                .foregroundStyle(ZKStyle.mute)
        }
    }

    // MARK: Etikett-Rahmen = Kamera-Knopf (Markenzeichen 1)

    private var labelFrame: some View {
        Button(action: onScan) {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("home.frame.label")).font(ZKStyle.head(22)).textCase(.uppercase)
                ZStack {
                    Rectangle()
                        .strokeBorder(style: StrokeStyle(lineWidth: 2, dash: [7, 5]))
                        .foregroundStyle(ZKStyle.mute)
                    HStack(spacing: 10) {
                        Image(systemName: "text.viewfinder").font(.system(size: 26, weight: .regular))
                        Text(T("home.frame.tap")).font(ZKStyle.text(19, weight: .bold)).multilineTextAlignment(.leading)
                    }
                    .padding(.horizontal, 16)
                }
                .frame(minHeight: 150)
                Text(T("home.frame.hint")).font(ZKStyle.text(14))
                if !core.purchases.hasAccess {
                    Text(core.gate.freeScansLeft == 1 ? T("home.free.one") : T("home.free", core.gate.freeScansLeft))
                        .font(ZKStyle.text(13, weight: .semibold)).foregroundStyle(ZKStyle.mute)
                }
            }
            .foregroundStyle(ZKStyle.ink)
            .padding(.horizontal, 14)
            .padding(.top, 12)
            .padding(.bottom, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(ZKStyle.paper)
            .overlay(Rectangle().strokeBorder(ZKStyle.ink, lineWidth: ZKStyle.ruleMedium))
            .overlay(alignment: .top) { ZKRule(weight: ZKStyle.ruleHeavy) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("scan.button"))
        .accessibilityHint(T("home.scan.sub"))
    }

    // MARK: Prüfstreifen „Geprüft für“ (Markenzeichen 2)

    private var checkedForStrip: some View {
        Button(action: onShowProfile) {
            HStack(spacing: 0) {
                Text(T("home.checkedfor")).font(ZKStyle.label(11)).tracking(1.2).textCase(.uppercase)
                    .foregroundStyle(ZKStyle.onInk)
                    .padding(.horizontal, 10)
                    .frame(maxHeight: .infinity)
                    .background(ZKStyle.ink)
                Text(profile.diets.map(\.title).joined(separator: " · "))
                    .font(ZKStyle.text(16, weight: .bold)).lineLimit(2).minimumScaleFactor(0.8)
                    .padding(.horizontal, 10)
                Spacer(minLength: 6)
                Text(profile.strictness.title + " ›").font(ZKStyle.text(14)).lineLimit(1)
                    .padding(.trailing, 10)
            }
            .foregroundStyle(ZKStyle.ink)
            .frame(minHeight: 44)
            .fixedSize(horizontal: false, vertical: true)
            .overlay(Rectangle().strokeBorder(ZKStyle.ink, lineWidth: ZKStyle.ruleMedium))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("home.profile.hint"))
    }

    // MARK: Offene Herstellerfragen

    private var questions: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZKRule(weight: ZKStyle.ruleMedium)
            ZKLabel(openQuestions.count == 1 ? T("home.questions.one") : T("home.questions", openQuestions.count))
                .padding(.vertical, 8)
            ForEach(openQuestions.prefix(3)) { check in
                Button { opened = check } label: {
                    HStack(alignment: .firstTextBaseline) {
                        Text(check.displayName).font(ZKStyle.text(16, weight: .semibold)).lineLimit(1)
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
                ZKRule(weight: ZKStyle.ruleHair)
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
                        Text(T(step.0)).font(ZKStyle.text(16, weight: .bold))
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
            ZKRule(weight: ZKStyle.ruleMedium)
            ZKLabel(T("home.recent")).padding(.vertical, 8)
            ForEach(checks.prefix(4)) { check in
                Button { opened = check } label: { CheckLine(check: check, profile: profile) }
                    .buttonStyle(.plain)
                ZKRule(weight: ZKStyle.ruleHair)
            }
            Button(action: onShowShelf) {
                Text(T("home.all") + " ›").font(ZKStyle.text(15, weight: .semibold)).underline()
                    .foregroundStyle(ZKStyle.ink).frame(minHeight: 44)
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
                    .overlay(Rectangle().strokeBorder(ZKStyle.ink, lineWidth: ZKStyle.ruleHair))
                Button(action: submitLookup) {
                    Text(T("home.lookup.go")).font(ZKStyle.label(13)).tracking(1.0).textCase(.uppercase)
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
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(check.displayName).font(ZKStyle.text(17, weight: .semibold)).lineLimit(1)
                    .foregroundStyle(ZKStyle.ink)
                let parts = [showsDate ? check.date.formatted(.dateTime.day().month()) : nil,
                             waiting ? T("shelf.asked") : nil].compactMap { $0 }
                if !parts.isEmpty {
                    Text(parts.joined(separator: " · ")).font(ZKStyle.text(13)).foregroundStyle(ZKStyle.mute)
                }
            }
            Spacer(minLength: 8)
            VerdictWord(text: status.word, color: status.color)
        }
        .padding(.vertical, 10)
        .frame(minHeight: 44)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Urteilswort in schmalen Großbuchstaben (statt Farbpunkt oder Kapsel).
struct VerdictWord: View {
    let text: String
    let color: Color
    var size: CGFloat = 13

    var body: some View {
        Text(text).font(ZKStyle.label(size)).tracking(0.8).textCase(.uppercase)
            .foregroundStyle(color).multilineTextAlignment(.trailing)
    }
}
