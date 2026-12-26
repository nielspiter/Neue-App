import SwiftUI
import SwiftData
import PhotosUI
import PhotoCore

/// Was die zuletzt geholte Shop-Seite ins Formular eingetragen hat. Steht in einem Feld noch genau das, hat der Nutzer es nicht geändert.
struct PageFill: Equatable {
    var url = "", title = "", shop = "", price = "", shipping = ""

    /// Vor dem Abruf einer anderen Adresse: Was unverändert von der vorigen Seite stammt, wird leer, eigene Eingaben bleiben.
    func cleared(_ now: PageFill) -> PageFill {
        func own(_ value: String, _ page: String) -> String { !page.isEmpty && value == page ? "" : value }
        return PageFill(title: own(now.title, title), shop: own(now.shop, shop), price: own(now.price, price), shipping: own(now.shipping, shipping))
    }

    /// Name nach der Wahl einer Ausführung: ersetzt wird nur, was leer ist oder von der Seite stammt.
    func named(_ now: String, variant: String) -> String {
        !variant.isEmpty && (now.trimmingCharacters(in: .whitespaces).isEmpty || now == title) ? variant : now
    }

    /// Der Preis zählt nur als „Shop-Seite“, wenn er unverändert von genau dieser Seite kommt.
    func isPagePrice(_ value: String, link: String) -> Bool { !price.isEmpty && value == price && link == url }
}

/// Hinzufügen (P1): Link · Foto (Preisschild, Bildschirmfoto) · von Hand. Alle drei Wege enden im selben Formular.
/// Der Link steht vorn, denn nur mit ihm prüft die App selbst.
struct AddWatchView: View {
    enum Way: String, CaseIterable {
        case link, photo, hand
        var label: String {
            switch self {
            case .photo: return T("add.way.photo")
            case .link: return T("add.way.link")
            case .hand: return T("add.way.hand")
            }
        }
    }

    /// Wohin der volle Knopf unter dem Formular führt. Ohne brauchbaren Link bewacht die App nichts, also holt er zuerst den Link.
    enum Abschluss: Equatable {
        case linkFehlt, holen, anlegen, merken

        /// `geholt`: die Adresse, von der das Formular stammt. Steht jetzt eine andere im Feld, erst deren Preis zeigen.
        /// `lesbar`: Von dieser Seite kam ein Preis. Sonst kann die App ihn auch später nicht prüfen, also verspricht der Knopf es nicht.
        static func von(link: String, geholt: String, hatEntwurf: Bool, lesbar: Bool = true) -> Abschluss {
            guard let adresse = PriceRules.normalizedURL(link)?.absoluteString else { return .linkFehlt }
            guard hatEntwurf, !geholt.isEmpty else { return .anlegen }
            return adresse != geholt ? .holen : lesbar ? .anlegen : .merken
        }
    }

    /// Text der Foto-Handlung im Formular: im Reiter Foto immer da, in den anderen, sobald es ein Foto gab.
    static func fotoTitel(_ way: Way, hadPhoto: Bool) -> String? {
        hadPhoto ? "add.camera.again" : way == .photo ? "add.camera" : nil
    }

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.rand) private var rand
    @Environment(\.jetzt) private var now
    @State private var way: Way = .link
    @State private var title = ""
    @State private var shop = ""
    @State private var link = ""
    @State private var price = ""
    /// Bis eine Seite etwas anderes sagt: die Währung des iPhones.
    @State private var currency = Currencies.device
    /// Währung, die die Shop-Seite genannt hat.
    @State private var pageCurrency: String?
    @State private var showPaywall = false
    /// Die Seite nannte nur einen „ab“-Preis: Der eingetragene Preis stammt dann vom Nutzer.
    @State private var fromOnly = false
    @State private var shipping = ""
    @State private var target = ""
    @State private var targetEdited = false
    /// Zuletzt automatisch vorgeschlagener Wunschpreis (Eingaben des Nutzers davon unterscheiden).
    @State private var autoTarget = ""
    @State private var pickerItem: PhotosPickerItem?
    @State private var showCamera = false
    @State private var working = false
    @State private var message = ""
    /// Die Meldung ist ein Hinweis, kein Fehler: Textfarbe statt Warnfarbe.
    @State private var messageIsNote = false
    @State private var consent = false
    @State private var showConsent = false
    /// Felder erst zeigen, wenn es etwas zu prüfen gibt (nach dem Auslesen) oder beim Weg „Von Hand“.
    @State private var hasDraft = false
    /// Es wurde fotografiert: „Neues Foto“ bleibt in Reichweite, auch wenn darauf kein Preis zu erkennen war.
    @State private var hadPhoto = false
    @State private var variantChoice: VariantChoice?
    /// Ausführungen der geholten Seite, solange keine gewählt ist: Das Blatt lässt sich damit wieder öffnen.
    @State private var varianten: [PriceParser.Variant] = []
    @State private var variantKey = ""
    @State private var inStock: Bool?
    /// Was die zuletzt geholte Seite eingetragen hat (vom Nutzer geänderter Preis oder Versand zählt als eigener).
    @State private var filled = PageFill()
    /// Wann diese Seite geladen wurde. Nur das zählt als Prüfung, nicht das Anlegen der Wache.
    @State private var fetchedAt: Date?
    /// Die Seite war nicht zu erreichen: noch einmal versuchen lassen.
    @State private var offline = false
    /// Preis, den das Auslesen des Fotos eingetragen hat.
    @State private var photoPrice = ""
    /// Was nach der Zustimmung geöffnet wird.
    @State private var afterConsent: (() -> Void)?
    @State private var showLibrary = false
    /// Wunschpreis im Eingabefenster.
    @State private var typing = false
    @State private var entwurf = ""
    /// Liegt etwas in der Zwischenablage? Nur nachsehen, nicht lesen: Sonst fragt iOS nach.
    @State private var canPaste = false
    /// Reiter Link: Das Feld steht statt des Schilds da. Beim Wechsel des Fokus nach einer Meldung bleibt es stehen.
    @State private var linkOffen = false
    @State private var linkBleibt = false
    @FocusState private var linkFocused: Bool
    @FocusState private var priceFocused: Bool
    /// Linkzeile im Formular.
    @FocusState private var zeileFocused: Bool
    /// Auf Fotos bleibt alles leer, bis das Blatt der Zustimmung oder die Tastatur kommt.
    @State private var wartetAufsFoto = ["zustimmung", "link-fehler", "link-tippen"].contains(ShotDemo.form ?? "")
    /// Höhe von Titel, Reitern und Meldung: Das Schild bekommt den Rest.
    @State private var kopfHoch: CGFloat = 0

    private var big: Bool { typeSize.isAccessibilitySize }
    private var hasForm: Bool { way == .hand || hasDraft }
    /// Reiter Link mit Eingabefeld, bevor eine Seite geholt ist.
    private var zeigtFeld: Bool { way == .link && !hasDraft && !working && (linkOffen || !link.isEmpty) }
    /// Die eingetippte Adresse in der Form, in der sie geholt und gespeichert wird.
    private var adresse: String? { PriceRules.normalizedURL(link)?.absoluteString }
    private var abschluss: Abschluss { .von(link: link, geholt: filled.url, hatEntwurf: hasDraft, lesbar: lesbar) }
    /// Die geholte Seite nannte einen Preis für genau diese Ausführung. Ohne Netz ist es offen, dann versucht es die App später.
    private var lesbar: Bool { offline || (fetchedAt != nil && !fromOnly && varianten.isEmpty) }
    private var zeigtMeldung: Bool { !message.isEmpty || !varianten.isEmpty }

    var body: some View {
        GeometryReader { geo in content(geo.size.height) }
            // Die Knöpfe stehen immer ganz da, auch über der Tastatur; das Formular rollt darunter.
            .safeAreaInset(edge: .bottom, spacing: 0) { foot }
            .opacity(wartetAufsFoto ? 0 : 1)
            .background(Palette.sheet.ignoresSafeArea())
            .presentationBackground(Palette.sheet)
            .onAppear(perform: start)
            .modifier(ClipWatch(filled: $canPaste))
            // Der Hinweis galt der vorigen Eingabe.
            .onChange(of: link) { _, _ in if !hasDraft, !working { message = "" } }
            .onChange(of: linkFocused) { _, an in
                if an { wartetAufsFoto = false }
                // Tastatur geschlossen, Feld leer: Das Schild kommt zurück.
                guard !an, !linkBleibt, !working, link.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                linkOffen = false
                message = ""
            }
            .onChange(of: pickerItem) { _, item in
                guard let item else { return }
                Task {
                    if let data = try? await item.loadTransferable(type: Data.self) { await read(data) }
                    pickerItem = nil
                }
            }
            .modifier(blaetter)
    }

    /// Alles, was sich über das Blatt legt.
    private var blaetter: some ViewModifier {
        Blaetter(showCamera: $showCamera, showPaywall: $showPaywall, showLibrary: $showLibrary, showConsent: $showConsent, pickerItem: $pickerItem,
                 variantChoice: $variantChoice, onPhoto: { data in Task { await read(data) } }, onConsent: {
                     core.giveAIConsent()
                     consent = true
                     showConsent = false
                 }, onConsentClosed: {
                     if consent { afterConsent?() }
                     afterConsent = nil
                 }, onVariant: takeVariant)
    }

    private func start() {
        nav.addSeen = true
        consent = AIConsent.isGiven(for: core.config.aiService)
        if let shot = ShotDemo.paste { UIPasteboard.general.string = shot }
        if nav.addByPhoto { way = .photo }
        if let form = ShotDemo.form { zeigeFuersFoto(form) }
    }

    private func content(_ height: CGFloat) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    BlattKopf(T("add.title"))
                    Reiter(way: $way) { message = "" }.padding(.top, 8)
                    if zeigtMeldung, !zeigtFeld { notice.padding(.top, 16) }
                }
                .hoehe($kopfHoch)
                if hasForm {
                    form.padding(.top, 16)
                } else if zeigtFeld {
                    linkEingabe.transition(.opacity)
                } else {
                    beispiel.frame(minHeight: max(230, height - 20 - kopfHoch)).transition(.opacity)
                }
            }
            .padding(.horizontal, 20).padding(.top, 20).padding(.bottom, hasForm ? 12 : 0)
        }
        .scrollDismissesKeyboard(.interactively)
        .animation(.easeInOut(duration: 0.2), value: zeigtFeld)
    }

    @ViewBuilder private var notice: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(message.isEmpty ? T("status.error.variants") : message).schrift(.neben, .medium).foregroundStyle(messageIsNote ? Palette.ink : Palette.up).fixedSize(horizontal: false, vertical: true)
            if !varianten.isEmpty {
                Handlung(title: T("variant.choose")) { variantChoice = VariantChoice(variants: varianten) }.accessibilityIdentifier("chooseVariant")
            }
            if offline { Handlung(title: T("add.fetch")) { Task { await fetchLink() } }.disabled(working).accessibilityIdentifier("retryLink") }
        }
    }

    private func warne(_ text: String) {
        message = text
        messageIsNote = false
        if !text.isEmpty { UIAccessibility.post(notification: .announcement, argument: text) }
    }

    // MARK: Anfang

    /// Das Schild am Faden, so breit wie der Platz, und direkt darunter, was gebraucht wird und wozu. In beiden Reitern an derselben Stelle.
    private var beispiel: some View {
        let holt = way == .link && working, foto = way == .photo
        let host = PriceRules.normalizedURL(link)?.host().map(PriceRules.shortHost)
        let mal: CGFloat = big ? 0.85 : min(1.18, (Screen.width - 40) / 300)
        return VStack(spacing: 0) {
            PriceTag(text: foto ? 84.9.money(Currencies.device) : holt ? host ?? link : "shop.example/…", inhalt: foto ? .preis : .adresse,
                     ecke: big || holt ? nil : T("add.example"))
                .scaleEffect(mal).frame(width: 300 * mal, height: 190 * mal)
                .accessibilityHidden(true)
            VStack(spacing: 4) {
                Text(T(foto ? "add.photo.short" : "add.link.short")).schrift(.text, .semibold).foregroundStyle(Palette.ink)
                Text(T(foto ? "add.photo.needsLink" : "empty.linkOnly")).schrift(.neben).foregroundStyle(Palette.muted)
            }
            .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
            .padding(.top, big ? 0 : 8)
            // Läuft etwas, verschwindet der Text, sein Platz bleibt.
            .opacity(working ? 0 : 1).accessibilityHidden(working)
        }
        .frame(maxWidth: .infinity)
        .padding(.bottom, big ? 8 : 84)
    }

    /// Fester Fuß: je Reiter genau ein voller Knopf, bei Foto und Link an derselben Stelle.
    @ViewBuilder private var foot: some View {
        if hasForm {
            FormFuss { formKnoepfe }
        } else if way == .photo {
            startFuss(T("add.library"), zweiter: { ask { showLibrary = true } }) {
                BlockButton(title: T(working ? "add.reading" : "add.camera"), symbol: "camera", busy: working) { ask { showCamera = true } }
                    .accessibilityIdentifier("cameraArea")
            }
        } else if !zeigtFeld {
            startFuss(T("add.link.type"), zweiter: tippeLink) {
                if working { BlockButton(title: T("add.fetching"), busy: true) {} } else { einfuegen }
            }
        }
    }

    /// Voller Knopf und zweite Handlung. Läuft etwas, verschwindet die zweite Handlung, ihr Platz bleibt.
    private func startFuss<Knopf: View>(_ zweite: String, zweiter: @escaping () -> Void, @ViewBuilder knopf: () -> Knopf) -> some View {
        VStack(spacing: 0) {
            knopf()
            TextKnopf(title: zweite, action: zweiter).opacity(working ? 0 : 1).disabled(working).padding(.top, 8)
        }
        .padding(.horizontal, 20).padding(.top, 12).padding(.bottom, rand.unten(26, klein: 26))
        .background(Palette.sheet.ignoresSafeArea(edges: .bottom))
    }

    /// Liegt ein Link bereit, ist es der Knopf von iOS: Er liest erst beim Antippen und ohne Rückfrage.
    @ViewBuilder private var einfuegen: some View {
        if canPaste {
            PasteBar(onText: pasted).accessibilityIdentifier("pasteLink")
        } else {
            BlockButton(title: T("add.pasteLink"), action: noLink).accessibilityIdentifier("pasteLink")
        }
    }

    /// Einmalig vor dem ersten Foto um Zustimmung fragen, als eigenes Blatt.
    private func ask(_ next: @escaping () -> Void) {
        if consent { next() } else {
            afterConsent = next
            showConsent = true
        }
    }

    // MARK: Link eingeben

    private var linkEingabe: some View {
        VStack(alignment: .leading, spacing: 0) {
            TextField(T("add.way.link"), text: $link, prompt: Text(verbatim: "https://").foregroundStyle(Palette.placeholder))
                .keyboardType(.URL).textInputAutocapitalization(.never).autocorrectionDisabled()
                .submitLabel(.go).onSubmit(submitLink)
                .focused($linkFocused)
                .schrift(.text).foregroundStyle(Palette.ink)
                .accessibilityIdentifier("linkField")
                .padding(.horizontal, 16)
                .frame(minHeight: 56)
                .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).strokeBorder(message.isEmpty ? Palette.line : Palette.up, lineWidth: 1))
                .padding(.top, 24)
            if !message.isEmpty { notice.padding(.top, 8) }
            Group {
                if link.trimmingCharacters(in: .whitespaces).isEmpty {
                    einfuegen
                } else {
                    BlockButton(title: T("add.fetch"), action: submitLink).accessibilityIdentifier("fetchLink")
                }
            }
            .padding(.top, 16)
        }
    }

    /// Feld zeigen und Tastatur öffnen. Erst nach dem Ende der laufenden Eingabe: „Öffnen“ auf der Tastatur nimmt dem Feld sonst den Fokus wieder weg.
    private func tippeLink() {
        linkOffen = true
        linkBleibt = true
        Task {
            await Fokus.halte($linkFocused)
            linkBleibt = false
        }
    }

    private func noLink() {
        warne(T("add.link.missing"))
        tippeLink()
    }

    /// „Öffnen“ auf der Tastatur und der Knopf tun dasselbe: den Preis holen oder sagen, was fehlt.
    private func submitLink() {
        guard !working else { return }
        if adresse == nil { noLink() } else { Task { await fetchLink() } }
    }

    /// Ein kopierter Link wird mit einem Tipp geholt.
    private func pasted(_ text: String) {
        guard let url = PriceRules.normalizedURL(text) else { return noLink() }
        Task {
            link = url.absoluteString
            await fetchLink()
        }
    }

    // MARK: Formular

    /// Erst der Preis groß mit der Goldlinie darunter, dann die Angaben als Zeilen. In allen drei Wegen gleich.
    private var form: some View {
        VStack(alignment: .leading, spacing: 0) {
            FlexRow {
                Text(T("add.price")).schrift(.neben).foregroundStyle(Palette.muted)
                FlexGap()
                if let titel = Self.fotoTitel(way, hadPhoto: hadPhoto) { fotoMenue(T(titel)) }
            }
            PreisFeld(titel: T("add.price"), text: $price, currency: $currency, tippt: $priceFocused)
                .onChange(of: price) { _, _ in suggestTarget() }
            // Preis bekannt: den Wunschpreis gleich an der Goldlinie ziehen. Sonst eine einfache Zeile.
            if let base = totalToday { wunsch(base) }
            zeilen.padding(.top, totalToday == nil ? 12 : 0)
            // Bei sehr großer Schrift nähmen zwei Knöpfe im Fuß dem Formular den Platz.
            if big, abschluss == .linkFehlt, !working { nurMerken.padding(.top, 16) }
        }
    }

    /// Preisschild aufnehmen oder ein Bildschirmfoto wählen, auch wenn das Formular schon steht. Ein geholter Link bleibt dabei erhalten.
    private func fotoMenue(_ titel: String) -> some View {
        Menu {
            Button { ask { showCamera = true } } label: { Label(T("add.camera"), systemImage: "camera") }
            Button { ask { showLibrary = true } } label: { Label(T("add.library"), systemImage: "photo") }
        } label: {
            Text(titel).schrift(.neben, .medium).foregroundStyle(Palette.accent).treffbar()
        }
        .accessibilityIdentifier("newPhoto")
    }

    @ViewBuilder private func wunsch(_ base: Double) -> some View {
        let ziel = PriceParser.number(target) ?? PriceRules.suggestedTarget(base)
        GapLine(current: base, target: ziel, currency: currency)
        GoldLine(steps: [.init(date: now, price: base)],
                 target: Binding(get: { ziel }, set: { new in target = new.map(\.editable) ?? ""; targetEdited = true }),
                 currency: currency, now: now, ort: .formular, onType: {
                     entwurf = target
                     typing = true
                 }) { EmptyView() }
            .padding(.top, 8)
            .alert(T("detail.target"), isPresented: $typing) {
                TextField(T("detail.target"), text: $entwurf).keyboardType(.decimalPad)
                Button(T("action.cancel"), role: .cancel) {}
                Button(T("action.save")) {
                    target = entwurf
                    targetEdited = true
                }
            }
    }

    private var zeilen: some View {
        VStack(alignment: .leading, spacing: 0) {
            Formzeile(T("add.product")) { Formfeld(titel: T("add.product"), text: $title, platz: T("empty.title")).accessibilityIdentifier("productField") }
            Formzeile(T("add.shop")) { Formfeld(titel: T("add.shop"), text: $shop, platz: T("add.optional")) }
            Formzeile(T("add.shipping")) {
                Formfeld(titel: T("add.shipping"), text: $shipping, art: .betrag, platz: T("add.shipping.placeholder"))
                    .onChange(of: shipping) { _, _ in suggestTarget() }
            }
            if totalToday == nil {
                Formzeile(T("detail.target")) {
                    Formfeld(titel: T("detail.target"), text: $target, art: .betrag, platz: "0")
                        .onChange(of: target) { _, new in if new != autoTarget { targetEdited = true } }
                }
            }
            Formzeile(T("add.way.link")) {
                Formfeld(titel: T("add.way.link"), text: $link, art: .link, platz: "https://…").focused($zeileFocused).accessibilityIdentifier("linkField")
            }
            // Auf dem kleinen iPhone folgt gleich die Linie des Fußes.
            if !Screen.isSmall { GaugeRule() }
        }
    }

    /// Mit Link „Wache anlegen“; steht eine andere Adresse im Feld als die geholte, erst deren Preis holen. Während des Holens gesperrt.
    /// Ohne Link holt der volle Knopf den Link, und darunter steht, was ohne ihn geht: nur merken.
    @ViewBuilder private var formKnoepfe: some View {
        if working {
            BlockButton(title: T("add.fetching"), busy: true) {}
        } else {
            switch abschluss {
            case .holen:
                BlockButton(title: T("add.fetch")) { Task { await fetchLink() } }.accessibilityIdentifier("saveWatch")
            case .anlegen:
                BlockButton(title: T("add.save"), action: save).disabled(!canSave).accessibilityIdentifier("saveWatch")
            case .merken:
                BlockButton(title: T("add.keepOnly"), action: save).disabled(!canSave).accessibilityIdentifier("saveWatch")
            case .linkFehlt:
                VStack(spacing: 0) {
                    if zeileFocused, canPaste {
                        PasteBar(onText: linkEinsetzen).accessibilityIdentifier("pasteLink")
                    } else {
                        BlockButton(title: T("add.linkWatch"), action: linkVerlangen).accessibilityIdentifier("addLinkRow")
                    }
                    // Beim Eintippen braucht das Formular den Platz.
                    if !zeileFocused, !big { nurMerken }
                }
            }
        }
    }

    private var nurMerken: some View { TextKnopf(title: T("add.keepOnly"), action: save).disabled(!canSave).accessibilityIdentifier("keepOnly") }

    /// Schreibmarke in die Linkzeile. Steht dort etwas, das kein Link ist, sagt die Meldung es.
    private func linkVerlangen() {
        if !link.trimmingCharacters(in: .whitespaces).isEmpty { warne(T("add.link.missing")) }
        Task { await Fokus.halte($zeileFocused) }
    }

    private func linkEinsetzen(_ text: String) {
        guard let url = PriceRules.normalizedURL(text) else { return warne(T("add.link.missing")) }
        link = Self.kurz(url)
        warne("")
        zeileFocused = false
    }

    /// Preis heute plus Versand (Grundlage für den Vorschlag).
    private var totalToday: Double? {
        PriceRules.total(price: PriceParser.number(price), shipping: PriceRules.shippingValue(shipping))
    }

    private func suggestTarget() {
        guard !targetEdited, let t = totalToday else { return }
        autoTarget = PriceRules.suggestedTarget(t).editable
        target = autoTarget
    }

    private var canSave: Bool { !title.trimmingCharacters(in: .whitespaces).isEmpty && (PriceParser.number(price) != nil || adresse != nil) }

    // MARK: Lesen und Holen

    private func read(_ data: Data) async {
        guard core.gate.canScan else { showPaywall = true; return }
        // Klappt das Lesen nicht, steht danach wieder da, was vorher da war.
        let vorher = (way, hasDraft)
        working = true
        hasDraft = false
        way = .photo
        warne("")
        defer { working = false }
        let jpeg = UIImage(data: data)?.jpegData(compressionQuality: 0.7) ?? data
        do {
            let r = try await core.analysis.analyze(TagReading.self, imageJPEG: jpeg)
            hadPhoto = true
            guard r.is_offer, r.price > 0 else {
                way = .hand
                hasDraft = vorher.1
                warne(T("add.notOffer"))
                return
            }
            core.gate.recordSuccessfulScan()
            hasDraft = true
            title = r.title
            shop = r.shop
            price = r.price.editable
            photoPrice = price
            if let code = Currencies.code(r.currency) { currency = code }
            if !r.url.isEmpty, link.isEmpty { link = r.url }
            // Ohne eingerichtete Auswertung steht hier ein Beispiel, nicht das eigene Foto: am Ergebnis sagen, wo es zählt.
            if core.analysis.isDemo { warne(T("add.demo")) }
            Haptics.success()
        } catch {
            (way, hasDraft) = vorher
            warne((error as? LocalizedError)?.errorDescription ?? T("add.failed"))
        }
    }

    private func fetchLink() async {
        guard !working, let url = PriceRules.normalizedURL(link) else { return }
        working = true
        warne("")
        offline = false
        linkFocused = false
        defer { working = false }
        let neueSeite = !filled.url.isEmpty && filled.url != url.absoluteString
        // Einen selbst getippten Preis ersetzt der Preis der neuen Seite: Das muss man lesen können.
        let eigenerPreis = neueSeite && !price.isEmpty && price != filled.price
        link = Self.kurz(url)
        if neueSeite { leavePage() }
        filled.url = url.absoluteString
        fetchedAt = nil
        varianten = []
        if shop.isEmpty, let host = url.host() {
            shop = PriceRules.shortHost(host)
            filled.shop = shop
        }
        do {
            let found = try await PriceFetcher().fetch(url)
            fetchedAt = Date()
            if title.isEmpty || title == filled.title, let t = found.title {
                title = PriceParser.decodeEntities(t)
                filled.title = title
            }
            hasDraft = true
            if found.needsChoice {
                varianten = found.variants
                variantChoice = VariantChoice(variants: found.variants)
                warne(T("status.error.variants"))
            } else {
                variantKey = found.variantKey
                fromOnly = found.isFromPrice
                if found.isFromPrice {
                    // Ein „ab“-Preis gehört vielleicht zu einer anderen Ausführung: nicht übernehmen, eintragen lassen.
                    adopt(found.currency)
                    warne(T("add.fromPrice"))
                } else {
                    take(price: found.price, currency: found.currency, shipping: found.shipping, stock: found.inStock)
                    if neueSeite { melde(T("add.newPage"), sichtbar: eigenerPreis) }
                }
            }
        } catch {
            hasDraft = true
            offline = (error as? PriceFetcher.Failure) == .network
            warne(offline ? T("status.error.network") : T("add.linkNoPrice"))
        }
    }

    private func melde(_ text: String, sichtbar: Bool) {
        UIAccessibility.post(notification: .announcement, argument: text)
        guard sichtbar else { return }
        message = text
        messageIsNote = true
    }

    /// „shop-a.example/p/1“: Den Anfang ergänzt die App beim Holen und Sichern selbst.
    static func kurz(_ url: URL) -> String {
        let text = url.absoluteString
        let kurz = text.hasPrefix("https://") ? String(text.dropFirst(8)) : text
        return PriceRules.normalizedURL(kurz)?.absoluteString == text ? kurz : text
    }

    /// Eine andere Adresse ist ein anderes Produkt: Was die vorige Seite eingetragen hat, geht, was der Nutzer geschrieben hat, bleibt.
    private func leavePage() {
        let left = filled.cleared(PageFill(title: title, shop: shop, price: price, shipping: shipping))
        if left.price.isEmpty, let pageCurrency, pageCurrency == currency { currency = Currencies.device }
        title = left.title
        shop = left.shop
        price = left.price
        shipping = left.shipping
        if !targetEdited {
            autoTarget = ""
            target = ""
        }
        pageCurrency = nil
        variantKey = ""
        inStock = nil
        fromOnly = false
        filled = PageFill()
        suggestTarget()
    }

    private func adopt(_ raw: String?) {
        pageCurrency = Currencies.code(raw)
        if let pageCurrency { currency = pageCurrency }
    }

    /// Gelesene Werte in die Felder übernehmen.
    private func take(price value: Double, currency code: String?, shipping ship: Double?, stock: Bool?) {
        price = value.editable
        filled.price = price
        adopt(code)
        if shipping.isEmpty || shipping == filled.shipping, let ship {
            shipping = ship.editable
            filled.shipping = shipping
        }
        inStock = stock
    }

    private func takeVariant(_ v: PriceParser.Variant) {
        variantKey = v.key
        varianten = []
        take(price: v.price, currency: v.currency, shipping: v.shipping, stock: v.inStock)
        let name = filled.named(title, variant: v.name)
        if name != title {
            title = name
            filled.title = name
        }
        warne("")
    }

    private func save() {
        guard !working else { return }
        let p = PriceParser.number(price), url = adresse ?? ""
        let samePage = !filled.url.isEmpty && url == filled.url
        // Stellt der Nutzer Preis oder Währung um, ist es seine Angabe und nicht mehr die der Seite.
        let fromPage = !fromOnly && filled.isPagePrice(price, link: url) && (pageCurrency == nil || pageCurrency == currency)
        // Im Reiter Foto kann jetzt auch ein getippter Preis stehen, ohne dass es ein Foto gab.
        let fromPhoto = (way == .photo && hadPhoto) || (!photoPrice.isEmpty && price == photoPrice)
        let w = Watch(title: title.trimmingCharacters(in: .whitespaces), shop: shop.trimmingCharacters(in: .whitespaces),
                      urlString: url, currency: currency, price: p,
                      source: fromPage ? .web : fromPhoto ? .photo : .manual,
                      targetPrice: PriceParser.number(target), shipping: PriceRules.shippingValue(shipping))
        w.shippingFromShop = samePage && !filled.shipping.isEmpty && shipping == filled.shipping
        if let fetchedAt, p != nil, fromPage || (fromOnly && samePage) {
            w.lastCheck = fetchedAt
            if !w.links.isEmpty {
                w.links[0].variantKey = variantKey
                w.links[0].inStock = inStock
                w.links[0].checkedAt = fetchedAt
                w.links[0].readAt = fromPage ? fetchedAt : nil
                w.links[0].currency = pageCurrency
                if fromOnly {
                    w.links[0].price = nil
                    w.links[0].error = "from"
                }
            }
        }
        context.insert(w)
        try? context.save()
        Haptics.success()
        Task {
            _ = await Reminders.requestPermission()
            // Foto oder Handeingabe mit Link: gleich einmal nachsehen, was die Shop-Seite sagt.
            if !url.isEmpty, w.lastCheck == nil {
                await WatchService.check(w)
                try? context.save()
            }
        }
        dismiss()
    }

    // MARK: Fotos

    /// Nur für Bildschirmfotos: das Blatt in einem bestimmten Zustand, ohne Kamera und Netz.
    private func zeigeFuersFoto(_ form: String) {
        func ausgefuellt() {
            title = T("demo.w1")
            shop = "shop-a.example"
            price = 284.0.editable
        }
        func geholt(preis: Bool) {
            way = .link
            hasDraft = true
            ausgefuellt()
            if !preis { price = "" }
            link = "shop-a.example/p/1"
            fetchedAt = preis ? now : nil
            filled = PageFill(url: "https://shop-a.example/p/1", title: title, shop: shop, price: price)
        }
        switch form {
        case "foto": way = .photo
        case "foto-laedt":
            way = .photo
            working = true
        case "foto-gelesen":
            way = .photo
            hasDraft = true
            hadPhoto = true
            ausgefuellt()
        case "foto-ohne":
            way = .hand
            hadPhoto = true
            message = T("add.notOffer")
        case "zustimmung":
            way = .photo
            spaeter {
                showConsent = true
                Task {
                    // Zwei Blätter übereinander: dieses und die Zustimmung. Schon wenn sie hochfährt, erscheint die Seite dahinter.
                    await ShotDemo.warteAufFenster(ganzOffen: false) { $0.count >= 2 }
                    wartetAufsFoto = false
                }
            }
        case "link": way = .link
        case "link-tippen":
            zeigeSpaetestens()
            way = .link
            link = "shop-a.example/p/1"
            spaeter(tippeLink)
        case "link-fehler":
            zeigeSpaetestens()
            way = .link
            spaeter(noLink)
        case "link-laedt", "ausfuehrung":
            way = .link
            link = "https://shop-a.example/p/1"
            working = true
            if form == "ausfuehrung" {
                spaeter { variantChoice = VariantChoice(variants: Self.beispielVarianten) }
            }
        case "link-geholt": geholt(preis: true)
        case "link-anders":
            geholt(preis: true)
            link = "shop-d.example/p/7"
        case "link-ohne":
            geholt(preis: false)
            message = T("add.linkNoPrice")
        case "link-dann-foto":
            geholt(preis: false)
            way = .photo
        case "ausfuehrung-offen":
            geholt(preis: false)
            fetchedAt = now
            varianten = Self.beispielVarianten
        case "hand":
            way = .hand
            ausgefuellt()
        default: break
        }
    }

    /// Kommt die Tastatur nicht, zeigt das Foto die Seite trotzdem.
    private func zeigeSpaetestens() {
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(8))
            wartetAufsFoto = false
        }
    }

    private static var beispielVarianten: [PriceParser.Variant] {
        let demo = [("Schwarz, 128 GB", 299.0, true), ("Schwarz, 256 GB", 349.0, true), ("Weiß, 128 GB", 289.0, false)]
        return demo.map { PriceParser.Variant(key: $0.0, name: $0.0, price: $0.1, currency: "EUR", inStock: $0.2) }
    }

    private func spaeter(_ tu: @escaping () -> Void) {
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(700))
            tu()
        }
    }
}

/// Drei Wege als Reiter, 44 hoch, mit Unterstrich.
private struct Reiter: View {
    @Binding var way: AddWatchView.Way
    let onWechsel: () -> Void
    var mass = Mass()

    /// Passen die Wörter nicht nebeneinander, werden alle gleich kleiner, höchstens auf 0,7.
    private var size: CGFloat {
        let platz = (Screen.width - 40) / 3 - 4, voll = min(mass.size(.neben), 25)
        let breit = AddWatchView.Way.allCases.map { Typo.width($0.label, voll, .medium) }.max() ?? 0
        return breit > platz ? max(voll * 0.7, voll * platz / breit) : voll
    }

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AddWatchView.Way.allCases, id: \.self) { w in
                let an = way == w
                Button {
                    way = w
                    onWechsel()
                } label: {
                    Text(w.label).font(.custom(Typo.face(an ? .medium : .regular), fixedSize: size)).lineLimit(1)
                        .foregroundStyle(an ? Palette.ink : Palette.muted)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .overlay(alignment: .bottom) { Rectangle().fill(an ? Palette.accent : Palette.hair).frame(height: an ? 2 : 1) }
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(an ? .isSelected : [])
            }
        }
    }
}

/// Kamera, Bilder-Auswahl, Bezahlseite, Zustimmung und Ausführungen über dem Blatt.
private struct Blaetter: ViewModifier {
    @Environment(CoreServices.self) private var core
    @Binding var showCamera: Bool
    @Binding var showPaywall: Bool
    @Binding var showLibrary: Bool
    @Binding var showConsent: Bool
    @Binding var pickerItem: PhotosPickerItem?
    @Binding var variantChoice: VariantChoice?
    let onPhoto: (Data) -> Void
    let onConsent: () -> Void
    let onConsentClosed: () -> Void
    let onVariant: (PriceParser.Variant) -> Void

    func body(content: Content) -> some View {
        content
            .fullScreenCover(isPresented: $showCamera) { CameraPicker(onImage: onPhoto).ignoresSafeArea() }
            .fullScreenCover(isPresented: $showPaywall) { Bezahlseite { showPaywall = false }.environment(core) }
            .photosPicker(isPresented: $showLibrary, selection: $pickerItem, matching: .images)
            .sheet(isPresented: $showConsent, onDismiss: onConsentClosed) { ZustimmungSheet(dienst: core.config.aiService.name, onJa: onConsent) }
            .sheet(item: $variantChoice) { choice in VariantSheet(variants: choice.variants, pick: onVariant) }
    }
}

/// Zustimmung vor dem ersten Foto. Nur der Text rollt, die Knöpfe stehen immer da.
struct ZustimmungSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    let dienst: String
    let onJa: () -> Void
    @State private var textHoch: CGFloat = 400
    @State private var knopfHoch: CGFloat = 130
    @State private var platz: CGFloat = 400

    var body: some View {
        VStack(spacing: 0) {
            text
            knoepfe
        }
        .presentationDetents(typeSize.isAccessibilitySize ? [.large] : [.height(textHoch + knopfHoch)])
        .presentationBackground(Palette.sheet)
    }

    private var text: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Titel(T("consent.short.title", dienst))
                absatz(T("consent.head.out"), T("consent.body.out", dienst))
                absatz(T("consent.head.stored"), T("consent.body.stored"))
                absatz(T("consent.head.stays"), T("consent.body.stays"))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20).padding(.top, 20)
            .hoehe($textHoch)
        }
        .scrollBounceBehavior(.basedOnSize)
        .hoehe($platz)
    }

    private func absatz(_ kopf: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(kopf).schrift(.neben, .semibold).foregroundStyle(Palette.ink)
            Text(text).schrift(.neben).foregroundStyle(Palette.muted)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, typeSize.isAccessibilitySize ? 24 : 16)
        .accessibilityElement(children: .combine)
    }

    private var knoepfe: some View {
        VStack(spacing: typeSize.isAccessibilitySize ? 8 : 0) {
            BlockButton(title: T("consent.short.agree"), action: onJa).accessibilityIdentifier("consentAgree")
            TextKnopf(title: T("action.cancel")) { dismiss() }
        }
        .padding(.horizontal, 20).padding(.top, typeSize.isAccessibilitySize ? 12 : 24)
        .background(Palette.sheet.ignoresSafeArea(edges: .bottom))
        // Passt der Text nicht ganz darüber, trennt eine Haarlinie.
        .overlay(alignment: .top) { if textHoch > platz + 1 { GaugeRule() } }
        .hoehe($knopfHoch)
    }
}

/// Kamera für das Preisschild (UIKit-Brücke). Das Foto wird nur zum Auslesen übertragen; die App legt es nicht ab.
struct CameraPicker: UIViewControllerRepresentable {
    let onImage: (Data) -> Void
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let c = UIImagePickerController()
        c.sourceType = UIImagePickerController.isSourceTypeAvailable(.camera) ? .camera : .photoLibrary
        c.delegate = context.coordinator
        return c
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: CameraPicker
        init(_ parent: CameraPicker) { self.parent = parent }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let img = info[.originalImage] as? UIImage, let data = img.jpegData(compressionQuality: 0.7) { parent.onImage(data) }
            parent.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) { parent.dismiss() }
    }
}

/// Merkt sich, ob die Zwischenablage gefüllt ist, auch nach der Rückkehr aus dem Shop.
private struct ClipWatch: ViewModifier {
    @Binding var filled: Bool
    @Environment(\.scenePhase) private var phase

    func body(content: Content) -> some View {
        content
            .onAppear(perform: look)
            .onChange(of: phase) { _, now in if now == .active { look() } }
            .onReceive(NotificationCenter.default.publisher(for: UIPasteboard.changedNotification)) { _ in look() }
    }

    private func look() {
        // Auf Fotos zählt nur, was der Aufruf selbst hineingelegt hat.
        filled = ShotDemo.isShot ? ShotDemo.paste != nil : UIPasteboard.general.hasURLs || UIPasteboard.general.hasStrings
    }
}

/// „Einfügen“ von iOS im Aussehen des großen Knopfs. Nur dieser Knopf darf die Zwischenablage ohne Rückfrage lesen, und nur beim Antippen.
struct PasteBar: UIViewRepresentable {
    let onText: (String) -> Void

    func makeUIView(context: Context) -> Host {
        let host = Host()
        host.onText = onText
        let accepted = UIPasteConfiguration(forAccepting: NSURL.self)
        accepted.addTypeIdentifiers(forAccepting: NSString.self)
        host.pasteConfiguration = accepted
        let look = UIPasteControl.Configuration()
        look.baseBackgroundColor = UIColor(Palette.accent)
        look.baseForegroundColor = UIColor(Palette.onAccent)
        look.cornerStyle = .fixed
        look.cornerRadius = Palette.radius
        look.displayMode = .iconAndLabel
        let control = UIPasteControl(configuration: look)
        control.target = host
        control.translatesAutoresizingMaskIntoConstraints = false
        host.addSubview(control)
        NSLayoutConstraint.activate([
            control.leadingAnchor.constraint(equalTo: host.leadingAnchor), control.trailingAnchor.constraint(equalTo: host.trailingAnchor),
            control.topAnchor.constraint(equalTo: host.topAnchor), control.bottomAnchor.constraint(equalTo: host.bottomAnchor)
        ])
        return host
    }

    func updateUIView(_ host: Host, context: Context) { host.onText = onText }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView host: Host, context: Context) -> CGSize? {
        CGSize(width: proposal.width ?? 300, height: context.environment.dynamicTypeSize.isAccessibilitySize ? 84 : 56)
    }

    final class Host: UIView {
        var onText: ((String) -> Void)?

        private func loads(_ item: NSItemProvider) -> Bool { item.canLoadObject(ofClass: NSURL.self) || item.canLoadObject(ofClass: NSString.self) }

        override func canPaste(_ itemProviders: [NSItemProvider]) -> Bool { itemProviders.contains(where: loads) }

        override func paste(itemProviders: [NSItemProvider]) {
            guard let item = itemProviders.first(where: loads) else { return }
            // Text zuerst: Ein geteilter Satz mit Link darin geht auch.
            if item.canLoadObject(ofClass: NSString.self) {
                _ = item.loadObject(ofClass: NSString.self) { [weak self] value, _ in self?.hand((value as? NSString) as String?) }
            } else {
                _ = item.loadObject(ofClass: NSURL.self) { [weak self] value, _ in self?.hand((value as? NSURL)?.absoluteString) }
            }
        }

        private func hand(_ text: String?) {
            guard let text else { return }
            DispatchQueue.main.async { self.onText?(text) }
        }
    }
}
