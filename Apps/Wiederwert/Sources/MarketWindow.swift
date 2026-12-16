import SwiftUI
import WebKit
import PhotoCore

/// WW-0083 (Inhaber 14.12.2026 nach dem Test von Fassung 147 mit willhaben: „dass man sich erstmal wirksam verbinden lassen
/// kann … und dass dann alle Informationen zur Angebotserstellung dann auch übergeben werden“; Masterplan E2: Anmelden im
/// App-Fenster auf eigene Verantwortung, wie Clasify).
/// Ein Fenster der Börse in der App: Der Nutzer meldet sich dort selbst auf der echten Seite der Börse an (Wiederwert sieht und
/// speichert kein Passwort; die Anmeldung bleibt wie im Browser in diesem Fenster erhalten). Auf „Formular ausfüllen“ trägt
/// Wiederwert Titel, Beschreibung, Preis und Fotos in die Seite „Anzeige aufgeben“ ein. Abschicken tut der Nutzer selbst
/// (E5: veröffentlicht nur auf Tipp). Kein Schutz der Börse wird umgangen (E10). Erst nur in TestFlight, bis der Gerätetest
/// je Börse es belegt.
enum MarketWindow {
    /// Nur in Test-Fassungen (wie die Seite „Vorschau“; App Store aus), bis der Gerätetest es belegt.
    static var available: Bool { PreviewPage.isAvailable }

    static func supports(_ id: Boerse.ID) -> Bool { startURL(id) != nil }

    /// Seite „Anzeige aufgeben“ der Börse; ohne Anmeldung leitet die Börse selbst zur Anmeldung weiter.
    static func startURL(_ id: Boerse.ID) -> URL? {
        switch id {
        case .willhaben: return URL(string: "https://www.willhaben.at/iad/anzeigenaufgabe")
        case .kleinanzeigen: return URL(string: "https://www.kleinanzeigen.de/p-anzeige-aufgeben-schritt2.html")
        default: return nil
        }
    }

    /// Was in das Formular kommt (nur auf Tipp des Nutzers, nur an die Seite der Börse in diesem Fenster).
    struct Payload: Encodable, Equatable {
        var title: String
        var description: String
        /// Nur Ziffern und Komma/Punkt, z. B. "28" oder "12,50"; leer = kein Preis.
        var price: String
        /// JPEG, Base64.
        var photos: [String]
        /// Feste Feld-Kennungen der Börse (Feld → HTML-id); leer = nur Suche nach Beschriftung.
        var ids: [String: String] = [:]
    }

    /// Feste Feld-Kennungen je Börse. Kleinanzeigen: aus dem offenen Projekt „kleinanzeigen-bot“
    /// (github.com/Second-Hand-Friends/kleinanzeigen-bot, publishing_form.py, gelesen 16.12.2026). willhaben: noch unbekannt
    /// (nach dem Gerätetest des Inhabers eintragen).
    static func fieldIDs(_ id: Boerse.ID) -> [String: String] {
        switch id {
        case .kleinanzeigen: return ["title": "ad-title", "description": "ad-description", "price": "ad-price-amount"]
        default: return [:]
        }
    }

    /// Höchstens so viele Fotos (Speicher im Fenster).
    static let maxPhotos = 6

    static func payload(steps: [BoerseStep], photos: [Data], boerse: Boerse.ID? = nil) -> Payload {
        func value(_ field: BoerseField) -> String { steps.first(where: { $0.field == field })?.value ?? "" }
        return Payload(title: value(.title), description: value(.description), price: priceDigits(value(.price)),
                       photos: photos.prefix(maxPhotos).map { $0.base64EncodedString() },
                       ids: boerse.map(fieldIDs) ?? [:])
    }

    /// "28 €" → "28", "12,50 €" → "12,50"; ohne Ziffer leer.
    static func priceDigits(_ text: String) -> String {
        let kept = String(text.filter { "0123456789,.".contains($0) })
        let trimmed = kept.trimmingCharacters(in: CharacterSet(charactersIn: ",."))
        return trimmed.contains(where: \.isNumber) ? trimmed : ""
    }

    /// Ausfüll-Skript für die Seite. Sucht Felder an Name, Kennung, Platzhalter und Beschriftung (DE/EN), setzt Werte so,
    /// dass die Seite sie bemerkt, und legt Fotos in das Foto-Feld. Gibt die ausgefüllten Felder als Liste zurück.
    static func script(_ payload: Payload) -> String {
        let data = (try? JSONEncoder().encode(payload)) ?? Data("{}".utf8)
        let json = String(decoding: data, as: UTF8.self)
        return """
        (function(p){
          var done = [];
          function setVal(el, v){
            var proto = el.tagName === 'TEXTAREA' ? HTMLTextAreaElement.prototype : HTMLInputElement.prototype;
            var d = Object.getOwnPropertyDescriptor(proto, 'value');
            if (d && d.set) { d.set.call(el, v); } else { el.value = v; }
            ['input','change','blur'].forEach(function(t){ el.dispatchEvent(new Event(t, {bubbles: true})); });
          }
          function words(el){
            var t = [el.name, el.id, el.placeholder, el.getAttribute('aria-label'), el.getAttribute('data-testid')].join(' ');
            if (el.id) { var l = document.querySelector('label[for="' + el.id.replace(/"/g, '') + '"]'); if (l) t += ' ' + l.textContent; }
            var pl = el.closest('label'); if (pl) t += ' ' + pl.textContent;
            return t.toLowerCase();
          }
          var fields = Array.prototype.slice.call(document.querySelectorAll(
            'input:not([type=hidden]):not([type=file]):not([type=checkbox]):not([type=radio]):not([type=password]), textarea'))
            .filter(function(e){ return !e.disabled && !e.readOnly; });
          function fill(name, keys, value, tag){
            if (!value) return;
            var fixed = p.ids && p.ids[name] ? document.getElementById(p.ids[name]) : null;
            if (fixed) { setVal(fixed, value); done.push(name); return; }
            var el = fields.find(function(e){
              return (!tag || e.tagName === tag) && keys.some(function(k){ return words(e).indexOf(k) >= 0; });
            });
            if (el) { setVal(el, value); done.push(name); }
          }
          fill('title', ['title', 'titel', 'heading', 'überschrift'], p.title, 'INPUT');
          fill('description', ['description', 'beschreibung', 'body', 'text'], p.description, 'TEXTAREA');
          fill('price', ['price', 'preis'], p.price, 'INPUT');
          var file = document.querySelector('input[type=file]');
          if (file && p.photos.length) {
            try {
              var dt = new DataTransfer();
              p.photos.forEach(function(b, i){
                var bin = atob(b), arr = new Uint8Array(bin.length);
                for (var j = 0; j < bin.length; j++) arr[j] = bin.charCodeAt(j);
                dt.items.add(new File([arr], 'foto-' + (i + 1) + '.jpg', {type: 'image/jpeg'}));
              });
              file.files = dt.files;
              ['input','change'].forEach(function(t){ file.dispatchEvent(new Event(t, {bubbles: true})); });
              done.push('photos');
            } catch (e) {}
          }
          return done.join(',');
        })(\(json))
        """
    }

    /// Antwort des Skripts → Text für den Nutzer.
    static func resultText(_ raw: String, boerse: Boerse) -> String {
        let names: [String: String] = ["title": T("ww.window.field.title"), "description": T("ww.window.field.description"),
                                       "price": T("ww.window.field.price"), "photos": T("ww.window.field.photos")]
        let filled = raw.split(separator: ",").compactMap { names[String($0)] }
        return filled.isEmpty ? T("ww.window.none", boerse.name) : T("ww.window.filled", filled.joined(separator: ", "))
    }
}

/// Hält das Fenster, damit der Knopf „Formular ausfüllen“ das Skript darin ausführen kann.
final class MarketWebHolder: ObservableObject {
    var webView: WKWebView?
}

struct MarketWebView: UIViewRepresentable {
    let url: URL
    let holder: MarketWebHolder

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        // Anmeldung bleibt wie im Browser erhalten (nur auf diesem iPhone).
        configuration.websiteDataStore = .default()
        let view = WKWebView(frame: .zero, configuration: configuration)
        view.allowsBackForwardNavigationGestures = true
        view.load(URLRequest(url: url))
        holder.webView = view
        return view
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}
}

struct MarketWindowView: View {
    let boerse: Boerse
    let payload: MarketWindow.Payload
    @Environment(\.dismiss) private var dismiss
    @StateObject private var holder = MarketWebHolder()
    @State private var status: String?
    @State private var working = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if let url = MarketWindow.startURL(boerse.id) {
                    MarketWebView(url: url, holder: holder)
                }
                VStack(alignment: .leading, spacing: 8) {
                    Text(status ?? T("ww.window.hint", boerse.name))
                        .font(.footnote)
                        .fixedSize(horizontal: false, vertical: true)
                    Button {
                        Task { await fill() }
                    } label: {
                        Text(T("ww.window.fill")).frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.primary)
                    .disabled(working)
                    .accessibilityIdentifier("marketWindowFill")
                }
                .padding(12)
                .background(.bar)
            }
            .navigationTitle(boerse.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } }
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        if let url = MarketWindow.startURL(boerse.id) { holder.webView?.load(URLRequest(url: url)) }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .accessibilityLabel(T("ww.window.reload"))
                }
            }
        }
    }

    @MainActor
    private func fill() async {
        guard let webView = holder.webView else { return }
        working = true
        defer { working = false }
        Haptics.tick()
        let raw = (try? await webView.evaluateJavaScript(MarketWindow.script(payload))) as? String ?? ""
        let text = MarketWindow.resultText(raw, boerse: boerse)
        status = text
        Announce.say(text)
    }
}
