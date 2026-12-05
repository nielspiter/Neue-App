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

    /// Bildersuche mit demselben Suchbegriff (nur Text, kein Foto wird gesendet).
    static func similarImagesURL(for analysis: AntiqueAnalysis) -> URL? {
        let query = analysis.searchQuery.isEmpty ? analysis.object.title : analysis.searchQuery
        var parts = URLComponents(string: "https://www.google.com/search")
        parts?.queryItems = [URLQueryItem(name: "q", value: query), URLQueryItem(name: "tbm", value: "isch")]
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
    /// Nur nach den verkauften Stücken nach dem eigenen Wert fragen, nicht nach der Bildersuche.
    @State private var askAfterClose = false
    @State private var showEntry = false
    @State private var entryText = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let url = SoldItems.url(for: analysis) {
                Button { askAfterClose = true; page = WebPage(url: url) } label: {
                    Label(T("sold.button"), systemImage: "tag.fill")
                }
                .buttonStyle(.secondary)
            }
            if let similar = SoldItems.similarImagesURL(for: analysis) {
                Button { askAfterClose = false; page = WebPage(url: similar) } label: {
                    Label(T("similar.button"), systemImage: "photo.on.rectangle.angled")
                        .font(theme.font(.subheadline, weight: .semibold))
                }
                .buttonStyle(.plain)
                .foregroundStyle(theme.accent)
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
            if askAfterClose && checkedValue <= 0 { startEntry() }
            askAfterClose = false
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

/// Nächster Schritt nach dem Wert: fertige Anfrage an ein Auktionshaus oder ein Anzeigentext,
/// erst als Vorschau zum Lesen, dann senden oder kopieren.
struct NextStepShare: View {
    @Environment(\.theme) private var theme
    let analysis: AntiqueAnalysis
    var ownerFacts: String = ""
    @State private var showPreview = false

    private var inquiryFirst: Bool { Valuation.appraisalAdvised(analysis) }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            CatalogHeading(T("next.heading"))
            Button { showPreview = true } label: {
                Label(inquiryFirst ? T("inquiry.button") : T("listing.button"),
                      systemImage: inquiryFirst ? "envelope.fill" : "text.badge.plus")
            }
            .buttonStyle(.secondary)
            Text(inquiryFirst ? T("inquiry.hint") : T("listing.hint"))
                .font(theme.font(.footnote)).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .sheet(isPresented: $showPreview) {
            NextStepPreview(analysis: analysis, ownerFacts: ownerFacts, inquiry: inquiryFirst)
        }
        .onAppear {
            // Nur für automatische Bildschirmfotos: `-shotInquiry YES` zeigt die Anfrage ans Auktionshaus.
            if UserDefaults.standard.bool(forKey: "shotInquiry") {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { showPreview = true }
            }
        }
    }
}

/// Vorschau des Textes; oben umschaltbar zwischen Anfrage ans Auktionshaus und Anzeigentext.
struct NextStepPreview: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    let analysis: AntiqueAnalysis
    let ownerFacts: String
    @State var inquiry: Bool

    init(analysis: AntiqueAnalysis, ownerFacts: String, inquiry: Bool) {
        self.analysis = analysis
        self.ownerFacts = ownerFacts
        self._inquiry = State(initialValue: inquiry || UserDefaults.standard.bool(forKey: "shotInquiry"))
    }

    private var text: String {
        inquiry ? Valuation.auctionInquiry(for: analysis, ownerFacts: ownerFacts)
                : Valuation.listingText(for: analysis, ownerFacts: ownerFacts)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Picker("", selection: $inquiry) {
                        Text(T("next.tab.inquiry")).tag(true)
                        Text(T("next.tab.listing")).tag(false)
                    }
                    .pickerStyle(.segmented)
                    Text(inquiry ? T("inquiry.hint") : T("listing.hint"))
                        .font(theme.font(.footnote)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Card {
                        Text(text)
                            .font(theme.font(.body))
                            .textSelection(.enabled)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(20)
            }
            .safeAreaInset(edge: .bottom) {
                ShareLink(item: text, subject: Text(inquiry ? T("inquiry.subject", analysis.object.title) : analysis.object.title)) {
                    Label(T("next.send"), systemImage: "square.and.arrow.up")
                }
                .buttonStyle(.primary)
                .padding(.horizontal, 20).padding(.vertical, 10)
                .background(.bar)
            }
            .screenBackground()
            .solidHeader()
            .navigationTitle(T("next.heading"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } }
            }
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
