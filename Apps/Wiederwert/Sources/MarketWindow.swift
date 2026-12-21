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
        // 22.12.2026: alle Börsen (Masterplan E3). Vinted und eBay: Einstell-Adresse der App; Flinkanzeigen, Ricardo und
        // tutti: Startseite, der Nutzer tippt dort auf „Inserieren“, das Ausfüllen erkennt das Formular dann selbst.
        default: return Boerse.find(id).appLink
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
        /// Wörter der Börse für echte Auswahllisten (Zustand, Preisart) und der Ort; leer = der Nutzer wählt selbst.
        var condition = ""
        var priceKind = ""
        var location = ""
    }

    /// Feste Feld-Kennungen je Börse. Kleinanzeigen: aus dem offenen Projekt „kleinanzeigen-bot“
    /// (github.com/Second-Hand-Friends/kleinanzeigen-bot, publishing_form.py, gelesen 16.12.2026). willhaben: noch unbekannt
    /// (nach dem Gerätetest des Inhabers eintragen).
    static func fieldIDs(_ id: Boerse.ID) -> [String: String] {
        switch id {
        case .kleinanzeigen: return ["title": "ad-title", "description": "ad-description", "price": "ad-price-amount",
                                       "priceKind": "ad-price-type", "location": "ad-zip-code"]
        default: return [:]
        }
    }

    /// Höchstens so viele Fotos (Speicher im Fenster).
    static let maxPhotos = 6

    static func payload(steps: [BoerseStep], photos: [Data], boerse: Boerse.ID? = nil) -> Payload {
        func value(_ field: BoerseField) -> String { steps.first(where: { $0.field == field })?.value ?? "" }
        return Payload(title: value(.title), description: value(.description), price: priceDigits(value(.price)),
                       photos: photos.prefix(maxPhotos).map { $0.base64EncodedString() },
                       ids: boerse.map(fieldIDs) ?? [:],
                       condition: value(.condition), priceKind: value(.priceKind), location: value(.location))
    }

    /// "28 €" → "28", "12,50 €" → "12,50"; ohne Ziffer leer.
    static func priceDigits(_ text: String) -> String {
        let kept = String(text.filter { "0123456789,.".contains($0) })
        let trimmed = kept.trimmingCharacters(in: CharacterSet(charactersIn: ",."))
        return trimmed.contains(where: \.isNumber) ? trimmed : ""
    }

    /// Ausfüll-Skript für die Seite. Füllt nur sichtbare, leere Felder des Einstell-Formulars; Suchfelder, Kopf- und
    /// Fußbereich und jede Seite mit Passwort-Feld bleiben unberührt. Nichts wird angetippt oder abgeschickt.
    /// Antwort: „login“ (erst anmelden) oder die Felder, die danach wirklich mit unserem Wert dastehen, mit Komma getrennt.
    /// Geprüft gegen nachgebaute Formulare: `Apps/Wiederwert/qa/boersen-formulare.js` (Browser), nicht gegen die echten Seiten.
    static func script(_ payload: Payload) -> String {
        let data = (try? JSONEncoder().encode(payload)) ?? Data("{}".utf8)
        return "(" + fillFunction + ")(" + String(decoding: data, as: UTF8.self) + ")"
    }

    static let fillFunction = #"""
    function(p){
      function seen(e){ var r = e.getBoundingClientRect(), s = getComputedStyle(e); return r.width > 0 && r.height > 0 && s.visibility !== 'hidden' && s.display !== 'none'; }
      function all(q){ return Array.prototype.slice.call(document.querySelectorAll(q)); }
      if (all('input[type=password]').some(seen)) return 'login';
      function text(e){
        var ids = (e.getAttribute('aria-labelledby') || '').split(/\s+/).filter(Boolean);
        var t = [e.name, e.id, e.placeholder, e.getAttribute('aria-label'), e.getAttribute('data-testid'), e.getAttribute('data-placeholder')];
        ids.forEach(function(i){ var l = document.getElementById(i); if (l) t.push(l.textContent); });
        if (e.labels) Array.prototype.forEach.call(e.labels, function(l){ t.push(l.textContent.slice(0, 80)); });
        return t.filter(Boolean).join(' ').toLowerCase();
      }
      function outside(e){
        return e.type === 'search' || e.getAttribute('role') === 'searchbox' || !!e.closest('[role=search], header, footer, nav')
          || /such|search|recherche|buscar|cerca|zoek|szukaj/.test(text(e));
      }
      var fields = all('input:not([type=hidden]):not([type=file]):not([type=checkbox]):not([type=radio]):not([type=password]):not([type=button]):not([type=submit]), textarea, [contenteditable=true], [contenteditable=""]')
        .filter(function(e){ return !e.disabled && !e.readOnly && seen(e) && !outside(e); });
      var used = [], done = [];
      function get(e){ return e.isContentEditable ? (e.innerText || '') : e.value; }
      function set(e, v){
        if (e.isContentEditable) {
          e.focus();
          var range = document.createRange(); range.selectNodeContents(e);
          var sel = getSelection(); sel.removeAllRanges(); sel.addRange(range);
          if (!document.execCommand('insertText', false, v)) { e.textContent = v; e.dispatchEvent(new InputEvent('input', {bubbles: true, data: v, inputType: 'insertText'})); }
          return;
        }
        var proto = e.tagName === 'TEXTAREA' ? HTMLTextAreaElement.prototype : (e.tagName === 'SELECT' ? HTMLSelectElement.prototype : HTMLInputElement.prototype);
        var d = Object.getOwnPropertyDescriptor(proto, 'value');
        if (d && d.set) d.set.call(e, v); else e.value = v;
        ['input', 'change', 'blur'].forEach(function(t){ e.dispatchEvent(new Event(t, {bubbles: true})); });
      }
      function plain(v){ return String(v).replace(/\s+/g, ' ').trim(); }
      function fits(name, now, want){
        now = plain(now); want = plain(want);
        if (name === 'price') { var n = function(x){ return parseFloat(x.replace(/[^0-9.,]/g, '').replace(/[.,](?=\d{3}\b)/g, '').replace(',', '.')); }; return n(now) === n(want); }
        return now === want || (now.length >= 10 && want.indexOf(now) === 0);
      }
      function put(name, e, v){
        used.push(e);
        var before = plain(get(e));
        if (before && !fits(name, before, v)) return;
        if (!before) {
          var limit = e.maxLength > 0 ? e.maxLength : 0;
          var out = limit && v.length > limit ? v.slice(0, limit) : v;
          if (name === 'price' && e.type === 'number') out = v.replace(',', '.');
          set(e, out);
        }
        if (fits(name, get(e), v)) done.push(name);
      }
      function fill(name, words, not, v, accept){
        if (!v) return;
        var fixed = p.ids && p.ids[name] ? document.getElementById(p.ids[name]) : null;
        if (fixed && fixed.tagName !== 'SELECT' && seen(fixed) && !fixed.disabled) { put(name, fixed, v); return; }
        for (var i = 0; i < words.length; i++) {
          var e = fields.find(function(f){ var t = text(f); return used.indexOf(f) < 0 && accept(f) && words[i].test(t) && !not.test(t); });
          if (e) { put(name, e, v); return; }
        }
      }
      var line = function(e){ return e.tagName === 'INPUT' && e.type !== 'number'; };
      var long = function(e){ return e.tagName === 'TEXTAREA' || e.isContentEditable; };
      fill('title', [/titel|title|titre|título|titolo|tytuł/, /überschrift|heading|headline|was (verkaufst|möchtest)/], /untertitel|subtitle|anrede|jobtitel/, p.title, line);
      fill('description', [/beschreib|descri|opis|omschrijving/, /details|anzeigentext|body/], /titel|title/, p.description, long);
      fill('price', [/preis|price|prix|precio|prezzo|preço|prijs|cena/], /versand|shipping|mindest|minimum|sofort-kaufen-rabatt|original|neupreis/, p.price, function(e){ return e.tagName === 'INPUT'; });
      fill('location', [/postleitzahl|plz|zip|postal/], /straße|street/, /^\d{4,5}$/.test(p.location || '') ? p.location : '', function(e){ return e.tagName === 'INPUT'; });
      function choose(name, words, v){
        if (!v) return;
        var e = all('select').filter(function(s){ return !s.disabled && seen(s) && !outside(s); })
          .find(function(s){ return (p.ids && p.ids[name] && s.id === p.ids[name]) || words.test(text(s)); });
        if (!e) return;
        var o = Array.prototype.find.call(e.options, function(o){ return !o.disabled && plain(o.textContent).toLowerCase() === plain(v).toLowerCase(); });
        if (!o) return;
        if (e.value !== o.value) set(e, o.value);
        if (e.value === o.value) done.push(name);
      }
      choose('condition', /zustand|condition|état|estado|condizione|staat|stan/, p.condition);
      choose('priceKind', /preisart|preistyp|price.?type/, p.priceKind);
      var file = all('input[type=file]').find(function(f){ return !f.disabled && !/pdf|video|avatar|profil/i.test(f.accept + ' ' + text(f)) || (/image/.test(f.accept) && !/avatar|profil/i.test(text(f))); });
      if (file && p.photos && p.photos.length) {
        if (file.getAttribute('data-ww-fotos')) { done.push('photos'); }
        else {
          try {
            var dt = new DataTransfer();
            (file.multiple ? p.photos : p.photos.slice(0, 1)).forEach(function(b, i){
              var bin = atob(b), arr = new Uint8Array(bin.length);
              for (var j = 0; j < bin.length; j++) arr[j] = bin.charCodeAt(j);
              dt.items.add(new File([arr], 'foto-' + (i + 1) + '.jpg', {type: 'image/jpeg'}));
            });
            file.files = dt.files;
            if (file.files.length) {
              file.setAttribute('data-ww-fotos', '1');
              ['input', 'change'].forEach(function(t){ file.dispatchEvent(new Event(t, {bubbles: true})); });
              done.push('photos');
            }
          } catch (e) {}
        }
      }
      return done.join(',');
    }
    """#

    /// Felder in der Reihenfolge der Meldung, mit ihrem Namen in der Sprache des Nutzers.
    static let reported: [(id: String, name: String)] = [
        ("title", "ww.window.field.title"), ("description", "ww.window.field.description"), ("price", "ww.window.field.price"),
        ("photos", "ww.window.field.photos"), ("condition", "ww.window.field.condition"),
        ("priceKind", "ww.window.field.priceKind"), ("location", "ww.window.field.location"),
    ]

    /// Antwort des Skripts → Text für den Nutzer: was steht, und was von Titel, Beschreibung, Preis, Fotos noch fehlt.
    static func resultText(_ raw: String, boerse: Boerse, payload: Payload? = nil) -> String {
        if raw == "login" { return T("ww.window.login", boerse.name) }
        let done = Set(raw.split(separator: ",").map(String.init))
        let filled = reported.filter { done.contains($0.id) }.map { T($0.name) }
        guard !filled.isEmpty else { return T("ww.window.none", boerse.name) }
        var text = T("ww.window.filled", filled.joined(separator: ", "))
        let missing = wanted(payload).subtracting(done)
        let open = reported.filter { missing.contains($0.id) }.map { T($0.name) }
        if !open.isEmpty { text += " " + T("ww.window.missing", open.joined(separator: ", ")) }
        return text
    }

    /// Was wir mitgeben und deshalb im Formular stehen soll (nur die vier Hauptfelder).
    static func wanted(_ payload: Payload?) -> Set<String> {
        guard let payload else { return [] }
        var out: Set<String> = []
        if !payload.title.isEmpty { out.insert("title") }
        if !payload.description.isEmpty { out.insert("description") }
        if !payload.price.isEmpty { out.insert("price") }
        if !payload.photos.isEmpty { out.insert("photos") }
        return out
    }
}

/// Hält das Fenster, damit der Knopf „Formular ausfüllen“ das Skript darin ausführen kann.
/// Meldet auch, wenn eine Seite fertig geladen ist: Dann füllt das Fenster von selbst aus, sobald ein Formular da ist.
final class MarketWebHolder: NSObject, ObservableObject, WKNavigationDelegate {
    var webView: WKWebView?
    @Published var loads = 0

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) { loads += 1 }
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
        view.navigationDelegate = holder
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
    @State private var filledAll = false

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
            // Formulare bauen sich oft erst nach dem Laden auf: einige Male leise versuchen, bis die Hauptfelder stehen.
            .task(id: holder.loads) {
                guard holder.loads > 0 else { return }
                for _ in 0..<8 {
                    try? await Task.sleep(for: .seconds(1))
                    if Task.isCancelled || filledAll { return }
                    await fill(quiet: true)
                }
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

    /// `quiet`: von selbst nach dem Laden; meldet nur, wenn wirklich etwas eingetragen ist.
    @MainActor
    private func fill(quiet: Bool = false) async {
        guard let webView = holder.webView, !working else { return }
        working = true
        defer { working = false }
        if !quiet { Haptics.tick() }
        let raw = (try? await webView.evaluateJavaScript(MarketWindow.script(payload))) as? String ?? ""
        let done = Set(raw.split(separator: ",").map(String.init))
        filledAll = MarketWindow.wanted(payload).isSubset(of: done)
        if quiet, raw.isEmpty { return }
        let text = MarketWindow.resultText(raw, boerse: boerse, payload: payload)
        guard text != status else { return }
        status = text
        Announce.say(text)
    }
}
