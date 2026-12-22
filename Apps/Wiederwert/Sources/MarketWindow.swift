import SwiftUI
import WebKit
import PhotoCore

/// WW-0083 (Inhaber 14.12.2026 nach dem Test von Fassung 147 mit willhaben: „dass man sich erstmal wirksam verbinden lassen
/// kann … und dass dann alle Informationen zur Angebotserstellung dann auch übergeben werden“; Masterplan E2: Anmelden im
/// App-Fenster auf eigene Verantwortung, wie Clasify).
/// Ein Fenster der Börse in der App: Der Nutzer meldet sich dort selbst auf der echten Seite der Börse an (Wiederwert sieht und
/// speichert kein Passwort; die Anmeldung bleibt wie im Browser in diesem Fenster erhalten). Sobald ein Formular da ist, trägt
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
        /// `true`: Tipp auf den Knopf; füllt auch Felder wieder, die der Nutzer geleert hat.
        var again = false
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

    /// `title`: für Börsen, deren Zeilen keinen Titel haben (`Video12Offer.windowTitle`).
    static func payload(steps: [BoerseStep], photos: [Data], boerse: Boerse.ID? = nil, title: String = "") -> Payload {
        func value(_ field: BoerseField) -> String { steps.first(where: { $0.field == field })?.value ?? "" }
        let own = value(.title)
        return Payload(title: own.isEmpty ? title : own, description: value(.description), price: priceDigits(value(.price)),
                       photos: photos.prefix(maxPhotos).map { $0.base64EncodedString() },
                       ids: boerse.map(fieldIDs) ?? [:],
                       condition: value(.condition), priceKind: value(.priceKind), location: value(.location))
    }

    /// "28 €" → "28", "12,50 €" → "12,50", "1.299 €" → "1299"; ohne eindeutigen Betrag leer (dann trägt ihn der Nutzer ein).
    static func priceDigits(_ text: String, locale: Locale = .current) -> String {
        guard let value = Selling.parsePrice(text, locale: locale) else { return "" }
        return BoerseAssistant.priceCopyText(value)
    }

    /// Ausfüll-Skript für die Seite. Füllt nur sichtbare, leere Felder des Einstell-Formulars; Suchfelder, Kopf- und
    /// Fußbereich und jede Seite mit Passwort-Feld bleiben unberührt. Nichts wird angetippt oder abgeschickt.
    /// Antwort: „login“ (erst anmelden) oder die Felder, die danach wirklich mit unserem Wert dastehen, mit Komma getrennt.
    /// Geprüft gegen nachgebaute Formulare: `Apps/Wiederwert/qa/boersen-formulare.js` und `schwere-formulare.js` (Browser), nicht gegen die echten Seiten.
    static func script(_ payload: Payload) -> String {
        let data = (try? JSONEncoder().encode(payload)) ?? Data("{}".utf8)
        return "(" + fillFunction + ")(" + String(decoding: data, as: UTF8.self) + ")"
    }

    static let fillFunction = #"""
    function(p){
      var frames = [];
      function roots(root, out){
        out.push(root);
        Array.prototype.forEach.call(root.querySelectorAll('*'), function(e){
          if (e.shadowRoot) roots(e.shadowRoot, out);
          if (e.tagName === 'IFRAME' || e.tagName === 'FRAME') {
            var d = null; try { d = e.contentDocument; } catch (x) {}
            if (d && d.body && frames.indexOf(d) < 0 && shown(e)) { frames.push(d); roots(d, out); }
          }
        });
        return out;
      }
      function shown(e){ var r = e.getBoundingClientRect(), s = e.ownerDocument.defaultView.getComputedStyle(e); return r.width > 0 && r.height > 0 && s.visibility !== 'hidden' && s.display !== 'none'; }
      var scopes = roots(document, []);
      function all(q){ return scopes.reduce(function(list, r){ return list.concat(Array.prototype.slice.call(r.querySelectorAll(q))); }, []); }
      function byID(e, id){ var r = e.getRootNode(); return r.getElementById ? r.getElementById(id) : null; }
      if (all('input[type=password]').some(shown)) return 'login';
      var EDIT = 'input:not([type=hidden]):not([type=file]):not([type=checkbox]):not([type=radio]):not([type=password]):not([type=button]):not([type=submit]):not([type=reset]):not([type=image]), textarea, [contenteditable]:not([contenteditable=false])';
      function label(e){
        var t = [e.getAttribute('aria-label')];
        (e.getAttribute('aria-labelledby') || '').split(/\s+/).filter(Boolean).forEach(function(i){ var l = byID(e, i); if (l) t.push(l.textContent); });
        if (e.labels) Array.prototype.forEach.call(e.labels, function(l){ t.push(l.textContent.slice(0, 80)); });
        return t.filter(Boolean).join(' ').trim().toLowerCase();
      }
      function text(e){
        return [e.getAttribute('name'), e.id, e.getAttribute('placeholder'), label(e), e.getAttribute('data-testid'), e.getAttribute('data-placeholder')]
          .filter(Boolean).join(' ').toLowerCase();
      }
      /* Beschriftung, die nur als Text davor steht; endet am nächsten anderen Feld. */
      function before(e){
        var n = e;
        for (var depth = 0; depth < 5 && n && n.nodeName !== 'BODY'; depth++) {
          for (var s = n.previousSibling; s; s = s.previousSibling) {
            if (s.nodeType === 1) {
              if (/^(SCRIPT|STYLE|SVG|BUTTON|TEMPLATE)$/i.test(s.nodeName) || s.getAttribute('role') === 'toolbar' || /toolbar/i.test(String(s.className))) continue;
              if (s.matches(EDIT + ', select') || s.querySelector(EDIT + ', select')) return '';
            } else if (s.nodeType !== 3) continue;
            var t = s.textContent.replace(/\s+/g, ' ').trim();
            if (t) return t.slice(-80).toLowerCase();
          }
          n = n.parentNode;
        }
        return '';
      }
      function inside(e, q){ while (e) { if (e.closest(q)) return true; var r = e.getRootNode(); e = r && r.host; } return false; }
      /* Suchfeld nur an Art, Rolle, Name oder daran, dass die Beschriftung selbst mit „Suche“ beginnt. */
      function outside(e){
        var start = /^\s*(such\w*|was suchst|search|rechercher|buscar|cerca|zoek\w*|szukaj)(?![a-zäöü])/i;
        return e.type === 'search' || e.getAttribute('role') === 'searchbox' || inside(e, '[role=search], header, footer, nav')
          || /(^|[-_.\s])(q|query|keywords?)($|[-_.\s])|search|such(e|feld|begriff)|recherche|buscar|zoek|szukaj/i.test((e.getAttribute('name') || '') + ' ' + e.id)
          || start.test(e.getAttribute('placeholder') || '') || start.test(label(e));
      }
      var fields = all(EDIT).filter(function(e){
        return !e.disabled && !e.readOnly && shown(e) && !outside(e) && !(e.isContentEditable && e.parentElement && e.parentElement.isContentEditable);
      });
      var used = [], done = [];
      function get(e){ return e.isContentEditable ? (e.innerText || '') : e.value; }
      function fire(e, t){ e.dispatchEvent(new Event(t, {bubbles: true, composed: true})); }
      function set(e, v){
        var doc = e.ownerDocument, win = doc.defaultView;
        if (e.isContentEditable) {
          e.focus();
          try {
            var range = doc.createRange(); range.selectNodeContents(e);
            var sel = win.getSelection(); sel.removeAllRanges(); sel.addRange(range);
            doc.execCommand('insertText', false, v);
          } catch (x) {}
          if (!plain(get(e))) { e.textContent = v; e.dispatchEvent(new InputEvent('input', {bubbles: true, composed: true, data: v, inputType: 'insertText'})); }
          return;
        }
        var proto = e.tagName === 'TEXTAREA' ? win.HTMLTextAreaElement.prototype : (e.tagName === 'SELECT' ? win.HTMLSelectElement.prototype : win.HTMLInputElement.prototype);
        var d = Object.getOwnPropertyDescriptor(proto, 'value');
        if (d && d.set) d.set.call(e, v); else e.value = v;
        ['input', 'change', 'blur'].forEach(function(t){ fire(e, t); });
      }
      function plain(v){ return String(v).replace(/[\s\u200b\ufeff]+/g, ' ').trim(); }
      function number(x){ return parseFloat(x.replace(/[^0-9.,]/g, '').replace(/[.,](?=\d{3}(\D|$))/g, '').replace(',', '.')); }
      function empty(name, now){ return !now || (name === 'price' && /^[^1-9]*$/.test(now) && /0/.test(now)); }
      function fits(name, now, want){
        now = plain(now); want = plain(want);
        if (name === 'price') return number(now) === number(want);
        return now === want || (now.length >= 10 && want.indexOf(now) === 0);
      }
      /* Von uns gefüllt und danach vom Nutzer geleert, oder vom Nutzer selbst getippt: nicht noch einmal von selbst. */
      function mine(e){ return !p.again && (e.getAttribute('data-ww') || e.getAttribute('data-ww-nutzer')); }
      function put(name, e, v){
        used.push(e);
        var now = plain(get(e));
        if (!empty(name, now) && !fits(name, now, v)) return;
        if (empty(name, now)) {
          if (mine(e)) return;
          var limit = e.maxLength > 0 ? e.maxLength : 0;
          var out = limit && v.length > limit ? v.slice(0, limit) : v;
          if (name === 'price' && e.type === 'number') out = v.replace(',', '.');
          e.setAttribute('data-ww', '1');
          set(e, out);
        }
        if (fits(name, get(e), v)) done.push(name);
      }
      function fill(name, words, not, v, accept){
        if (!v) return;
        var fixed = p.ids && p.ids[name] ? all('[id="' + p.ids[name] + '"]')[0] : null;
        if (fixed && fixed.tagName !== 'SELECT' && shown(fixed) && !fixed.disabled) { put(name, fixed, v); return; }
        /* Erst die eigene Beschriftung des Feldes, dann (nur ohne eigene) der Text direkt davor. */
        var ways = [text, function(f){ return label(f) ? '' : before(f); }];
        for (var w = 0; w < ways.length; w++) {
          for (var i = 0; i < words.length; i++) {
            var e = fields.find(function(f){ var t = ways[w](f); return t && used.indexOf(f) < 0 && accept(f) && words[i].test(t) && !not.test(t) && !not.test(text(f)); });
            if (e) { put(name, e, v); return; }
          }
        }
      }
      var line = function(e){ return e.tagName === 'INPUT' && e.type !== 'number'; };
      var long = function(e){ return e.tagName === 'TEXTAREA' || e.isContentEditable; };
      fill('title', [/titel|title|titre|título|titolo|tytuł/, /überschrift|heading|headline|was (verkaufst|möchtest)/, /(item|product|listing) name|(artikel|produkt)(name|bezeichnung)|name (of|des) /], /untertitel|subtitle|anrede|jobtitel/, p.title, line);
      fill('description', [/beschreib|descri|opis|omschrijving/, /details|anzeigentext|body/, /tell (buyers|people|us)|erzähl/], /titel|title/, p.description, long);
      fill('price', [/preis|price|prix|precio|prezzo|preço|prijs|cena/], /versand|shipping|mindest|minimum|sofort-kaufen-rabatt|original|neupreis/, p.price, function(e){ return e.tagName === 'INPUT'; });
      fill('location', [/postleitzahl|plz|zip|postal/], /straße|street/, /^\d{4,5}$/.test(p.location || '') ? p.location : '', function(e){ return e.tagName === 'INPUT'; });
      function choose(name, words, v){
        if (!v) return;
        var e = all('select').filter(function(s){ return !s.disabled && shown(s) && !outside(s); })
          .find(function(s){ return (p.ids && p.ids[name] && s.id === p.ids[name]) || words.test(text(s)) || (!label(s) && words.test(before(s))); });
        if (!e) return;
        var o = Array.prototype.find.call(e.options, function(o){ return !o.disabled && plain(o.textContent).toLowerCase() === plain(v).toLowerCase(); });
        if (!o) return;
        if (e.value !== o.value && !mine(e)) { e.setAttribute('data-ww', '1'); set(e, o.value); }
        if (e.value === o.value) done.push(name);
      }
      choose('condition', /zustand|condition|état|estado|condizione|staat|stan/, p.condition);
      choose('priceKind', /preisart|preistyp|price.?type/, p.priceKind);
      /* Fotos je Seite nur einmal: Viele Seiten tauschen das Foto-Feld nach dem Hochladen aus, sonst kämen sie doppelt. */
      if (p.photos && p.photos.length) {
        if ([document].concat(frames).some(function(d){ return d.documentElement.getAttribute('data-ww-fotos'); })) { done.push('photos'); }
        else {
          var file = all('input[type=file]').find(function(f){ return !f.disabled && !/pdf|video|avatar|profil/i.test(f.accept + ' ' + text(f)) || (/image/.test(f.accept) && !/avatar|profil/i.test(text(f))); });
          if (file) try {
            var dt = new DataTransfer();
            (file.multiple ? p.photos : p.photos.slice(0, 1)).forEach(function(b, i){
              var bin = atob(b), arr = new Uint8Array(bin.length);
              for (var j = 0; j < bin.length; j++) arr[j] = bin.charCodeAt(j);
              dt.items.add(new File([arr], 'foto-' + (i + 1) + '.jpg', {type: 'image/jpeg'}));
            });
            file.files = dt.files;
            if (file.files.length) {
              file.ownerDocument.documentElement.setAttribute('data-ww-fotos', '1');
              ['input', 'change'].forEach(function(t){ fire(file, t); });
              done.push('photos');
            }
          } catch (e) {}
        }
      }
      return done.join(',');
    }
    """#

    /// Beobachter in jedem Rahmen der Seite: meldet nur „hier sind (neue) Felder“, nie Inhalte. So füllt das Fenster auch
    /// Formulare, die erst nach der Anmeldung, spät oder im nächsten Schritt erscheinen. Höchstens alle 500 ms.
    static let watchFunction = #"""
    (function(){
      if (window.wwWatch) return; window.wwWatch = true;
      var EDIT = 'input:not([type=hidden]), textarea, select, [contenteditable]:not([contenteditable=false])';
      var seen = [], last = '', wait = null;
      var watch = {childList: true, subtree: true, attributes: true, attributeFilter: ['class', 'style', 'hidden', 'disabled', 'aria-hidden']};
      var observer = new MutationObserver(later);
      function scan(root, out){
        if (seen.indexOf(root) < 0) { seen.push(root); observer.observe(root, watch); }
        Array.prototype.push.apply(out, root.querySelectorAll(EDIT));
        Array.prototype.forEach.call(root.querySelectorAll('*'), function(e){ if (e.shadowRoot) scan(e.shadowRoot, out); });
        return out;
      }
      function check(){
        wait = null;
        var state = scan(document, []).map(function(e){
          var r = e.getBoundingClientRect(), text = e.isContentEditable ? e.textContent : e.value;
          return [e.tagName, e.type || '', e.name || e.id || '', r.width > 0 && r.height > 0 ? 1 : 0, text ? 1 : 0].join(':');
        }).join('|');
        if (state === last) return;
        last = state;
        if (state) window.webkit.messageHandlers.wwFormular.postMessage('felder');
      }
      function later(){ if (!wait) wait = setTimeout(check, 500); }
      ['keydown', 'paste', 'change'].forEach(function(t){
        document.addEventListener(t, function(e){
          var f = e.isTrusted && e.composedPath()[0];
          if (f && f.setAttribute) f.setAttribute('data-ww-nutzer', '1');
        }, true);
      });
      setInterval(later, 2000);
      later();
    })();
    """#

    /// Adressen je Börse, auf denen ausgefüllt wird (samt Unteradressen). Überall sonst, z. B. bei der Anmeldung über Google
    /// oder in Werbe-Rahmen, wird nichts eingetragen und nichts übergeben.
    static func hosts(_ id: Boerse.ID) -> [String] {
        switch id {
        case .kleinanzeigen: return ["kleinanzeigen.de"]
        case .vinted: return ["vinted.de", "vinted.at", "vinted.com"]
        case .ebay: return ["ebay.de", "ebay.at", "ebay.ch", "ebay.com"]
        case .flinkanzeigen: return ["flinkanzeigen.de"]
        case .willhaben: return ["willhaben.at"]
        case .ricardo: return ["ricardo.ch"]
        case .tutti: return ["tutti.ch"]
        }
    }

    static func allowsFilling(host: String, boerse: Boerse.ID) -> Bool {
        let host = host.lowercased()
        return hosts(boerse).contains { host == $0 || host.hasSuffix("." + $0) }
    }

    /// Google sperrt die Anmeldung in Fenstern innerhalb von Apps oft. Das umgeht Etikami nicht, es sagt es nur.
    static func isGoogleSignIn(host: String) -> Bool { host.lowercased() == "accounts.google.com" }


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
        // Der Titel gehört immer dazu: Fehlte er schon in unseren Daten, soll das auffallen.
        out.insert("title")
        if !payload.description.isEmpty { out.insert("description") }
        if !payload.price.isEmpty { out.insert("price") }
        if !payload.photos.isEmpty { out.insert("photos") }
        return out
    }
}

/// Eine Rückfrage der Seite (`alert`, `confirm`, `prompt`). Wird genau einmal beantwortet; verschwindet das Fenster vorher, gilt „nein“.
final class MarketQuestion {
    enum Kind: Equatable {
        case notice
        case confirm
        case input(String)
    }

    let kind: Kind
    let message: String
    private var reply: ((String?) -> Void)?

    init(kind: Kind, message: String, reply: @escaping (String?) -> Void) {
        self.kind = kind
        self.message = message
        self.reply = reply
    }

    /// `nil` = abgebrochen; bei „OK“ der Text (leer, wenn keiner gefragt war).
    func answer(_ text: String?) {
        let send = reply
        reply = nil
        send?(text)
    }

    deinit { reply?(nil) }
}

/// Fenster, das die Seite selbst geöffnet hat (z. B. „Weiter mit Apple“).
struct MarketPopup: Identifiable {
    let id = UUID()
    let webView: WKWebView
}

/// Hält das Fenster der Börse: füllt aus, sobald ein Formular da ist, öffnet Links und Anmelde-Fenster und stellt die
/// Rückfragen der Seite. Eingetragen wird nur auf Adressen der Börse (`MarketWindow.hosts`), auch in Unterrahmen.
@MainActor
final class MarketWebHolder: NSObject, ObservableObject {
    let boerse: Boerse
    let payload: MarketWindow.Payload
    private(set) var webView: WKWebView?

    @Published private(set) var status: String?
    /// Felder, die seit dem Öffnen (oder „Seite neu laden“) mit unserem Wert dastanden, über alle Schritte des Formulars.
    @Published private(set) var done: Set<String> = []
    @Published var popup: MarketPopup?
    @Published private(set) var googleSignIn = false

    /// Zeigt eine Rückfrage der Seite; in Tests ersetzt.
    lazy var showQuestion: (MarketQuestion) -> Void = { [weak self] in self?.present($0) }

    private var frames: [WKFrameInfo] = []
    private var working = false
    private var waiting: [WKFrameInfo?] = []

    init(boerse: Boerse, payload: MarketWindow.Payload) {
        self.boerse = boerse
        self.payload = payload
    }

    var filledAll: Bool { MarketWindow.wanted(payload).isSubset(of: done) }

    func makeWebView() -> WKWebView {
        let configuration = WKWebViewConfiguration()
        // Anmeldung bleibt wie im Browser erhalten (nur auf diesem iPhone).
        configuration.websiteDataStore = .default()
        // Eigener Bereich: Die Seite sieht weder den Beobachter noch seinen Meldeweg.
        configuration.userContentController.add(MarketMessages(holder: self), contentWorld: .defaultClient, name: "wwFormular")
        configuration.userContentController.addUserScript(WKUserScript(source: MarketWindow.watchFunction, injectionTime: .atDocumentEnd,
                                                                       forMainFrameOnly: false, in: .defaultClient))
        let view = WKWebView(frame: .zero, configuration: configuration)
        view.allowsBackForwardNavigationGestures = true
        view.navigationDelegate = self
        view.uiDelegate = self
        webView = view
        return view
    }

    func open(_ url: URL) {
        // Nur für das Belegbild (`-shotOffers window`): nachgebautes Formular statt der echten Seite.
        if TaskShots.offers == "window" {
            webView?.loadHTMLString(TaskShots.sampleForm, baseURL: url)
            return
        }
        webView?.load(URLRequest(url: url))
    }

    /// „Seite neu laden“: von vorn, auch die gemerkten Schritte.
    func restart() {
        done = []
        frames = []
        status = nil
        googleSignIn = false
        if let url = MarketWindow.startURL(boerse.id) { open(url) }
    }

    /// Der Beobachter meldet Felder in diesem Rahmen.
    fileprivate func fieldsAppeared(in frame: WKFrameInfo) {
        guard MarketWindow.allowsFilling(host: frame.securityOrigin.host, boerse: boerse.id) else { return }
        if frame.isMainFrame {
            Task { await fill(nil) }
        } else {
            frames.append(frame)
            Task { await fill(frame) }
        }
    }

    /// Tipp auf den Knopf: alle Rahmen noch einmal, auch Felder, die der Nutzer geleert hat.
    func fillAgain() async {
        guard MarketWindow.allowsFilling(host: webView?.url?.host ?? "", boerse: boerse.id) else {
            say(MarketWindow.resultText("", boerse: boerse))
            return
        }
        var found = await run(nil, again: true)
        for frame in frames { found += "," + (await run(frame, again: true)) }
        if found.replacingOccurrences(of: ",", with: "").isEmpty {
            say(MarketWindow.resultText("", boerse: boerse))
        }
    }

    private func fill(_ frame: WKFrameInfo?) async {
        // Nacheinander: Zwei Läufe zugleich könnten dasselbe Feld doppelt füllen.
        guard !working else {
            waiting.append(frame)
            return
        }
        working = true
        _ = await run(frame, again: false)
        working = false
        if !waiting.isEmpty { await fill(waiting.removeFirst()) }
    }

    private func run(_ frame: WKFrameInfo?, again: Bool) async -> String {
        guard let webView else { return "" }
        var payload = self.payload
        payload.again = again
        let raw: String = await withCheckedContinuation { continuation in
            webView.evaluateJavaScript(MarketWindow.script(payload), in: frame, in: .page) { result in
                continuation.resume(returning: (try? result.get()) as? String ?? "")
            }
        }
        if raw == "login" {
            if frame == nil { say(MarketWindow.resultText(raw, boerse: boerse)) }
            return raw
        }
        guard !raw.isEmpty else { return "" }
        done.formUnion(raw.split(separator: ",").map(String.init))
        say(MarketWindow.resultText(done.joined(separator: ","), boerse: boerse, payload: payload))
        return raw
    }

    private func say(_ text: String) {
        guard text != status else { return }
        status = text
        Announce.say(text)
    }

    private func present(_ question: MarketQuestion) {
        var top = webView?.window?.rootViewController
        while let next = top?.presentedViewController { top = next }
        guard let top else { return question.answer(nil) }
        let alert = UIAlertController(title: boerse.name, message: question.message, preferredStyle: .alert)
        if case .input(let suggestion) = question.kind { alert.addTextField { $0.text = suggestion } }
        if question.kind != .notice {
            alert.addAction(UIAlertAction(title: T("common.cancel"), style: .cancel) { _ in question.answer(nil) })
        }
        alert.addAction(UIAlertAction(title: T("ww.window.ok"), style: .default) { [weak alert] _ in
            question.answer(alert?.textFields?.first?.text ?? "")
        })
        top.present(alert, animated: true)
    }

    private func question(_ kind: MarketQuestion.Kind, _ message: String) async -> String? {
        await withCheckedContinuation { continuation in
            showQuestion(MarketQuestion(kind: kind, message: message) { continuation.resume(returning: $0) })
        }
    }
}

extension MarketWebHolder: WKNavigationDelegate {
    func webView(_ webView: WKWebView, didCommit navigation: WKNavigation!) {
        if webView === self.webView { frames = [] }
        googleSignIn = MarketWindow.isGoogleSignIn(host: webView.url?.host ?? "")
    }
}

extension MarketWebHolder: WKUIDelegate {
    /// Links in neuem Fenster bleiben in diesem; ein Anmelde-Fenster der Seite kommt als eigenes Blatt.
    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                 for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if navigationAction.navigationType == .linkActivated {
            webView.load(navigationAction.request)
            return nil
        }
        let view = WKWebView(frame: .zero, configuration: configuration)
        view.navigationDelegate = self
        view.uiDelegate = self
        popup = MarketPopup(webView: view)
        return view
    }

    func webViewDidClose(_ webView: WKWebView) {
        if popup?.webView === webView { popup = nil }
    }

    func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String,
                 initiatedByFrame frame: WKFrameInfo) async {
        _ = await question(.notice, message)
    }

    func webView(_ webView: WKWebView, runJavaScriptConfirmPanelWithMessage message: String,
                 initiatedByFrame frame: WKFrameInfo) async -> Bool {
        await question(.confirm, message) != nil
    }

    func webView(_ webView: WKWebView, runJavaScriptTextInputPanelWithPrompt prompt: String, defaultText: String?,
                 initiatedByFrame frame: WKFrameInfo) async -> String? {
        await question(.input(defaultText ?? ""), prompt)
    }
}

/// Meldeweg des Beobachters (hält das Fenster nicht fest). Der Inhalt der Meldung wird nicht benutzt.
@MainActor
private final class MarketMessages: NSObject, WKScriptMessageHandler {
    weak var holder: MarketWebHolder?

    init(holder: MarketWebHolder) { self.holder = holder }

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let holder, let view = message.webView, view === holder.webView else { return }
        holder.fieldsAppeared(in: message.frameInfo)
    }
}

struct MarketWebView: UIViewRepresentable {
    let url: URL
    let holder: MarketWebHolder

    func makeUIView(context: Context) -> WKWebView {
        let view = holder.makeWebView()
        holder.open(url)
        return view
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}
}

/// Zeigt ein Fenster, das die Seite selbst geöffnet hat.
private struct MarketPopupView: UIViewRepresentable {
    let webView: WKWebView

    func makeUIView(context: Context) -> WKWebView { webView }
    func updateUIView(_ uiView: WKWebView, context: Context) {}
}

struct MarketWindowView: View {
    let boerse: Boerse
    /// Beim Schließen, nur wenn etwas ausgefüllt wurde: `true` = abgeschickt, `false` = noch nicht.
    let onFinish: (Bool) -> Void
    @Environment(\.dismiss) private var dismiss
    @StateObject private var holder: MarketWebHolder
    @State private var asksSent = false

    init(boerse: Boerse, payload: MarketWindow.Payload, onFinish: @escaping (Bool) -> Void) {
        self.boerse = boerse
        self.onFinish = onFinish
        _holder = StateObject(wrappedValue: MarketWebHolder(boerse: boerse, payload: payload))
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if let url = MarketWindow.startURL(boerse.id) {
                    MarketWebView(url: url, holder: holder)
                }
                bar
            }
            .navigationTitle(boerse.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { close() }
                        .accessibilityIdentifier("marketWindowClose")
                }
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        holder.restart()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .accessibilityLabel(T("ww.window.reload"))
                }
            }
            .confirmationDialog(T("ww.window.sent.title", boerse.name), isPresented: $asksSent, titleVisibility: .visible) {
                Button(T("ww.window.sent.yes")) { finish(sent: true) }
                Button(T("ww.window.sent.no")) { finish(sent: false) }
                Button(T("ww.window.sent.back"), role: .cancel) {}
            }
            .sheet(item: $holder.popup) { popup in
                NavigationStack {
                    VStack(spacing: 0) {
                        MarketPopupView(webView: popup.webView)
                        if holder.googleSignIn { note(T("ww.window.google", boerse.name)) }
                    }
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { holder.popup = nil } }
                    }
                }
            }
        }
    }

    /// Unten nur der Stand; der Knopf ist zweitrangig, denn ausgefüllt wird von selbst.
    private var bar: some View {
        VStack(alignment: .leading, spacing: 0) {
            note(holder.googleSignIn ? T("ww.window.google", boerse.name) : holder.status ?? T("ww.window.hint", boerse.name))
            Button {
                Haptics.tick()
                Task { await holder.fillAgain() }
            } label: {
                Text(T("ww.window.fill")).multilineTextAlignment(.leading).frame(minHeight: 44)
            }
            .padding(.horizontal, 16)
            .accessibilityIdentifier("marketWindowFill")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        // Das Formular der Börse braucht den Platz: Die Leiste wächst mit, aber nicht über das halbe Fenster.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .background(.bar)
    }

    private func note(_ text: String) -> some View {
        Text(text)
            .font(.footnote)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
            .padding(.top, 12)
    }

    private func close() {
        if holder.done.isEmpty { dismiss() } else { asksSent = true }
    }

    private func finish(sent: Bool) {
        onFinish(sent)
        dismiss()
    }
}
