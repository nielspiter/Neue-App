import SwiftUI
import PhotoCore

/// „Hilfe und Kontakt“ im Profil: oben die Karte der App (welcher Reiter wofür, roter Faden), darunter durchsuchbare
/// Artikel, Kontakt und „Einführung erneut zeigen“. Alles ohne Netz; nur der Support-Link öffnet eine Webseite.
struct HelpCenterView: View {
    @Environment(\.theme) private var theme
    @Environment(\.openURL) private var openURL
    @Environment(PlanStore.self) private var planStore
    @State private var query = ""
    @State private var tipsReset = false

    var body: some View {
        // Paket P8: Artikel für alle drei Ziele; Abnehmen und Schutzfall regelt `P8Help.isVisible`.
        let results = HelpCenter.search(query, plan: planStore.plan)
        List {
            // D61 (Leitbild Nr. 44): Themen-Knöpfe füllen die Suche mit einem Stichwort.
            if query.isEmpty && NewSurface.isOn {
                Section {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(HelpTopics.all, id: \.word) { topic in
                                Button {
                                    query = topic.word
                                } label: {
                                    Label(topic.title, systemImage: topic.symbol)
                                        .font(.subheadline)
                                }
                                .buttonStyle(.bordered)
                            }
                        }
                    }
                } header: {
                    Text(T("ns.help.topics"))
                }
            }
            // GP-0048 (D218, Nr. 44): häufige Fragen aufklappbar; Antwort = vorhandener Artikel.
            let faq = query.isEmpty ? HelpFAQ.items(plan: planStore.plan) : []
            if !faq.isEmpty {
                Section {
                    ForEach(faq) { item in
                        DisclosureGroup {
                            Text(item.answer)
                                .font(.body)
                                .fixedSize(horizontal: false, vertical: true)
                            NavigationLink {
                                HelpArticleView(article: item.article)
                            } label: {
                                Text(T("gp48.faq.open"))
                            }
                            .frame(minHeight: 44)
                        } label: {
                            Text(item.question)
                                .fixedSize(horizontal: false, vertical: true)
                                .frame(minHeight: 44, alignment: .leading)
                        }
                    }
                } header: {
                    Text(T("gp48.faq.header"))
                }
            }
            // GP-0134 (Nr. 43): „So rechnet GainPlate“, nur Stufe 2.
            if query.isEmpty && Z2Science.isOn() {
                Section {
                    NavigationLink {
                        Z2SciencePage()
                    } label: {
                        Label(T("z2.science.row"), systemImage: "function")
                            .frame(minHeight: 44, alignment: .leading)
                    }
                    .accessibilityHint(T("z2.science.row.hint"))
                }
            }
            if query.isEmpty {
                Section {
                    AppMapView()
                } header: {
                    Text(T("help3.mapSection"))
                } footer: {
                    Text(NewSurface.isOn ? T("ns.help3.mapSection.footer") : T("help3.mapSection.footer"))
                }
                BasicsHelpSection()
            }
            Section {
                if results.isEmpty {
                    Text(T("help3.noResults"))
                        .foregroundStyle(Color.surfaceSecondary)
                } else {
                    ForEach(results) { article in
                        NavigationLink {
                            HelpArticleView(article: article)
                        } label: {
                            Label {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(article.title)
                                    Text(article.whereToFind)
                                        .font(.footnote)
                                        .foregroundStyle(Color.surfaceSecondary)
                                        .lineLimit(2)
                                }
                            } icon: {
                                Image(systemName: article.symbol)
                                    .foregroundStyle(Color.surfaceSecondary)
                            }
                        }
                    }
                }
            } header: {
                Text(T("help3.articles"))
            }
            if query.isEmpty {
                contactSection
                feedbackSection
                Section {
                    Button {
                        HelpTips.reset()
                        // D82: auf der neuen Oberfläche auch die Foto-Kurzanleitung und die Strichcode-Einweisung.
                        if NewSurface.isOn { NewSurfacePrefs.resetIntros() }
                        Haptics.success()
                        withAnimation { tipsReset = true }
                    } label: {
                        Label(T("help3.tips.reset"), systemImage: "lightbulb")
                    }
                } footer: {
                    Text(tipsReset ? T("help3.tips.done") : T("help3.tips.footer"))
                }
            }
        }
        .searchable(text: $query, prompt: T("help3.search"))
        .onAppear {
            // Nur Bildschirmfotos (`-p8HelpQuery Eiweiß`): Suche schon ausgefüllt.
            if query.isEmpty, let shot = P8Start.helpQueryShot { query = shot }
        }
        .surfaceFormBackground()
        .navigationTitle(T("help3.title"))
        .navigationBarTitleDisplayMode(.inline)
    }

    /// Rückmeldungen zu Foto-Schätzungen selbst teilen (Weg A, Fragebogen 3): nur die Zusammenfassung ohne Gerichte und
    /// Fotos, der Nutzer wählt selbst, wohin. Ohne Rückmeldung bleibt die Zeile weg.
    @ViewBuilder
    private var feedbackSection: some View {
        let entries = EstimateFeedback.load()
        if !entries.isEmpty {
            Section {
                ShareLink(item: EstimateFeedback.summary(entries)) {
                    Label(T("fb.share"), systemImage: "square.and.arrow.up")
                }
            } footer: {
                Text(T("fb.share.footer", String(entries.count)))
            }
        }
    }

    /// Wunsch und Fehler per E-Mail; ohne hinterlegte Adresse ausgegraut mit ehrlichem Hinweis.
    private var contactSection: some View {
        let wish = HelpCenter.mailURL(.wish)
        let bug = HelpCenter.mailURL(.bug)
        let suggest = FeatureSuggestion.isVisible() ? FeatureSuggestion.mailURL() : nil
        return Section {
            // Stufe 2 mit Adresse: „Wunsch schicken“ ersetzt die gleichartige Zeile „Wunsch senden“ (D270).
            if suggest == nil {
                Button {
                    if let wish { openURL(wish) }
                } label: {
                    Label(T("help3.wish"), systemImage: "lightbulb.max")
                }
                .disabled(wish == nil)
            }
            Button {
                if let bug { openURL(bug) }
            } label: {
                Label(T("help3.bug"), systemImage: "ladybug")
            }
            .disabled(bug == nil)
            // GP-0041 (D212): nur Stufe 2 und nur mit hinterlegter Adresse; ohne Adresse bleibt die Zeile weg.
            if let suggest {
                Button {
                    openURL(suggest)
                } label: {
                    Label(T("gp41.suggest"), systemImage: "lightbulb")
                }
                .accessibilityHint(T("gp41.suggest.footer"))
            }
            if let support = Recipe.config.legal.support {
                Link(destination: support) {
                    Label(T("help3.supportPage"), systemImage: "safari")
                }
            }
        } header: {
            Text(T("help3.contact"))
        } footer: {
            Text(wish == nil ? T("help3.contact.pending") : T("help3.contact.footer"))
        }
    }
}

/// Ein Artikel: Text, und wo man das in der App findet.
struct HelpArticleView: View {
    let article: HelpCenter.Article

    var body: some View {
        List {
            Section {
                Text(article.body)
                    .font(.body)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, 4)
            }
            Section {
                Label(article.whereToFind, systemImage: "arrow.turn.down.right")
                    .font(.subheadline)
                    .foregroundStyle(Color.surfaceSecondary)
            } header: {
                Text(T("help3.whereHeader"))
            }
        }
        .surfaceFormBackground()
        .navigationTitle(article.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Karte der App: die fünf Reiter von links nach rechts, je eine Zeile wozu, darunter die Bereiche mit Einstellungen.
/// Liest denselben Routenvertrag wie die Einstellungssuche (`SettingsIndex`, `FunctionRoute`); was der Schutz verbirgt,
/// steht auch hier nicht.
struct AppMapView: View {
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore

    private func areaLine(_ tab: SettingsIndex.Tab, _ audience: SettingsAudience) -> String? {
        let names: [String] = SettingsIndex.areas(of: tab)
            .filter { !SettingsIndex.routes(in: $0, for: audience).isEmpty }
            .map(\.title)
        return names.isEmpty ? nil : T("plan3.map.areas", names.joined(separator: ", "))
    }

    /// D166: Zweck-Zeilen der neuen Oberfläche (ohne Einblicke, Profil statt Plan).
    private func purpose(_ tab: SettingsIndex.Tab) -> String {
        guard NewSurface.isOn else { return tab.purpose }
        switch tab {
        case .plan: return T("ns.help3.map.profile")
        case .progress: return T("ns.help3.map.progress")
        default: return tab.purpose
        }
    }

    var body: some View {
        let audience: SettingsAudience = SettingsAudience.current(plan: planStore.plan)
        // D160: Die neue Oberfläche hat nur Heute, Foto, Fortschritt und Profil.
        let tabs: [SettingsIndex.Tab] = NewSurface.isOn
            ? [.today, .photo, .progress, .plan]
            : SettingsIndex.Tab.allCases
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(tabs.enumerated()), id: \.offset) { index, tab in
                HStack(alignment: .top, spacing: 12) {
                    VStack(spacing: 0) {
                        Image(systemName: NewSurface.isOn && tab == .plan ? "person.crop.circle" : tab.symbol)
                            .font(.body.weight(.medium))
                            .foregroundStyle(tab == .photo ? AnyShapeStyle(theme.accent) : AnyShapeStyle(Color.primary))
                            .frame(width: 32, height: 32)
                            .background(Circle().fill(Color.secondary.opacity(0.12)))
                        if index < tabs.count - 1 {
                            Rectangle()
                                .fill(Color.secondary.opacity(0.3))
                                .frame(width: 1.5, height: 22)
                        }
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(NewSurface.isOn && tab == .plan ? T("ns.tab.profile") : tab.title)
                            .font(.subheadline.weight(.semibold))
                        Text(purpose(tab))
                            .font(.footnote)
                            .foregroundStyle(Color.surfaceSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                        if !NewSurface.isOn, let line = areaLine(tab, audience) { // D168: Profil hat eigene Zeilen
                            Text(line)
                                .font(.caption)
                                .foregroundStyle(Color.surfaceSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .padding(.top, 5)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .padding(.vertical, 6)
    }
}

/// D61: Themen im Hilfe-Zentrum; das Stichwort geht in die vorhandene Suche.
enum HelpTopics {
    struct Topic {
        let title: String
        let word: String
        let symbol: String
    }

    static var all: [Topic] {
        [Topic(title: T("ns.help.topic.log"), word: T("ns.help.topic.log.q"), symbol: "plus.circle"),
         Topic(title: T("ns.help.topic.goals"), word: T("ns.help.topic.goals.q"), symbol: "scope"),
         Topic(title: T("ns.help.topic.sub"), word: T("ns.help.topic.sub.q"), symbol: "creditcard"),
         Topic(title: T("ns.help.topic.data"), word: T("ns.help.topic.data.q"), symbol: "tray.and.arrow.up")]
    }
}
