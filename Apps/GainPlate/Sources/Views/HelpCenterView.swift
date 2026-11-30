import SwiftUI
import PhotoCore

/// „Hilfe und Kontakt“ im Profil: oben die Karte der App (welcher Reiter wofür, roter Faden), darunter durchsuchbare
/// Artikel, Kontakt und „Einführung erneut zeigen“. Alles ohne Netz; nur der Support-Link öffnet eine Webseite.
struct HelpCenterView: View {
    @Environment(\.theme) private var theme
    @Environment(\.openURL) private var openURL
    @State private var query = ""
    @State private var tipsReset = false

    var body: some View {
        let results = HelpCenter.search(query)
        List {
            if query.isEmpty {
                Section {
                    AppMapView()
                } header: {
                    Text(T("help3.mapSection"))
                } footer: {
                    Text(T("help3.mapSection.footer"))
                }
            }
            Section {
                if results.isEmpty {
                    Text(T("help3.noResults"))
                        .foregroundStyle(.secondary)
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
                                        .foregroundStyle(.secondary)
                                        .lineLimit(2)
                                }
                            } icon: {
                                Image(systemName: article.symbol)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            } header: {
                Text(T("help3.articles"))
            }
            if query.isEmpty {
                contactSection
                Section {
                    Button {
                        HelpTips.reset()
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
        .navigationTitle(T("help3.title"))
        .navigationBarTitleDisplayMode(.inline)
    }

    /// Wunsch und Fehler per E-Mail; ohne hinterlegte Adresse ausgegraut mit ehrlichem Hinweis.
    private var contactSection: some View {
        let wish = HelpCenter.mailURL(.wish)
        let bug = HelpCenter.mailURL(.bug)
        return Section {
            Button {
                if let wish { openURL(wish) }
            } label: {
                Label(T("help3.wish"), systemImage: "lightbulb.max")
            }
            .disabled(wish == nil)
            Button {
                if let bug { openURL(bug) }
            } label: {
                Label(T("help3.bug"), systemImage: "ladybug")
            }
            .disabled(bug == nil)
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
                    .foregroundStyle(.secondary)
            } header: {
                Text(T("help3.whereHeader"))
            }
        }
        .navigationTitle(article.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Karte der App: die vier Reiter von links nach rechts, je eine Zeile wozu, mit Verbindung dazwischen.
struct AppMapView: View {
    @Environment(\.theme) private var theme

    private let stops: [(symbol: String, title: String, purpose: String)] = [
        ("house", T("tab.today"), T("help3.map.today")),
        ("book.closed", T("tab.diary"), T("help3.map.diary")),
        ("chart.line.uptrend.xyaxis", T("tab.progress"), T("help3.map.progress")),
        ("person.crop.circle", T("tab.profile"), T("help3.map.profile"))
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(stops.enumerated()), id: \.offset) { index, stop in
                HStack(alignment: .top, spacing: 12) {
                    VStack(spacing: 0) {
                        Image(systemName: stop.symbol)
                            .font(.body.weight(.medium))
                            .foregroundStyle(index == 0 ? AnyShapeStyle(theme.accent) : AnyShapeStyle(Color.primary))
                            .frame(width: 32, height: 32)
                            .background(Circle().fill(Color.secondary.opacity(0.12)))
                        if index < stops.count - 1 {
                            Rectangle()
                                .fill(Color.secondary.opacity(0.3))
                                .frame(width: 1.5, height: 22)
                        }
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(stop.title).font(.subheadline.weight(.semibold))
                        Text(stop.purpose)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.top, 5)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .padding(.vertical, 6)
    }
}
