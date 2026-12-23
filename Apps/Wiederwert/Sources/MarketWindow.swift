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
      function put(name, e, v){
        used.push(e);
        var now = plain(get(e)), blank = empty(name, now), ours = !blank && fits(name, now, v), lost = ours && missed(e);
        if (blank && !e.getAttribute('data-ww-nutzer')) {
          if (e.getAttribute('data-ww')) wiped = true;
          else if ((name === 'title' || name === 'description') && (html.getAttribute('data-ww-felder') || '').split(' ').indexOf(name) >= 0) fresh = true;
        }
        if (p.check) { done.push((ours && !lost ? '' : (blank || ours ? '!' : '?')) + name); return; }
        if (!blank && !ours) return;
        if ((blank || lost) && !mine(e)) {
          var limit = e.maxLength > 0 ? e.maxLength : 0;
          var out = limit && v.length > limit ? v.slice(0, limit) : v;
          if (name === 'price' && e.type === 'number') out = v.replace(',', '.');
          e.setAttribute('data-ww', p.again ? 1 : count(e, 'data-ww') + 1);
          /* Erst leeren, sonst merkt das Programm der Seite keine Änderung. */
          if (lost) set(e, '');
          set(e, out);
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
        if ((e.value !== o.value || missed(e)) && !mine(e)) { e.setAttribute('data-ww', p.again ? 1 : count(e, 'data-ww') + 1); set(e, o.value); mark(e); }
        if (e.value === o.value) done.push(name);
      }
      if (here || p.started) choose('condition', /zustand|condition|état|estado|condizione|staat|stan/, p.condition);
      if (here || p.started) choose('priceKind', /preisart|preistyp|price.?type/, p.priceKind);
      /* Fotos je Formular nur einmal: Viele Seiten tauschen das Foto-Feld nach dem Hochladen aus, sonst kämen sie doppelt.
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
        if (given && (seen || held)) done.push('photos');
        else if (p.check) { if (given || picks.length) done.push('!photos'); }
        else if (picks.length && (!given || p.again || (gone && given <= REFILLS))) try {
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
    static func resultText(_ raw: String, boerse: Boerse, payload: Payload? = nil, lost: Set<String> = [], own: Set<String> = []) -> String {
        if raw == "login" { return T("ww.window.login", boerse.name) }
        let done = Set(raw.split(separator: ",").map(String.init))
        let filled = reported.filter { done.contains($0.id) }.map { T($0.name) }
        let missing = wanted(payload).subtracting(done).subtracting(own)
        let open = reported.filter { missing.contains($0.id) }.map { T($0.name) }
        let openText = open.isEmpty ? nil : T("ww.window.missing", open.joined(separator: ", "))
        guard !filled.isEmpty else {
            if !lost.isEmpty, let openText { return openText }
            return T("ww.window.none", boerse.name)
        }
        return [T("ww.window.filled", filled.joined(separator: ", ")), openText].compactMap { $0 }.joined(separator: " ")
    }

    /// Antwort des zweiten Blicks (`check`), zerlegt: unser Wert steht da, Feld leer, eigener Text des Nutzers.
    struct Stand: Equatable {
        var kept: Set<String> = []
        var lost: Set<String> = []
        var own: Set<String> = []

        init(_ raw: String) {
            for part in raw.split(separator: ",").map(String.init) where part != "login" {
                switch part.first {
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
    /// Felder, die beim letzten Blick (frühestens 1,5 s nach dem Ausfüllen) noch mit unserem Wert dastanden; Felder früherer
    /// Schritte des Formulars bleiben dabei. Leert die Seite ein Feld, fällt es hier wieder heraus.
    @Published private(set) var done: Set<String> = []
    /// Etwas wurde ausgefüllt oder der Nutzer hat auf einer Seite der Börse selbst etwas eingetragen: beim Schließen fragen.
    @Published private(set) var worthAsking = false
    @Published var popup: MarketPopup?
    @Published private(set) var googleSignIn = false

    /// Zeigt eine Rückfrage der Seite; in Tests ersetzt.
    lazy var showQuestion: (MarketQuestion) -> Void = { [weak self] in self?.present($0) }

    private var frames: [WKFrameInfo] = []
    private var working = false
    private var waiting: [WKFrameInfo?] = []
    private var own: Set<String> = []
    private var looking: Task<Void, Never>?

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
        looking?.cancel()
        done = []
        own = []
        worthAsking = false
        frames = []
        status = nil
        googleSignIn = false
        if let url = MarketWindow.startURL(boerse.id) { open(url) }
    }

    /// Der Beobachter meldet: Der Nutzer hat selbst etwas in ein Formular eingetragen (nicht was; nicht bei Anmeldung und Suche).
    fileprivate func userTyped(in frame: WKFrameInfo) {
        guard MarketWindow.allowsFilling(host: frame.securityOrigin.host, boerse: boerse.id) else { return }
        worthAsking = true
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
        var found = await run(nil, .again)
        for frame in frames { found += "," + (await run(frame, .again)) }
        guard found.replacingOccurrences(of: ",", with: "").isEmpty else { return }
        // Nichts eingetragen: Entweder ist hier kein Formular, oder der Nutzer hat alles selbst ausgefüllt.
        if !(await look()) {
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
        _ = await run(frame, .fill)
        working = false
        if !waiting.isEmpty { await fill(waiting.removeFirst()) }
    }

    private enum Mode { case fill, again, refill, check }

    /// Füllt aus (oder sieht nur nach). Gemeldet wird hier nur die Anmeldung; „Eingetragen“ sagt erst `look`.
    private func run(_ frame: WKFrameInfo?, _ mode: Mode) async -> String {
        guard let webView else { return "" }
        var payload = self.payload
        payload.again = mode == .again
        payload.check = mode == .check
        payload.started = !done.isEmpty
        let raw: String = await withCheckedContinuation { continuation in
            webView.evaluateJavaScript(MarketWindow.script(payload), in: frame, in: .page) { result in
                continuation.resume(returning: (try? result.get()) as? String ?? "")
            }
        }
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
    private func keepLooking() {
        looking?.cancel()
        looking = Task { [weak self] in
            for pause in MarketWindow.looks {
                try? await Task.sleep(for: .seconds(pause))
                guard !Task.isCancelled, let self else { return }
                _ = await self.look()
            }
        }
    }

    /// Setzt `done` und die Meldung nach dem jetzigen Stand der Seite; `false`, wenn hier keines unserer Felder ist.
    private func look() async -> Bool {
        var raw = await run(nil, .check)
        for frame in frames { raw += "," + (await run(frame, .check)) }
        guard !Task.isCancelled else { return true }
        let stand = MarketWindow.Stand(raw)
        guard !stand.isEmpty else { return false }
        done = done.subtracting(stand.lost).subtracting(stand.own).union(stand.kept)
        own = own.subtracting(stand.kept).subtracting(stand.lost).union(stand.own)
        say(MarketWindow.resultText(done.joined(separator: ","), boerse: boerse, payload: payload, lost: stand.lost, own: own))
        // Das Skript füllt höchstens dreimal nach und nie, was der Nutzer selbst geleert hat.
        if !stand.lost.isEmpty { await refill() }
        return true
    }

    /// Ohne neuen Zeitplan (sonst sähe das Fenster ewig nach); der nächste Blick prüft das Ergebnis.
    private func refill() async {
        guard !working else { return }
        working = true
        _ = await run(nil, .refill)
        for frame in frames { _ = await run(frame, .refill) }
        working = false
        if !waiting.isEmpty { await fill(waiting.removeFirst()) }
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
    /// Beim Schließen, nur wenn etwas ausgefüllt oder selbst eingetragen wurde: `true` = abgeschickt, `false` = noch nicht.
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
            .toolbarBackground(SurfaceStyle.current.background.color, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .tint(SurfaceStyle.current.primaryText.color)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Group {
                        Button(T("common.close")) { close() }
                            .accessibilityIdentifier("marketWindowClose")
                    }
                    .barInk()
                }
                ToolbarItem(placement: .primaryAction) {
                    Group {
                        Button {
                            holder.restart()
                        } label: {
                            Image(systemName: "arrow.clockwise")
                        }
                        .accessibilityLabel(T("ww.window.reload"))
                    }
                    .barInk()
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
                        ToolbarItem(placement: .cancellationAction) { Group { Button(T("common.close")) { holder.popup = nil } }.barInk() }
                    }
                }
            }
        }
    }

    /// Unten nur der Stand; der Knopf ist zweitrangig, denn ausgefüllt wird von selbst.
    private var bar: some View {
        VStack(alignment: .leading, spacing: 12) {
            note(holder.googleSignIn ? T("ww.window.google", boerse.name) : holder.status ?? T("ww.window.hint", boerse.name))
            Button {
                Haptics.tick()
                Task { await holder.fillAgain() }
            } label: {
                Text(T("ww.window.fill"))
            }
            .buttonStyle(SurfaceSecondaryButtonStyle())
            .padding(.horizontal, 20)
            .padding(.bottom, 8)
            .accessibilityIdentifier("marketWindowFill")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        // Das Formular der Börse braucht den Platz: Die Leiste wächst mit, aber nicht über das halbe Fenster.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .background(SurfaceStyle.current.background.color.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Rectangle().fill(SurfaceStyle.current.cardBorder.color).frame(height: 1) }
    }

    private func note(_ text: String) -> some View {
        Text(text)
            .font(.body)
            .foregroundStyle(SurfaceStyle.current.primaryText.color)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.top, 14)
    }

    private func close() {
        if holder.worthAsking { asksSent = true } else { dismiss() }
    }

    private func finish(sent: Bool) {
        onFinish(sent)
        dismiss()
    }
}
