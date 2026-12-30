import SwiftUI
import SafariServices
import PhotoCore

/// Verkaufte Stücke bei eBay: Suche ist vorbelegt, Seite öffnet in der App (nur beendete, verkaufte Angebote).
/// Danach kann der Besitzer einen selbst nachgesehenen Wert eintragen, der die Schätzung ersetzt.
enum SoldItems {
    /// eBay-Seite des Landes, in dem der Nutzer ist (gleiches Land wie die Währung der Schätzung); sonst die internationale.
    static func host(region: String) -> String {
        let hosts = ["DE": "www.ebay.de", "AT": "www.ebay.at", "CH": "www.ebay.ch", "FR": "www.ebay.fr", "IT": "www.ebay.it",
                     "ES": "www.ebay.es", "NL": "www.ebay.nl", "BE": "www.ebay.be", "PL": "www.ebay.pl", "GB": "www.ebay.co.uk",
                     "IE": "www.ebay.ie", "CA": "www.ebay.ca", "AU": "www.ebay.com.au"]
        return hosts[region.uppercased()] ?? "www.ebay.com"
    }

    /// Suchwörter der Verkauft-Suche; sie stehen vor dem Öffnen auf dem Bildschirm.
    static func query(for analysis: AntiqueAnalysis) -> String {
        analysis.searchQuery.isEmpty ? analysis.object.title : analysis.searchQuery
    }

    static func url(for analysis: AntiqueAnalysis, region: String = AppLanguage.region) -> URL? {
        let query = Self.query(for: analysis)
        guard !query.isEmpty else { return nil }
        var parts = URLComponents(string: "https://\(host(region: region))/sch/i.html")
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

    /// Eingabe „1.250“, „1250,50“, „1,250.50“ oder „ 80 € “ in eine Zahl umwandeln (0 bei Unsinn). Nur ein letztes Trennzeichen mit
    /// ein oder zwei Ziffern dahinter ist ein Komma für Cent; alle anderen trennen Tausender.
    static func parse(_ text: String) -> Double {
        let cleaned = String(text.filter { $0.isASCII && $0.isNumber || $0 == "," || $0 == "." })
        guard let last = cleaned.lastIndex(where: { $0 == "," || $0 == "." }) else { return Double(cleaned) ?? 0 }
        let whole = cleaned[..<last].filter(\.isNumber)
        let rest = cleaned[cleaned.index(after: last)...]
        let isCents = rest.count == 1 || rest.count == 2
        return Double(isCents ? "\(whole).\(rest)" : "\(whole)\(rest)") ?? 0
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

/// Vor dem Öffnen: wonach eBay gefragt wird, und dass ein Angebotspreis noch kein Verkaufspreis ist.
struct SuchHinweis: View {
    let analysis: AntiqueAnalysis

    var body: some View {
        Text(T("sold.query", SoldItems.query(for: analysis)))
            .font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
            .frame(maxWidth: .infinity, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Verkaufte Stücke ansehen, ähnliche Bilder suchen und danach den selbst nachgesehenen Wert eintragen.
struct SoldItemsBox: View {
    let analysis: AntiqueAnalysis
    /// Selbst nachgesehener Wert (0 = keiner).
    @Binding var checkedValue: Double
    var onChange: () -> Void = {}
    /// `false` = kein Verweis auf Verkäufe (wenn vorher etwas mit einer Behörde zu klären ist).
    var zeigtVerkaeufe = true

    @State private var page: WebPage?
    /// Nur nach den verkauften Stücken nach dem eigenen Wert fragen, nicht nach der Bildersuche.
    @State private var askAfterClose = false
    @State private var showEntry = false
    @State private var entryText = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if zeigtVerkaeufe {
                VerkaufHinweis()
                Text(T("sold.lead")).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if zeigtVerkaeufe, let url = SoldItems.url(for: analysis) {
                InvLink(title: T("sold.button")) { askAfterClose = true; page = WebPage(url: url) }
                SuchHinweis(analysis: analysis)
            }
            if let similar = SoldItems.similarImagesURL(for: analysis) {
                InvLink(title: T("similar.button")) { askAfterClose = false; page = WebPage(url: similar) }
            }
            if checkedValue > 0 {
                StatusPunkt(text: T("sold.checked", Geld.format(checkedValue, currency: analysis.value.normalized.currency)), color: Inv.good)
                Text(T("sold.checked.hint")).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
                    .fixedSize(horizontal: false, vertical: true)
            }
            InvLink(title: checkedValue > 0 ? T("sold.change") : T("sold.enter")) { startEntry() }
        }
        .sheet(item: $page, onDismiss: {
            // Nach dem Nachsehen direkt fragen, was solche Stücke wirklich gebracht haben.
            if askAfterClose && checkedValue <= 0 { startEntry() }
            askAfterClose = false
        }) { page in
            SafariSheet(url: page.url).ignoresSafeArea()
        }
        .alert(T("sold.entry.title"), isPresented: $showEntry) {
            TextField(T("flea.bought.field"), text: $entryText).keyboardType(.decimalPad)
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
        entryText = checkedValue > 0 ? Money.plain(checkedValue) : ""
        showEntry = true
    }
}

/// Eigenen Wert eintragen, ändern oder löschen (0 = keiner); Beträge gelten in jeder Schreibweise.
private struct EigenerWert: ViewModifier {
    @Binding var offen: Bool
    let wert: Double
    let sichern: (Double) -> Void
    @State private var eingabe = ""

    func body(content: Content) -> some View {
        content
            .onChange(of: offen) { _, jetzt in if jetzt { eingabe = wert > 0 ? Money.plain(wert) : "" } }
            .alert(T("split.value.title"), isPresented: $offen) {
                TextField(T("flea.bought.field"), text: $eingabe).keyboardType(.decimalPad)
                Button(T("common.save")) {
                    let neu = SoldItems.parse(eingabe)
                    if neu > 0 { sichern(neu) }
                }
                if wert > 0 { Button(T("sold.entry.remove"), role: .destructive) { sichern(0) } }
                Button(T("common.cancel"), role: .cancel) {}
            } message: {
                Text(T("split.value.message"))
            }
    }
}

extension View {
    func eigenerWert(isPresented: Binding<Bool>, wert: Double, sichern: @escaping (Double) -> Void) -> some View {
        modifier(EigenerWert(offen: isPresented, wert: wert, sichern: sichern))
    }
}

/// Vorschau des Textes; oben umschaltbar zwischen Anfrage ans Auktionshaus und Anzeigentext.
struct NextStepPreview: View {
    @Environment(\.dismiss) private var dismiss
    let analysis: AntiqueAnalysis
    let ownerFacts: String
    let klaerung: [Klaerung]
    @State var inquiry: Bool

    init(analysis: AntiqueAnalysis, ownerFacts: String, klaerung: [Klaerung], inquiry: Bool) {
        self.analysis = analysis
        self.ownerFacts = ownerFacts
        self.klaerung = klaerung
        self._inquiry = State(initialValue: inquiry || UserDefaults.standard.bool(forKey: "shotInquiry"))
    }

    private var text: String {
        inquiry ? Valuation.auctionInquiry(for: analysis, ownerFacts: ownerFacts, klaerung: klaerung)
                : Valuation.listingText(for: analysis, ownerFacts: ownerFacts, klaerung: klaerung)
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
                    VerkaufHinweis()
                    Text(inquiry ? T("inquiry.hint") : T("listing.hint"))
                        .font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(text)
                        .font(InvFont.text(17)).foregroundStyle(Inv.ink)
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(20)
            }
            .safeAreaInset(edge: .bottom) {
                KnopfLeiste {
                    ShareLink(item: text, subject: Text(inquiry ? T("inquiry.subject", analysis.object.title) : analysis.object.title)) {
                        Text(T("next.send"))
                    }
                    .buttonStyle(.haupt)
                }
            }
            .background(Inv.paper.ignoresSafeArea())
            .solidHeader()
            .navigationTitle(T("next.heading"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } }
            }
        }
    }
}

/// Fester Kopfbereich: Unter der oberen Leiste schimmert kein Inhalt durch. Ab iOS 26 blendet die Leiste
/// Inhalte nur weich aus; die harte Kante deckt sie ganz ab. Davor reicht `toolbarBackground(.visible)`.
struct SolidHeader: ViewModifier {
    @ViewBuilder
    func body(content: Content) -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            content.toolbarBackground(Inv.paper, for: .navigationBar).toolbarBackground(.visible, for: .navigationBar).scrollEdgeEffectStyle(.hard, for: .top)
        } else {
            content.toolbarBackground(Inv.paper, for: .navigationBar).toolbarBackground(.visible, for: .navigationBar)
        }
        #else
        content.toolbarBackground(Inv.paper, for: .navigationBar).toolbarBackground(.visible, for: .navigationBar)
        #endif
    }
}

extension View {
    func solidHeader() -> some View { modifier(SolidHeader()) }
}
