import SwiftUI
import SafariServices
import PhotoCore

/// Verkaufte Stücke bei eBay: Suche ist vorbelegt, Seite öffnet in der App (nur beendete, verkaufte Angebote).
/// Danach kann der Besitzer einen selbst nachgesehenen Wert eintragen, der die Schätzung ersetzt.
enum SoldItems {
    static func url(for analysis: AntiqueAnalysis) -> URL? {
        let query = analysis.searchQuery.isEmpty ? analysis.object.title : analysis.searchQuery
        var parts = URLComponents(string: "https://www.ebay.de/sch/i.html")
        parts?.queryItems = [URLQueryItem(name: "_nkw", value: query),
                             URLQueryItem(name: "LH_Sold", value: "1"),
                             URLQueryItem(name: "LH_Complete", value: "1")]
        return parts?.url
    }

    /// Eingabe „1.250“, „1250,50“ oder „ 80 € “ in eine Zahl umwandeln (0 bei Unsinn).
    static func parse(_ text: String) -> Double {
        let cleaned = text.filter { $0.isNumber || $0 == "," || $0 == "." }
        let normalized: String
        if cleaned.contains(",") {
            normalized = cleaned.replacingOccurrences(of: ".", with: "").replacingOccurrences(of: ",", with: ".")
        } else if cleaned.filter({ $0 == "." }).count == 1, let dot = cleaned.firstIndex(of: "."),
                  cleaned.distance(from: dot, to: cleaned.endIndex) == 4 {
            normalized = cleaned.replacingOccurrences(of: ".", with: "")
        } else {
            normalized = cleaned
        }
        return max(Double(normalized) ?? 0, 0)
    }
}

/// Webseite in der App (Zurück führt direkt ins Ergebnis).
struct SafariSheet: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> SFSafariViewController {
        SFSafariViewController(url: url)
    }

    func updateUIViewController(_ controller: SFSafariViewController, context: Context) {}
}

/// Adresse als Eintrag für `.sheet(item:)`.
struct WebPage: Identifiable {
    let url: URL
    var id: String { url.absoluteString }
}

/// Knopf „Verkaufte Stücke ansehen“ plus Eintrag „selbst nachgesehen“.
struct SoldItemsBox: View {
    @Environment(\.theme) private var theme
    let analysis: AntiqueAnalysis
    /// Selbst nachgesehener Wert (0 = keiner).
    @Binding var checkedValue: Double
    var onChange: () -> Void = {}

    @State private var page: WebPage?
    @State private var showEntry = false
    @State private var entryText = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let url = SoldItems.url(for: analysis) {
                Button { page = WebPage(url: url) } label: {
                    Label(T("sold.button"), systemImage: "tag.fill")
                }
                .buttonStyle(.secondary)
            }
            if checkedValue > 0 {
                HStack(alignment: .firstTextBaseline) {
                    Label(T("sold.checked", Money.format(checkedValue, currency: analysis.value.normalized.currency)),
                          systemImage: "checkmark.circle.fill")
                        .font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.green)
                    Spacer()
                    Button(T("sold.change")) { startEntry() }
                        .font(theme.font(.subheadline, weight: .semibold))
                }
                Text(T("sold.checked.hint")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            } else {
                Button { startEntry() } label: {
                    Label(T("sold.enter"), systemImage: "square.and.pencil")
                        .font(theme.font(.subheadline, weight: .semibold))
                }
                .buttonStyle(.plain)
                .foregroundStyle(theme.accent)
            }
        }
        .sheet(item: $page, onDismiss: {
            // Nach dem Nachsehen direkt fragen, was solche Stücke wirklich gebracht haben.
            if checkedValue <= 0 { startEntry() }
        }) { page in
            SafariSheet(url: page.url).ignoresSafeArea()
        }
        .alert(T("sold.entry.title"), isPresented: $showEntry) {
            TextField(T("sold.entry.field"), text: $entryText).keyboardType(.decimalPad)
            Button(T("common.save")) {
                checkedValue = SoldItems.parse(entryText)
                onChange()
            }
            if checkedValue > 0 {
                Button(T("sold.entry.remove"), role: .destructive) {
                    checkedValue = 0
                    onChange()
                }
            }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("sold.entry.message"))
        }
    }

    private func startEntry() {
        entryText = checkedValue > 0 ? String(Int(checkedValue.rounded())) : ""
        showEntry = true
    }
}

/// Nächster Schritt nach dem Wert: fertige Anfrage an ein Auktionshaus oder ein Anzeigentext.
struct NextStepShare: View {
    @Environment(\.theme) private var theme
    let analysis: AntiqueAnalysis
    var ownerFacts: String = ""

    var body: some View {
        let inquiry = Valuation.appraisalAdvised(analysis)
        VStack(alignment: .leading, spacing: 8) {
            CatalogHeading(T("next.heading"))
            ShareLink(item: inquiry ? Valuation.auctionInquiry(for: analysis, ownerFacts: ownerFacts)
                                    : Valuation.listingText(for: analysis, ownerFacts: ownerFacts),
                      subject: Text(inquiry ? T("inquiry.subject", analysis.object.title) : analysis.object.title)) {
                Label(inquiry ? T("inquiry.button") : T("listing.button"),
                      systemImage: inquiry ? "envelope.fill" : "text.badge.plus")
            }
            .buttonStyle(.secondary)
            Text(inquiry ? T("inquiry.hint") : T("listing.hint"))
                .font(theme.font(.footnote)).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Hauptknopf oder Nebenknopf, je nachdem, welcher Schritt jetzt dran ist (genau ein Hauptschritt).
struct MainButton: ViewModifier {
    let isMain: Bool

    @ViewBuilder
    func body(content: Content) -> some View {
        if isMain { content.buttonStyle(.primary) } else { content.buttonStyle(.secondary) }
    }
}

/// Fester Kopfbereich: Unter der oberen Leiste schimmert kein Inhalt durch. Ab iOS 26 blendet die Leiste
/// Inhalte nur weich aus; die harte Kante deckt sie ganz ab. Davor reicht `toolbarBackground(.visible)`.
struct SolidHeader: ViewModifier {
    @ViewBuilder
    func body(content: Content) -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            content.toolbarBackground(.visible, for: .navigationBar).scrollEdgeEffectStyle(.hard, for: .top)
        } else {
            content.toolbarBackground(.visible, for: .navigationBar)
        }
        #else
        content.toolbarBackground(.visible, for: .navigationBar)
        #endif
    }
}

extension View {
    func solidHeader() -> some View { modifier(SolidHeader()) }
}
