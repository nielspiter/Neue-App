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
        /// `true`: nur nachsehen, nichts eintragen. Antwort je Feld: „title“ (unser Wert steht da), „!title“ (Feld da, aber leer
        /// oder von der Seite nicht übernommen), „?title“ (der Nutzer hat etwas Eigenes eingetragen).
        var check = false
        /// `true`: In diesem Fenster stand schon ein Feld mit unserem Wert (Schritt 2 hat oft nur noch den Preis).
        var started = false
        /// `true`: Es gibt keinen Preis, und das ist keine Absicht („Ohne Preis“, „Zu verschenken“). Das Fenster nennt ihn dann
        /// als offen, bis der Nutzer im Formular selbst einen einträgt.
        var priceOpen = false
        /// So viele Fotos hat das Teil; `photos` ist auf `maxPhotos` begrenzt.
        var photoTotal = 0
    }

    /// So lange (Sekunden) wartet das Fenster auf eine Antwort der Seite; danach gilt der Versuch als gescheitert.
    static let patience: Double = 12
    /// Das Ausfüllen wird nach dem Laden, nach einem Seitenwechsel und nach einem Fehler in diesen Abständen (Sekunden) wiederholt,
    /// bis etwas eingetragen ist. Danach meldet sich nur noch der Beobachter.
    static let tries: [Double] = [0.4, 1, 2, 4, 8]
    /// So oft lädt das Fenster eine abgestürzte Seite von selbst neu, bevor es das sagt.
    static let maxCrashReloads = 2

    /// Warum im Fenster gerade nichts zu sehen ist.
    enum Problem: Equatable {
        case offline
        case failed

        var titleKey: String { self == .offline ? "ww.window.offline.title" : "ww.window.failed.title" }
        var bodyKey: String { self == .offline ? "ww.window.offline.body" : "ww.window.failed.body" }

        /// `nil` = kein Ladefehler (abgebrochen, weil schon die nächste Seite lädt, oder Download statt Seite).
        static func of(_ error: Error) -> Problem? {
            let error = error as NSError
            if error.domain == "WebKitErrorDomain", error.code == 102 || error.code == 204 { return nil }
            guard error.domain == NSURLErrorDomain else { return .failed }
            switch error.code {
            case NSURLErrorCancelled: return nil
            case NSURLErrorNotConnectedToInternet, NSURLErrorNetworkConnectionLost, NSURLErrorDataNotAllowed,
                 NSURLErrorInternationalRoamingOff: return .offline
            default: return .failed
            }
        }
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
                       condition: value(.condition), priceKind: value(.priceKind), location: value(.location),
                       photoTotal: photos.count)
    }

    /// "28 €" → "28", "12,50 €" → "12,50", "1.299 €" → "1299"; ohne eindeutigen Betrag leer (dann trägt ihn der Nutzer ein).
    static func priceDigits(_ text: String, locale: Locale = .current) -> String {
        guard let value = Selling.parsePrice(text, locale: locale) else { return "" }
        return BoerseAssistant.priceCopyText(value)
    }

    /// Ausfüll-Skript für die Seite. Füllt nur sichtbare, leere Felder des Einstell-Formulars; Suchfelder, Kopf- und
    /// Fußbereich und jede Seite mit Passwort-Feld bleiben unberührt. Nichts wird angetippt oder abgeschickt.
    /// Antwort: „login“ (erst anmelden) oder die Felder, die danach mit unserem Wert dastehen, mit Komma getrennt. Ob sie auch
    /// stehen bleiben, sagt erst der zweite Blick (`check`): Manche Seiten leeren alles, sobald ihr eigenes Programm startet.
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
      var used = [], done = [], html = document.documentElement;
      /* Die Seite hat Felder geleert / zeigt ein neues, leeres Formular: Dann sind auch die Fotos weg. */
      var wiped = false, fresh = false;
      var REFILLS = 3;
      function count(e, name){ return parseInt(e.getAttribute(name), 10) || 0; }
      /* Programm der Seite, das dieses Feld führt (React, Vue, Angular, Svelte). */
      function led(e){
        return Object.getOwnPropertyNames(e).concat(Object.getOwnPropertySymbols(e).map(String))
          .some(function(k){ return /^(Symbol\()?(__react|_valueTracker|__vue|__vnode|_vei|_assign|__ngContext|__zone_symbol|__svelte)/.test(k); });
      }
      /* Von uns gefüllt, bevor das Programm der Seite da war: Es kennt unseren Wert nicht, obwohl er sichtbar ist. */
      function missed(e){ return !!e.getAttribute('data-ww-frei') && led(e); }
      function mark(e){ if (led(e)) e.removeAttribute('data-ww-frei'); else e.setAttribute('data-ww-frei', '1'); }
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
      /* Vom Nutzer getippt oder geleert: nicht noch einmal von selbst. Von der Seite geleert: höchstens dreimal nachfüllen. */
      function mine(e){ return !p.again && (!!e.getAttribute('data-ww-nutzer') || count(e, 'data-ww') > REFILLS); }
      /* Sicher unser Preis, von der Seite verstümmelt (12,50 → 1250 oder 12); nie etwas, das der Nutzer angefasst hat. */
      function garbled(name, e, now, v){
        if (name !== 'price' || !now || !e.getAttribute('data-ww') || e.getAttribute('data-ww-nutzer') || fits(name, now, v)) return false;
        return now.replace(/\D/g, '') === v.replace(/\D/g, '') || number(now) === Math.floor(number(v));
      }
      function put(name, e, v){
        used.push(e);
        /* Was der Nutzer selbst angefasst hat, bleibt, auch wenn das Programm der Seite später startet. */
        var now = plain(get(e));
        var broken = garbled(name, e, now, v);
        if (broken && !p.check) { set(e, ''); e.setAttribute('data-ww-nein', '1'); now = ''; }
        var blank = broken || empty(name, now), ours = !blank && fits(name, now, v);
        var lost = ours && missed(e) && !e.getAttribute('data-ww-nutzer');
        if (blank && !broken && !e.getAttribute('data-ww-nein') && !e.getAttribute('data-ww-nutzer')) {
          if (e.getAttribute('data-ww')) wiped = true;
          else if ((name === 'title' || name === 'description') && (html.getAttribute('data-ww-felder') || '').split(' ').indexOf(name) >= 0) fresh = true;
        }
        if (p.check) { done.push((ours && !lost ? '' : (blank || ours ? '!' : '?')) + name); return; }
        if (!blank && !ours) return;
        if ((blank || lost) && !mine(e) && !(e.getAttribute('data-ww-nein') && !p.again)) {
          var limit = e.maxLength > 0 ? e.maxLength : 0;
          var out = limit && v.length > limit ? v.slice(0, limit) : v;
          if (name === 'price' && e.type === 'number') out = v.replace(',', '.');
          e.setAttribute('data-ww', p.again ? 1 : count(e, 'data-ww') + 1);
          /* Erst leeren, sonst merkt das Programm der Seite keine Änderung. */
          if (lost) set(e, '');
          set(e, out);
          /* Nimmt das Feld den Betrag so nicht an, die andere Schreibweise; geht auch die nicht, leeren statt falsch stehen lassen. */
          if (name === 'price') {
            if (!fits(name, get(e), v)) set(e, out.indexOf(',') < 0 ? out.replace('.', ',') : out.replace(',', '.'));
            if (fits(name, get(e), v)) e.removeAttribute('data-ww-nein');
            else if (!empty(name, plain(get(e)))) { set(e, ''); e.setAttribute('data-ww-nein', '1'); }
          }
          mark(e);
        }
        if (fits(name, get(e), v)) {
          done.push(name);
          var names = (html.getAttribute('data-ww-felder') || '').split(' ').filter(Boolean);
          if (names.indexOf(name) < 0) html.setAttribute('data-ww-felder', names.concat(name).join(' '));
        }
      }
      /* Überschrift der Gruppe, in der ein Feld steht („Versand“ über „Preis“). */
      function group(e){
        var g = e.closest('fieldset, [role=group], section'); if (!g) return '';
        var h = Array.prototype.find.call(g.children, function(c){ return /^(LEGEND|H[1-6])$/.test(c.tagName); });
        return ((g.getAttribute('aria-label') || '') + ' ' + (h ? h.textContent : '')).trim().toLowerCase();
      }
      var SHIPPING = /versand|liefer|shipping|delivery|livraison|expédition|envío|envio|spedizione|verzend|wysyłk|dostaw|portes/;
      var PRICE = /(^|[^a-zäöü])(preis|price|prix|precio|prezzo|preço|prijs|cena)/;
      /* Teil einer Spanne (Preisfilter „von/bis“), nie der Preis eines Inserats. */
      function range(e){
        var word = '(von|bis|min|max|minimum|maximum|minimal|maximal|from|to|until|desde|hasta|od|do|van|tot|até)';
        var id = ((e.getAttribute('name') || '') + ' ' + e.id).replace(/([a-z])([A-Z])/g, '$1 $2').toLowerCase();
        if (new RegExp('(^|[^a-zäöü])' + word + '($|[^a-zäöü])').test(id)) return true;
        return [e.getAttribute('placeholder'), label(e) || before(e)].some(function(t){
          t = (t || '').toLowerCase().trim();
          return new RegExp('^(' + word + '|de|à|a|da)[.:]?( ?(€|eur|chf|zł))?$').test(t) || new RegExp('^' + word + '[^a-zäöü]').test(t)
            || new RegExp('[^a-zäöü]' + word + '[.:]?( ?[(]?(€|eur|chf|zł)[)]?)?$').test(t);
        });
      }
      function fill(name, words, not, v, accept){
        /* Ohne eigenen Preis nur nachsehen, ob der Nutzer selbst einen eingetragen hat. */
        if (!v && !(name === 'price' && p.check && p.priceOpen)) return;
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
      fill('description', [/beschreib|descri|opis|omschrijving/, /details|anzeigentext|body/, /tell (buyers|people|us)|erzähl/], /titel|title|nachricht|message|kommentar|comment|bewertung|review/, p.description, long);
      /* Foto-Feld des Inserats; nicht die Bildsuche, das Profilbild oder ein Anhang im Chat. */
      var picks = all('input[type=file]').filter(function(f){
        var t = text(f);
        return !outside(f) && !/avatar|profil|such|search|nachricht|message|chat|anhang|attach/i.test(t)
          && !f.disabled && (/image/.test(f.accept) || !/pdf|video/i.test(f.accept + ' ' + t));
      });
      /* Nur in einem Einstell-Formular: Ohne Titel-, Beschreibungs- oder Foto-Feld ist „Preis“ meist ein Filter oder ein Gebot. */
      var here = used.length > 0 || picks.length > 0 || !!html.getAttribute('data-ww-felder');
      if (here || p.started) fill('price', [/preis|price|prix|precio|prezzo|preço|prijs|cena/], /versand|shipping|mindest|minimum|sofort-kaufen-rabatt|original|neupreis|vorschlag|gebot|(your|make an?) offer/, p.price,
        function(e){ return e.tagName === 'INPUT' && !range(e) && !(SHIPPING.test(group(e)) && !PRICE.test(group(e))); });
      if (here) fill('location', [/postleitzahl|plz|zip|postal/], /straße|street/, /^\d{4,5}$/.test(p.location || '') ? p.location : '', function(e){ return e.tagName === 'INPUT'; });
      function choose(name, words, v){
        if (!v) return;
        var e = all('select').filter(function(s){ return !s.disabled && shown(s) && !outside(s); })
          .find(function(s){ return (p.ids && p.ids[name] && s.id === p.ids[name]) || words.test(text(s)) || (!label(s) && words.test(before(s))); });
        if (!e) return;
        var o = Array.prototype.find.call(e.options, function(o){ return !o.disabled && plain(o.textContent).toLowerCase() === plain(v).toLowerCase(); });
        if (!o) return;
        if (p.check) { done.push((e.value !== o.value ? '?' : (missed(e) ? '!' : '')) + name); return; }
        /* Eine Wahl des Nutzers bleibt, auch beim Tipp auf den Knopf. */
        if (e.getAttribute('data-ww-nutzer') && e.value) return;
        if ((e.value !== o.value || missed(e)) && !mine(e)) { e.setAttribute('data-ww', p.again ? 1 : count(e, 'data-ww') + 1); set(e, o.value); mark(e); }
        if (e.value === o.value) done.push(name);
      }
      if (here || p.started) choose('condition', /zustand|condition|état|estado|condizione|staat|stan/, p.condition);
      if (here || p.started) choose('priceKind', /preisart|preistyp|price.?type/, p.priceKind);
      /* Fotos je Formular nur einmal: Viele Seiten tauschen das Foto-Feld nach dem Hochladen aus, sonst kämen sie doppelt. Auch der
         Knopf schickt sie nur noch einmal, wenn sie nachweislich weg sind; während des Hochladens zeigt manche Seite noch nichts.
         Als eingetragen gelten sie nur, wenn sie im Feld stehen oder die Seite seitdem mehr Bilder zeigt. */
      if (p.photos && p.photos.length) {
        var places = picks.map(function(f){ var n = f; for (var i = 0; i < 4 && n.parentElement && n.parentElement.tagName !== 'BODY'; i++) n = n.parentElement; return n; });
        var pictures = all('img, canvas, [style*="background-image"]').filter(function(e){
          var src = (e.getAttribute('src') || '') + (e.getAttribute('style') || '');
          return shown(e) && (/blob:|data:image/.test(src) || !!e.closest('form') || places.some(function(n){ return n.contains(e); }));
        }).length;
        var given = count(html, 'data-ww-fotos'), old = all('input[type=file][data-ww-foto]')[0];
        var seen = given > 0 && pictures > count(html, 'data-ww-bilder');
        var held = !!old && old.files.length > 0 && !missed(old) && !wiped && !fresh;
        var gone = given > 0 && !seen && (fresh || wiped || (!!old && missed(old)));
        if (given && (seen || held)) { done.push('photos'); if (p.check) done.push('#' + count(html, 'data-ww-fotozahl')); }
        else if (p.check) { if (given || picks.length) done.push('!photos'); }
        else if (picks.length && (!given || (gone && (p.again || given <= REFILLS)))) try {
          var file = picks[0], dt = new DataTransfer();
          (file.multiple ? p.photos : p.photos.slice(0, 1)).forEach(function(b, i){
            var bin = atob(b), arr = new Uint8Array(bin.length);
            for (var j = 0; j < bin.length; j++) arr[j] = bin.charCodeAt(j);
            dt.items.add(new File([arr], 'foto-' + (i + 1) + '.jpg', {type: 'image/jpeg'}));
          });
          file.files = dt.files;
          if (file.files.length) {
            html.setAttribute('data-ww-bilder', pictures);
            html.setAttribute('data-ww-fotos', p.again ? 1 : given + 1);
            html.setAttribute('data-ww-fotozahl', file.files.length);
            file.setAttribute('data-ww-foto', '1');
            ['input', 'change'].forEach(function(t){ fire(file, t); });
            mark(file);
            done.push('photos');
          }
        } catch (e) {}
      }
      return done.join(',');
    }
    """#

    /// Beobachter in jedem Rahmen der Seite: meldet nur „hier sind (neue) Felder“ (`felder`) und „der Nutzer hat selbst etwas
    /// eingetragen“ (`eingabe`, nicht bei Anmeldung und Suche), nie Inhalte. So füllt das Fenster auch
    /// Formulare, die erst nach der Anmeldung, spät oder im nächsten Schritt erscheinen. Höchstens alle 500 ms.
    static let watchFunction = #"""
    (function(){
      if (window.wwWatch) return; window.wwWatch = true;
      var EDIT = 'input:not([type=hidden]), textarea, select, [contenteditable]:not([contenteditable=false])';
      var seen = [], last = '', wait = null;
      var watch = {childList: true, subtree: true, attributes: true, attributeFilter: ['class', 'style', 'hidden', 'disabled', 'aria-hidden', 'data-ww']};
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
      var told = false;
      function tell(f){
        if (told || !f.matches('input, textarea, select, [contenteditable]')) return;
        if (/^(password|email|search|checkbox|radio|button|submit)$/.test(f.type || '') || /username|email/.test(f.autocomplete || '')) return;
        if (f.closest('[role=search], header, footer, nav') || /such|search|email|user|login/i.test((f.name || '') + ' ' + f.id)) return;
        if (document.querySelector('input[type=password]')) return;
        told = true;
        window.webkit.messageHandlers.wwFormular.postMessage('eingabe');
      }
      ['keydown', 'paste', 'cut', 'change'].forEach(function(t){
        document.addEventListener(t, function(e){
          var f = e.isTrusted && e.composedPath()[0];
          if (!f || !f.setAttribute || (t === 'keydown' && /^(Tab|Shift|Control|Alt|Meta|Arrow.*|Escape)$/.test(e.key))) return;
          f.setAttribute('data-ww-nutzer', '1');
          tell(f);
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
    /// `lost`: Felder, die da sind, aber leer blieben; `own`: Felder mit eigenem Text des Nutzers (weder eingetragen noch offen).
    /// `photos`: so viele Fotos stehen wirklich im Formular; sind es weniger, als das Teil hat, steht das dabei.
    static func resultText(_ raw: String, boerse: Boerse, payload: Payload? = nil, lost: Set<String> = [], own: Set<String> = [],
                           photos: Int = 0) -> String {
        if raw == "login" { return T("ww.window.login", boerse.name) }
        let done = Set(raw.split(separator: ",").map(String.init))
        let filled = reported.filter { done.contains($0.id) }.map { field -> String in
            guard field.id == "photos", let total = payload?.photoTotal, photos > 0, photos < total else { return T(field.name) }
            return T("ww.window.photosPart", photos, total)
        }
        let missing = wanted(payload).subtracting(done).subtracting(own)
        let open = reported.filter { missing.contains($0.id) }.map { T($0.name) }
        let openText = open.isEmpty ? nil : T("ww.window.missing", open.joined(separator: ", "))
        guard !filled.isEmpty else {
            if !lost.isEmpty, let openText { return openText }
            return T("ww.window.none", boerse.name)
        }
        return [T("ww.window.filled", filled.joined(separator: ", ")), openText].compactMap { $0 }.joined(separator: " ")
    }

    /// Die zwei Zeilen unter dem Formular: was eingetragen ist und was noch offen ist. Die Kategorie wählt immer der Nutzer.
    struct Report: Equatable {
        var filled: String?
        var next: String
    }

    /// `nil`: Es steht nichts da und nichts fehlt erkennbar, dann gilt der Satz aus `resultText`.
    static func report(done: Set<String>, boerse: Boerse, payload: Payload, lost: Set<String> = [], own: Set<String> = [], photos: Int = 0) -> Report? {
        let filled = reported.filter { done.contains($0.id) }.map { field -> String in
            field.id == "photos" && photos > 0 && photos < payload.photoTotal ? T("ww.window.photosPart", photos, payload.photoTotal) : T(field.name)
        }
        guard !filled.isEmpty || !lost.isEmpty else { return nil }
        let missing = wanted(payload).subtracting(done).subtracting(own)
        var open = reported.filter { missing.contains($0.id) }.map { T($0.name) }
        if boerse.fields.contains(.category) { open.append(BoerseAssistant.fieldName(.category)) }
        return Report(filled: filled.isEmpty ? nil : filled.joined(separator: ", "),
                      next: open.isEmpty ? T("show.publish.note") : T("ww.window.next", open.joined(separator: ", ")))
    }

    /// Antwort des zweiten Blicks (`check`), zerlegt: unser Wert steht da, Feld leer, eigener Text des Nutzers.
    struct Stand: Equatable {
        var kept: Set<String> = []
        var lost: Set<String> = []
        var own: Set<String> = []
        /// Fotos, die im Formular stehen (0 = unbekannt).
        var photos = 0

        init(_ raw: String) {
            for part in raw.split(separator: ",").map(String.init) where part != "login" {
                switch part.first {
                case "#": photos = max(photos, Int(part.dropFirst()) ?? 0)
                case "!": lost.insert(String(part.dropFirst()))
                case "?": own.insert(String(part.dropFirst()))
                default: kept.insert(part)
                }
            }
            // Mehrere Rahmen: Es zählt der, in dem unser Wert steht.
            lost.subtract(kept)
            own.subtract(kept.union(lost))
        }

        var isEmpty: Bool { kept.isEmpty && lost.isEmpty && own.isEmpty }
    }

    /// Nach so vielen Sekunden (jeweils nach dem vorigen Blick) wird nachgesehen, ob die Werte noch dastehen.
    static let looks: [Double] = [1.5, 2.5, 4]

    /// Was wir mitgeben und deshalb im Formular stehen soll (nur die vier Hauptfelder).
    static func wanted(_ payload: Payload?) -> Set<String> {
        guard let payload else { return [] }
        var out: Set<String> = []
        // Der Titel gehört immer dazu: Fehlte er schon in unseren Daten, soll das auffallen.
        out.insert("title")
        if !payload.description.isEmpty { out.insert("description") }
        if !payload.price.isEmpty || payload.priceOpen { out.insert("price") }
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
    /// Dasselbe in zwei Zeilen, solange der Stand vom Ausfüllen kommt.
    @Published private(set) var report: MarketWindow.Report?
    /// Felder, die beim letzten Blick (frühestens 1,5 s nach dem Ausfüllen) noch mit unserem Wert dastanden; Felder früherer
    /// Schritte des Formulars bleiben dabei. Leert die Seite ein Feld, fällt es hier wieder heraus.
    @Published private(set) var done: Set<String> = []
    /// Etwas wurde ausgefüllt oder der Nutzer hat auf einer Seite der Börse selbst etwas eingetragen: beim Schließen fragen.
    @Published private(set) var worthAsking = false
    @Published var popup: MarketPopup?
    @Published private(set) var googleSignIn = false

    /// Zeigt eine Rückfrage der Seite; in Tests ersetzt.
    lazy var showQuestion: (MarketQuestion) -> Void = { [weak self] in self?.present($0) }

    /// Die Seite ist nicht da (kein Netz, Ladefehler, abgestürzt): statt eines weißen Fensters eine Meldung mit „Nochmal laden“.
    @Published private(set) var problem: MarketWindow.Problem?
    /// Das Ausfüllen kam mehrmals nicht durch; die Meldung und der Knopf sagen es.
    @Published private(set) var fillFailed = false
    /// Die erste Seite lädt noch.
    @Published private(set) var loading = false

    /// Was zuletzt geöffnet wurde (für „Nochmal laden“ und nach einem Absturz der Seite).
    private enum Source {
        case address(URL)
        /// Nachgebautes Formular (Belegbild, Tests).
        case html(String, URL)
    }

    private var source: Source?
    private var frames: [WKFrameInfo] = []
    private var working = false
    private var waiting: [WKFrameInfo?] = []
    private var own: Set<String> = []
    private var looking: Task<Void, Never>?
    private var looksLeft: [Double] = []
    private var seeking: Task<Void, Never>?
    /// Zählt jedes Neuladen; Antworten der vorigen Seite gelten nicht mehr.
    private var round = 0
    private var crashes = 0
    /// Eine Seite ist zu sehen (auch wenn die nächste gerade nicht lädt).
    private var showsPage = false
    private var addressWatch: NSKeyValueObservation?
    /// Nur für Tests: So viele Antworten der Seite gehen verloren.
    var lostAnswers = 0
    /// Verlauf in Stichworten, nur im Arbeitsspeicher: ohne Inhalte und Adressen, für die Fehlersuche in Tests.
    private(set) var log: [String] = []

    init(boerse: Boerse, payload: MarketWindow.Payload) {
        self.boerse = boerse
        self.payload = payload
    }

    var filledAll: Bool { MarketWindow.wanted(payload).isSubset(of: done) }

    private func note(_ event: String) {
        log.append(event)
        if log.count > 60 { log.removeFirst() }
    }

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
        // Viele Seiten wechseln den Schritt, ohne neu zu laden; dann ändert sich nur die Adresse.
        addressWatch = view.observe(\.url) { [weak self] _, _ in
            Task { @MainActor in self?.addressChanged() }
        }
        return view
    }

    func open(_ url: URL) {
        // Nur für die Belegbilder (`-shotOffers window | offline`): nachgebautes Formular statt der echten Seite, oder keine Seite.
        switch TaskShots.offers {
        case "window": open(html: TaskShots.sampleForm, base: url)
        case "offline": problem = .offline
        default:
            source = .address(url)
            load()
        }
    }

    /// Nachgebautes Formular unter der Adresse einer Börse (Belegbild, Tests).
    func open(html: String, base: URL) {
        source = .html(html, base)
        load()
    }

    private func load() {
        guard let source else { return }
        note("laden")
        problem = nil
        loading = true
        showsPage = false
        switch source {
        case .address(let url): webView?.load(URLRequest(url: url))
        case .html(let html, let base): webView?.loadHTMLString(html, baseURL: base)
        }
    }

    /// Alles vergessen, was zur bisherigen Seite gehört. Läuft noch ein Versuch, zählt seine Antwort nicht mehr.
    private func forgetPage() {
        round += 1
        looking?.cancel()
        looking = nil
        looksLeft = []
        seeking?.cancel()
        seeking = nil
        working = false
        waiting = []
        frames = []
        done = []
        own = []
        status = nil
        report = nil
        fillFailed = false
        googleSignIn = false
    }

    /// „Seite neu laden“: von vorn, auch die gemerkten Schritte. Ob beim Schließen gefragt wird, bleibt (G7): Vielleicht hat der
    /// Nutzer gerade abgeschickt.
    func restart() {
        forgetPage()
        crashes = 0
        if let url = MarketWindow.startURL(boerse.id) { open(url) }
    }

    /// „Nochmal laden“ nach einem Fehler: dieselbe Seite. Ob beim Schließen gefragt wird, bleibt.
    func loadAgain() {
        forgetPage()
        crashes = 0
        if source == nil { restart() } else { load() }
    }

    /// Ladefehler der Hauptseite (nicht der Anmelde-Fenster).
    private func loadFailed(_ error: Error) {
        guard let problem = MarketWindow.Problem.of(error) else { return }
        note("Ladefehler \((error as NSError).code)")
        // „Nochmal laden“ holt die Seite, an der es hing, nicht wieder die erste.
        if case .address? = source, let failed = (error as NSError).userInfo[NSURLErrorFailingURLErrorKey] as? URL { source = .address(failed) }
        loading = false
        // Der nächste Schritt lädt nicht, das Formular davor steht noch da: nicht verdecken, nur sagen.
        if showsPage, worthAsking { return say(T(problem.bodyKey, boerse.name)) }
        seeking?.cancel()
        self.problem = problem
        Announce.say(T(problem.titleKey))
    }

    /// Der Beobachter meldet: Der Nutzer hat selbst etwas in ein Formular eingetragen (nicht was; nicht bei Anmeldung und Suche).
    fileprivate func userTyped(in frame: WKFrameInfo) {
        guard MarketWindow.allowsFilling(host: frame.securityOrigin.host, boerse: boerse.id) else { return }
        worthAsking = true
    }

    /// Der Beobachter meldet Felder in diesem Rahmen.
    fileprivate func fieldsAppeared(in frame: WKFrameInfo) {
        guard MarketWindow.allowsFilling(host: frame.securityOrigin.host, boerse: boerse.id) else { return }
        note("Felder")
        let target: WKFrameInfo? = frame.isMainFrame ? nil : frame
        if let target { frames = Array((frames + [target]).suffix(12)) }
        Task {
            // Kam die Antwort nicht durch, nicht auf die nächste Änderung der Seite warten: selbst noch einmal versuchen.
            let answer = await fill(target)
            if answer == .failed { seek() }
        }
    }

    /// Seitenwechsel innerhalb der Seite.
    private func addressChanged() {
        guard let webView, webView.url != nil else { return }
        googleSignIn = MarketWindow.isGoogleSignIn(host: webView.url?.host ?? "")
        seek()
    }

    private var mayFill: Bool { problem == nil && MarketWindow.allowsFilling(host: webView?.url?.host ?? "", boerse: boerse.id) }

    /// Ausfüllen anstoßen, auch ohne Meldung des Beobachters, und wiederholen, bis etwas eingetragen ist (`MarketWindow.tries`).
    /// Ausgelöst nach dem Laden, nach einem Seitenwechsel und nach einem gescheiterten Versuch; ein neuer Anlass beginnt von vorn.
    private func seek() {
        seeking?.cancel()
        seeking = Task { [weak self] in
            var failures = 0
            for pause in MarketWindow.tries {
                try? await Task.sleep(for: .seconds(pause))
                guard !Task.isCancelled, let self, self.mayFill else { return }
                let answer = await self.fillEverywhere()
                guard !Task.isCancelled else { return }
                switch answer {
                case .filled:
                    self.fillFailed = false
                    return
                case .failed: failures += 1
                case .nothing: failures = 0
                }
            }
            guard let self, failures >= 2 else { return }
            self.fillFailed = true
            self.say(T("ww.window.trouble"))
        }
    }

    /// Tipp auf den Knopf: alle Rahmen noch einmal, auch Felder, die der Nutzer geleert hat (nie, was er eingetragen hat).
    func fillAgain() async {
        guard MarketWindow.allowsFilling(host: webView?.url?.host ?? "", boerse: boerse.id) else {
            say(MarketWindow.resultText("", boerse: boerse))
            return
        }
        fillFailed = false
        let started = round
        var answers = [await run(nil, .again)]
        for frame in frames { answers.append(await run(frame, .again)) }
        guard started == round else { return }
        if answers.contains(where: { $0.map { !$0.isEmpty } ?? false }) { return }
        // Nichts eingetragen: Entweder ist hier kein Formular, der Nutzer hat alles selbst ausgefüllt, oder die Seite antwortet nicht.
        if await look() { return }
        guard started == round else { return }
        if answers[0] == nil {
            fillFailed = true
            say(T("ww.window.trouble"))
        } else {
            say(MarketWindow.resultText("", boerse: boerse))
        }
    }

    private enum Answer: Equatable { case filled, nothing, failed }

    private func fillEverywhere() async -> Answer {
        var result = await fill(nil)
        for frame in frames {
            let inside = await fill(frame)
            if inside == .filled { result = .filled }
        }
        return result
    }

    /// Nacheinander: Zwei Läufe zugleich könnten dasselbe Feld doppelt füllen.
    @discardableResult
    private func fill(_ frame: WKFrameInfo?) async -> Answer {
        guard !working else {
            waiting.append(frame)
            return .nothing
        }
        let started = round
        working = true
        let raw = await run(frame, .fill)
        guard started == round else { return .nothing }
        working = false
        await fillWaiting()
        guard let raw else { return .failed }
        return raw.isEmpty || raw == "login" ? .nothing : .filled
    }

    private func fillWaiting() async {
        guard !working, !waiting.isEmpty else { return }
        // Mehrere Meldungen derselben Hauptseite brauchen nur einen Lauf.
        let next = waiting.removeFirst()
        if next == nil { waiting.removeAll { $0 == nil } }
        let answer = await fill(next)
        if answer == .failed, next == nil { seek() }
    }

    private enum Mode { case fill, again, refill, check }

    /// Führt das Skript aus. `nil`: Die Seite hat nicht geantwortet (Fehler oder keine Antwort in `MarketWindow.patience`).
    private func answer(_ script: String, in frame: WKFrameInfo?) async -> String? {
        guard let webView else { return nil }
        guard lostAnswers == 0 else {
            lostAnswers -= 1
            return nil
        }
        return await withCheckedContinuation { continuation in
            let once = MarketAnswer(continuation)
            webView.evaluateJavaScript(script, in: frame, in: .page) { result in
                once.give((try? result.get()) as? String)
            }
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(MarketWindow.patience))
                once.give(nil)
            }
        }
    }

    /// Füllt aus (oder sieht nur nach). Gemeldet wird hier nur die Anmeldung; „Eingetragen“ sagt erst `look`.
    private func run(_ frame: WKFrameInfo?, _ mode: Mode) async -> String? {
        var payload = self.payload
        payload.again = mode == .again
        payload.check = mode == .check
        payload.started = !done.isEmpty
        // Beim Nachsehen zählt nur, dass es Fotos gibt; sie selbst gehen nicht jedes Mal mit.
        if mode == .check { payload.photos = payload.photos.map { _ in "" } }
        let started = round
        let raw = await answer(MarketWindow.script(payload), in: frame)
        guard started == round else { return "" }
        guard let raw else {
            note("keine Antwort")
            return nil
        }
        note("\(mode): \(raw)")
        if raw == "login" {
            if frame == nil { say(MarketWindow.resultText(raw, boerse: boerse)) }
            return raw
        }
        if mode == .fill || mode == .again {
            if !raw.isEmpty { worthAsking = true }
            // Auch ohne Treffer, wenn vorher etwas dastand: Die Meldung soll zum jetzigen Stand passen.
            if !raw.isEmpty || !done.isEmpty { keepLooking() }
        }
        return raw
    }

    /// Manche Seiten leeren die Felder wieder, sobald ihr eigenes Programm läuft: mehrmals nachsehen, bei Bedarf nachfüllen.
    /// Ändert sich die Seite inzwischen, beginnt die Reihe von vorn, ohne den laufenden Blick abzubrechen: Auf einer Seite, die
    /// sich ständig ändert, käme sonst nie einer zustande.
    private func keepLooking() {
        looksLeft = MarketWindow.looks
        guard looking == nil else { return }
        looking = Task { [weak self] in
            while !Task.isCancelled, let pause = self?.nextLook() {
                try? await Task.sleep(for: .seconds(pause))
                guard !Task.isCancelled, let self else { return }
                _ = await self.look()
            }
            if !Task.isCancelled { self?.looking = nil }
        }
    }

    private func nextLook() -> Double? { looksLeft.isEmpty ? nil : looksLeft.removeFirst() }

    /// Setzt `done` und die Meldung nach dem jetzigen Stand der Seite; `false`, wenn hier keines unserer Felder ist.
    private func look() async -> Bool {
        let started = round
        var raw = await run(nil, .check) ?? ""
        for frame in frames { raw += "," + (await run(frame, .check) ?? "") }
        guard !Task.isCancelled, started == round else { return true }
        let stand = MarketWindow.Stand(raw)
        guard !stand.isEmpty else { return false }
        done = done.subtracting(stand.lost).subtracting(stand.own).union(stand.kept)
        own = own.subtracting(stand.kept).subtracting(stand.lost).union(stand.own)
        fillFailed = false
        say(MarketWindow.resultText(done.joined(separator: ","), boerse: boerse, payload: payload, lost: stand.lost, own: own,
                                    photos: stand.photos),
            report: MarketWindow.report(done: done, boerse: boerse, payload: payload, lost: stand.lost, own: own, photos: stand.photos))
        // Das Skript füllt höchstens dreimal nach und nie, was der Nutzer selbst geleert hat.
        if !stand.lost.isEmpty { await refill() }
        return true
    }

    /// Ohne neuen Zeitplan (sonst sähe das Fenster ewig nach); der nächste Blick prüft das Ergebnis.
    private func refill() async {
        guard !working else { return }
        let started = round
        working = true
        _ = await run(nil, .refill)
        for frame in frames { _ = await run(frame, .refill) }
        guard started == round else { return }
        working = false
        await fillWaiting()
    }

    private func say(_ text: String, report: MarketWindow.Report? = nil) {
        self.report = report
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
        googleSignIn = MarketWindow.isGoogleSignIn(host: webView.url?.host ?? "")
        guard webView === self.webView else { return }
        frames = []
        loading = false
        showsPage = true
        problem = nil
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        guard webView === self.webView else { return }
        note("geladen")
        seek()
    }

    /// Schon der Anfang der Seite kam nicht (kein Netz, Adresse nicht erreichbar).
    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        if webView === self.webView { loadFailed(error) }
    }

    /// Mitten im Laden abgebrochen. Steht schon etwas im Formular, bleibt die Seite sichtbar.
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        guard webView === self.webView, !worthAsking else { return }
        loadFailed(error)
    }

    /// iOS hat das Programm der Seite beendet (zu wenig Speicher, Absturz): Das Fenster wäre weiß und nichts ginge mehr.
    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        guard webView === self.webView else {
            popup = nil
            return
        }
        note("Seite abgestürzt")
        crashes += 1
        forgetPage()
        if crashes <= MarketWindow.maxCrashReloads {
            // Bei einer echten Seite dort weiter, wo der Nutzer war.
            if case .address? = source, let url = webView.url { source = .address(url) }
            load()
        } else {
            loading = false
            problem = .failed
            Announce.say(T(MarketWindow.Problem.failed.titleKey))
        }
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

/// Antwort der Seite, genau einmal: das Ergebnis des Skripts oder, wenn keines kommt, `nil` nach Ablauf der Wartezeit.
private final class MarketAnswer {
    private var continuation: CheckedContinuation<String?, Never>?

    init(_ continuation: CheckedContinuation<String?, Never>) { self.continuation = continuation }

    func give(_ text: String?) {
        let waiting = continuation
        continuation = nil
        waiting?.resume(returning: text)
    }
}

/// Webdaten des Fensters (Anmeldungen, Cookies, Zwischenspeicher der Börsen). „Alle Daten löschen“ entfernt sie mit.
enum MarketWebData {
    @MainActor
    static func clear(_ store: WKWebsiteDataStore = .default(), then: @escaping () -> Void = {}) {
        store.removeData(ofTypes: WKWebsiteDataStore.allWebsiteDataTypes(), modifiedSince: .distantPast, completionHandler: then)
    }
}

/// Meldeweg des Beobachters (hält das Fenster nicht fest). Nur die Art der Meldung zählt.
@MainActor
private final class MarketMessages: NSObject, WKScriptMessageHandler {
    weak var holder: MarketWebHolder?

    init(holder: MarketWebHolder) { self.holder = holder }

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let holder, let view = message.webView, view === holder.webView else { return }
        if message.body as? String == "eingabe" {
            holder.userTyped(in: message.frameInfo)
        } else {
            holder.fieldsAppeared(in: message.frameInfo)
        }
    }
}

struct MarketWebView: UIViewRepresentable {
    let url: URL
    let holder: MarketWebHolder

    func makeUIView(context: Context) -> WKWebView {
        let view = holder.makeWebView()
        // Nach diesem Aufbau: Hier dürfte sich der angezeigte Zustand noch nicht ändern.
        Task { @MainActor in holder.open(url) }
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
    /// Foto des Teils, steht statt eines leeren Fensters, wenn die Seite nicht lädt.
    let photo: Data?
    /// Zum ersten Mal steht etwas im Formular (ausgefüllt oder selbst eingetragen).
    let onFilled: () -> Void
    /// Beim Schließen, nur wenn etwas ausgefüllt oder selbst eingetragen wurde: `true` = online, `false` = noch nicht.
    let onFinish: (Bool) -> Void
    @Environment(\.dismiss) private var dismiss
    @StateObject private var holder: MarketWebHolder
    @State private var asks = false
    @State private var answer: Bool?

    init(boerse: Boerse, payload: MarketWindow.Payload, photo: Data? = nil, onFilled: @escaping () -> Void = {},
         onFinish: @escaping (Bool) -> Void) {
        self.boerse = boerse
        self.photo = photo
        self.onFilled = onFilled
        self.onFinish = onFinish
        _holder = StateObject(wrappedValue: MarketWebHolder(boerse: boerse, payload: payload))
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if let url = MarketWindow.startURL(boerse.id) {
                    MarketWebView(url: url, holder: holder)
                        .overlay { cover }
                }
                if holder.problem == nil { bar }
            }
            .pageBar(boerse.name, closes: true, onBack: close) {
                Button { holder.restart() } label: { RoundIcon(systemImage: "arrow.clockwise", onPage: true) }
                    .accessibilityLabel(T("ww.window.reload"))
            }
            .tint(SurfaceStyle.current.primaryText.color)
            .onChange(of: holder.worthAsking) { _, worth in if worth { onFilled() } }
            .sheet(isPresented: $asks, onDismiss: finish) {
                MarketOnlineQuestion(boerse: boerse.name) { said in
                    answer = said
                    asks = false
                }
            }
            .sheet(item: $holder.popup) { popup in
                NavigationStack {
                    VStack(spacing: 0) {
                        MarketPopupView(webView: popup.webView)
                        if holder.googleSignIn { note(T("ww.window.google", boerse.name)).padding(.bottom, 12) }
                    }
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Group { Button { holder.popup = nil } label: { BarCloseLabel(T("common.close")) } }.barInk()
                        }
                    }
                }
            }
            .task {
                guard TaskShots.offers == "window", UserDefaults.standard.bool(forKey: "shotAsks") else { return }
                try? await Task.sleep(for: .seconds(3))
                asks = true
            }
        }
    }

    /// Statt eines weißen Fensters: Laden sichtbar, bei einem Fehler eine Meldung mit „Nochmal laden“.
    @ViewBuilder
    private var cover: some View {
        if let problem = holder.problem {
            MarketProblemView(problem: problem, boerse: boerse.name, photo: photo) { holder.loadAgain() }
        } else if holder.loading {
            ProgressView().controlSize(.large).accessibilityLabel(T("ww.window.loading", boerse.name))
        }
    }

    /// Unten nur der Stand; der Knopf ist zweitrangig, denn ausgefüllt wird von selbst.
    private var bar: some View {
        VStack(alignment: .leading, spacing: 12) {
            Group {
                if !holder.googleSignIn, let report = holder.report { lines(report) } else {
                    note(holder.googleSignIn ? T("ww.window.google", boerse.name) : holder.status ?? T("ww.window.hint", boerse.name))
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("marketWindowStatus")
            Button {
                Haptics.tick()
                Task { await holder.fillAgain() }
            } label: {
                ButtonText(T("ww.window.fill"))
            }
            .buttonStyle(SurfaceSecondaryButtonStyle())
            .padding(.horizontal, 20)
            .padding(.bottom, PhoneSize.hasHomeBar ? 0 : 12)
            .accessibilityIdentifier("marketWindowFill")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        // Das Formular der Börse braucht den Platz: Die Leiste wächst mit, aber nicht über das halbe Fenster.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .background(SurfaceStyle.current.background.color.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { RowLine() }
    }

    /// Haken und was eingetragen ist, darunter fett, was der Nutzer noch tut.
    private func lines(_ report: MarketWindow.Report) -> some View {
        let style = SurfaceStyle.current
        return VStack(alignment: .leading, spacing: 4) {
            if let filled = report.filled {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Image(systemName: "checkmark").font(.footnote.weight(.bold)).foregroundStyle(style.accentText.color).accessibilityHidden(true)
                    Text(filled).font(.subheadline).foregroundStyle(style.secondaryText.color).fixedSize(horizontal: false, vertical: true)
                }
            }
            Text(report.next).font(.body.weight(.semibold)).foregroundStyle(style.primaryText.color).fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.top, 14)
    }

    private func note(_ text: String) -> some View {
        Text(text)
            .font(.body.weight(.semibold))
            .foregroundStyle(SurfaceStyle.current.primaryText.color)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.top, 14)
    }

    private func close() {
        if holder.worthAsking { asks = true } else { dismiss() }
    }

    /// Erst wenn die Frage zu ist: Zwei Blätter zugleich zu schließen, verschluckt iOS.
    private func finish() {
        guard let sent = answer else { return }
        answer = nil
        onFinish(sent)
        dismiss()
    }
}

/// „Ist es bei Kleinanzeigen schon online?“ beim Schließen des Fensters.
private struct MarketOnlineQuestion: View {
    let boerse: String
    /// `nil` = zurück zum Formular.
    let onAnswer: (Bool?) -> Void
    @State private var height: CGFloat = 320
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let style = SurfaceStyle.current
        ScrollView {
            VStack(spacing: 8) {
                Balanced {
                    Text(T("ww.window.sent.title", boerse)).font(.title2.weight(.semibold)).foregroundStyle(style.primaryText.color)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity)
                .accessibilityAddTraits(.isHeader)
                .padding(.bottom, 12)
                Button { Haptics.tick(); onAnswer(true) } label: { ButtonText(T("online.yes"), short: T("show.publish.online.short")) }
                    .buttonStyle(SurfacePrimaryButtonStyle())
                    .accessibilityIdentifier("windowOnlineYes")
                Button { Haptics.tick(); onAnswer(false) } label: { ButtonText(T("ww.window.sent.no")) }
                    .buttonStyle(SurfaceSecondaryButtonStyle())
                    .accessibilityIdentifier("windowOnlineNo")
                Button { onAnswer(nil) } label: { ButtonText(T("ww.window.sent.back")) }
                    .buttonStyle(QuietTextButtonStyle())
            }
            .padding(.horizontal, 20)
            .padding(.top, 26)
            .padding(.bottom, PhoneSize.hasHomeBar ? 0 : 12)
            .onSize { height = $0.height }
        }
        .scrollBounceBehavior(.basedOnSize)
        .presentationDetents(typeSize.isAccessibilitySize ? [.large] : [.height(height)])
        .presentationBackground(style.background.color)
        .presentationCornerRadius(32)
    }
}

/// Die Seite der Börse ist nicht da: das Teil und seine Börse, was los ist und ein Knopf.
struct MarketProblemView: View {
    let problem: MarketWindow.Problem
    let boerse: String
    var photo: Data? = nil
    let onRetry: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let style = SurfaceStyle.current
        let large = typeSize.isAccessibilitySize
        FoldPage(range: 130...430, ownHeight: large, top: 4) {
            PhotoCorner(data: photo, label: boerse, kind: .market, height: large ? LargePhoto.limit : nil)
                .accessibilityHidden(true)
                .padding(.horizontal, 12)
        } fold: {
            VStack(alignment: .leading, spacing: 7) {
                Text(T(problem.titleKey)).font(.title.weight(.semibold)).foregroundStyle(style.primaryText.color)
                    .accessibilityAddTraits(.isHeader)
                Text(T(problem.bodyKey, boerse)).font(.body).foregroundStyle(style.secondaryText.color)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .padding(.bottom, 16)
        } rest: {
            EmptyView()
        }
        .background(style.background.color)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BottomArea {
                Button(action: onRetry) { ButtonText(T("ww.window.loadAgain")) }
                    .buttonStyle(SurfacePrimaryButtonStyle())
                    .accessibilityIdentifier("marketWindowReload")
            }
        }
    }
}
