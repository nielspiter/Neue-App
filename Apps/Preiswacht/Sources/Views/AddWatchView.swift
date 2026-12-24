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

    /// Der Preis zählt nur als „Shop-Seite“, wenn er unverändert von genau dieser Seite kommt.
    func isPagePrice(_ value: String, link: String) -> Bool { !price.isEmpty && value == price && link == url }
}

/// Hinzufügen (P1): Foto (Preisschild, Bildschirmfoto) · Link · von Hand. Alle drei Wege enden im selben Formular.
struct AddWatchView: View {
    enum Way: String, CaseIterable {
        case photo, link, hand
        var label: String {
            switch self {
            case .photo: return T("add.way.photo")
            case .link: return T("add.way.link")
            case .hand: return T("add.way.hand")
            }
        }
    }

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @Environment(AppNav.self) private var nav
    @State private var way: Way = .photo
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
    @State private var consent = false
    @State private var showConsent = false
    /// Felder erst zeigen, wenn es etwas zu prüfen gibt (nach dem Auslesen) oder beim Weg „Von Hand“.
    @State private var hasDraft = false
    @State private var variantChoice: VariantChoice?
    @State private var variantKey = ""
    @State private var inStock: Bool?
    /// Was die zuletzt geholte Seite eingetragen hat (vom Nutzer geänderter Preis oder Versand zählt als eigener).
    @State private var filled = PageFill()
    /// Preis, den das Auslesen des Fotos eingetragen hat.
    @State private var photoPrice = ""
    /// Was nach der Zustimmung geöffnet wird.
    @State private var afterConsent: (() -> Void)?
    @State private var showLibrary = false
    @State private var typing = false
    /// Liegt etwas in der Zwischenablage? Nur nachsehen, nicht lesen: Sonst fragt iOS nach.
    @State private var canPaste = false
    @FocusState private var linkFocused: Bool
    @State private var consentHeight: CGFloat = 440
    /// Höhe des Link-Felds und der Zeile, die im Reiter Foto an seiner Stelle steht: So sitzt das Schild in beiden Reitern gleich.
    @State private var fieldHeight: CGFloat = 0
    @State private var lineHeight: CGFloat = 0
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.jetzt) private var now

    /// Reiter Foto, bevor etwas gelesen ist: Preisschild in der Mitte, Kamera unten am Daumen.
    private var photoStart: Bool { way == .photo && !working && !hasDraft }
    /// Reiter Link, bevor eine Seite geholt ist: dasselbe Schild, darunter Feld und Knopf.
    private var linkStart: Bool { way == .link && !hasDraft }
    private var hasForm: Bool { way == .hand || hasDraft }
    /// Mit Tastatur, und auf dem kleinen iPhone auch mit Hinweis oder sehr großer Schrift, gehört der Platz dem Feld.
    private var showsLinkTag: Bool {
        !linkFocused && !(Screen.isSmall && (typeSize.isAccessibilitySize || !message.isEmpty))
    }

    var body: some View {
        NavigationStack {
            GeometryReader { geo in content(geo.size.height) }
            .background(Palette.paper)
            // Die Knöpfe stehen immer ganz da, auch über der Tastatur; das Formular rollt darunter.
            .safeAreaInset(edge: .bottom, spacing: 0) { foot }
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button(T("action.cancel")) { dismiss() } } }
            .onAppear {
                nav.addSeen = true
                if ShotDemo.addLink { way = .link }
                if ShotDemo.fillHand {
                    way = .hand
                    title = T("demo.w1")
                    shop = "shop-a.example"
                    price = 284.0.editable
                }
                consent = AIConsent.isGiven(for: core.config.aiService)
                if let shot = ShotDemo.paste { UIPasteboard.general.string = shot }
                if (!ShotDemo.isOn && UIPasteboard.general.hasURLs && !hasDraft) || nav.addByLink { way = .link }
                if ShotDemo.linkError || ShotDemo.consentSheet {
                    Task {
                        try? await Task.sleep(for: .milliseconds(600))
                        if ShotDemo.consentSheet { showConsent = true } else { noLink() }
                    }
                }
            }
            .modifier(ClipWatch(filled: $canPaste))
            // Der Hinweis galt der vorigen Eingabe.
            .onChange(of: link) { _, _ in if linkStart, !working { message = "" } }
            .onChange(of: pickerItem) { _, item in
                guard let item else { return }
                Task {
                    if let data = try? await item.loadTransferable(type: Data.self) { await read(data) }
                    pickerItem = nil
                }
            }
            .fullScreenCover(isPresented: $showCamera) {
                CameraPicker { data in Task { await read(data) } }.ignoresSafeArea()
            }
            .fullScreenCover(isPresented: $showPaywall) { Bezahlseite { showPaywall = false }.environment(core) }
            .photosPicker(isPresented: $showLibrary, selection: $pickerItem, matching: .images)
            .sheet(isPresented: $showConsent, onDismiss: {
                if consent { afterConsent?() }
                afterConsent = nil
            }) { consentSheet }
            .sheet(item: $variantChoice) { choice in
                VariantSheet(variants: choice.variants) { v in
                    variantKey = v.key
                    take(price: v.price, currency: v.currency, shipping: v.shipping, stock: v.inStock)
                    if !v.name.isEmpty {
                        title = v.name
                        filled.title = title
                    }
                    message = ""
                }
            }
        }
    }

    /// Abstand des Inhalts zum Fuß.
    private static let below: CGFloat = 20

    private func content(_ height: CGFloat) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("add.title")).font(Typo.head(34)).foregroundStyle(Palette.ink)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                picker.padding(.top, 16)
                switch way {
                case .photo: photoPart
                case .link: linkPart
                case .hand: EmptyView()
                }
                if !message.isEmpty, !linkStart { notice.padding(.top, 16) }
                if hasForm { form.padding(.top, 20) }
            }
            .padding(.horizontal, 20).padding(.top, 8).padding(.bottom, linkStart ? 0 : Self.below)
            .frame(minHeight: height, alignment: .top)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    private var notice: some View {
        Text(message).font(Typo.text(15, .medium)).foregroundStyle(Palette.up).fixedSize(horizontal: false, vertical: true)
    }

    /// Fester Fuß: je Reiter genau ein voller Knopf, bei Foto und Link an derselben Stelle.
    @ViewBuilder private var foot: some View {
        if hasForm {
            bar {
                BlockButton(title: T("add.save"), action: save)
                    .disabled(!canSave)
                    .accessibilityIdentifier("saveWatch")
            }
        } else if photoStart {
            startFoot {
                photoLine.padding(.bottom, 12)
                BlockButton(title: T("add.camera"), symbol: "camera") { ask { showCamera = true } }
                    .accessibilityIdentifier("cameraArea")
                textButton(T("add.library")) { ask { showLibrary = true } }
            }
        } else if linkStart {
            startFoot {
                if !message.isEmpty { notice.frame(maxWidth: .infinity, alignment: .leading).padding(.bottom, 4) }
                linkField
                    .onGeometryChange(for: CGFloat.self, of: { $0.size.height }) { fieldHeight = $0 }
                    .background { photoLine.hidden().onGeometryChange(for: CGFloat.self, of: { $0.size.height }) { lineHeight = $0 } }
                    .padding(.bottom, 12)
                linkAction
                // Mit Tastatur zählt der Platz; „Von Hand“ steht dann noch oben bei den Reitern.
                if !linkFocused {
                    textButton(T("add.byHand")) {
                        way = .hand
                        message = ""
                    }
                    .accessibilityIdentifier("byHand")
                }
            }
        }
    }

    private var photoLine: some View {
        Text(T("add.photo.short")).font(Typo.text(17)).foregroundStyle(Palette.ink)
            .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
    }

    private func startFoot<Inhalt: View>(@ViewBuilder _ inhalt: () -> Inhalt) -> some View {
        VStack(spacing: 8) { inhalt() }
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .padding(.horizontal, 20).padding(.bottom, 8)
            .background(Palette.paper.ignoresSafeArea(edges: .bottom))
    }

    private func textButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(Typo.text(17, .medium)).foregroundStyle(Palette.accent)
                .frame(maxWidth: .infinity, minHeight: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func bar<Knopf: View>(@ViewBuilder _ button: () -> Knopf) -> some View {
        button()
            .padding(.horizontal, 20).padding(.vertical, 12)
            .background(Palette.paper.ignoresSafeArea(edges: .bottom))
            .overlay(alignment: .top) { GaugeRule() }
    }

    /// Der volle Knopf im Reiter Link: Ist das Feld leer, fügt er den kopierten Link ein, sonst holt er den Preis.
    @ViewBuilder private var linkAction: some View {
        if !link.trimmingCharacters(in: .whitespaces).isEmpty {
            BlockButton(title: working ? T("detail.checking") : T("add.fetch"), action: submitLink)
                .disabled(working)
                .accessibilityIdentifier("fetchLink")
        } else if canPaste {
            // Der Knopf von iOS: Er liest erst beim Antippen und ohne Rückfrage.
            PasteBar(onText: pasted).accessibilityIdentifier("pasteLink")
        } else {
            BlockButton(title: T("add.pasteLink"), action: noLink).accessibilityIdentifier("pasteLink")
        }
    }

    private func noLink() {
        message = T("add.link.missing")
        UIAccessibility.post(notification: .announcement, argument: message)
        // Erst nach dem Ende der laufenden Eingabe: „Öffnen“ auf der Tastatur nimmt dem Feld sonst den Fokus gleich wieder weg.
        Task { linkFocused = true }
    }

    /// „Öffnen“ auf der Tastatur und der Knopf tun dasselbe: den Preis holen oder sagen, was fehlt.
    private func submitLink() {
        guard !working else { return }
        if PriceRules.normalizedURL(link) == nil { noLink() } else { Task { await fetchLink() } }
    }

    /// Ein kopierter Link wird mit einem Tipp geholt.
    private func pasted(_ text: String) {
        guard let url = PriceRules.normalizedURL(text) else { return noLink() }
        link = url.absoluteString
        Task { await fetchLink() }
    }

    /// Drei Wege als eckige Schalter mit Unterstrich (keine Standard-Segmente).
    private var picker: some View {
        HStack(spacing: 0) {
            ForEach(Way.allCases, id: \.self) { w in
                Button {
                    way = w
                    message = ""
                } label: {
                    VStack(spacing: way == w ? 9 : 10) {
                        Text(w.label).font(Typo.text(15, way == w ? .medium : .regular))
                        Rectangle().fill(way == w ? Palette.accent : Palette.hair).frame(height: way == w ? 2 : 1)
                    }
                    .foregroundStyle(way == w ? Palette.ink : Palette.muted)
                    .lineLimit(1).minimumScaleFactor(0.7)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .bottom)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(way == w ? .isSelected : [])
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    /// Reiter Foto: ein gezeichnetes Preisschild, ein Satz, ein Knopf.
    @ViewBuilder private var photoPart: some View {
        if working {
            HStack(spacing: 10) {
                ProgressView()
                Text(T("add.reading")).font(Typo.text(15, .medium)).foregroundStyle(Palette.ink)
            }
            .frame(maxWidth: .infinity, minHeight: 120)
        } else if hasDraft {
            BlockButton(title: T("add.camera.again"), symbol: "camera", filled: false) { ask { showCamera = true } }.padding(.top, 20)
        } else {
            exampleTag(84.9.money(Currencies.device), size: PriceTag.big)
        }
    }

    /// Das Schild am Faden in der Mitte der freien Fläche.
    private func exampleTag(_ text: String, size: CGFloat) -> some View {
        VStack(spacing: 12) {
            Spacer(minLength: 0)
            PriceTag(text: text, size: size)
            // Die Bezeichnung bleibt kleiner als das, was auf dem Schild steht.
            Text(T("add.example")).font(Typo.label).foregroundStyle(Palette.muted).dynamicTypeSize(...DynamicTypeSize.accessibility1)
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity)
        .accessibilityHidden(true)
    }

    /// Einmalig vor dem ersten Foto um Zustimmung fragen, als eigenes Blatt.
    private func ask(_ next: @escaping () -> Void) {
        if consent { next() } else {
            afterConsent = next
            showConsent = true
        }
    }

    private var consentSheet: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(T("consent.short.title", core.config.aiService.name)).font(Typo.head(24, .title)).foregroundStyle(Palette.ink)
                Text(T("consent.short.body", core.config.aiService.name)).font(Typo.text(16)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                BlockButton(title: T("consent.short.agree")) {
                    core.giveAIConsent()
                    consent = true
                    showConsent = false
                }
                Button(T("action.cancel")) { showConsent = false }
                    .font(Typo.text(15, .medium)).foregroundStyle(Palette.muted).frame(maxWidth: .infinity, minHeight: 44)
            }
            // Größer brechen lange Wörter mitten durch.
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .padding(.horizontal, 24).padding(.top, 28).padding(.bottom, 8)
            .onGeometryChange(for: CGFloat.self, of: { $0.size.height }) { consentHeight = $0 }
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Palette.paper)
        // Genau so hoch wie Text und beide Knöpfe; passt das nicht auf den Schirm, rollt es.
        .presentationDetents([.height(consentHeight)])
    }

    /// Reiter Link: erst das Schild mit einer Adresse, das Feld steht unten beim Knopf; nach dem Holen das Feld oben, darunter das Formular.
    @ViewBuilder private var linkPart: some View {
        if hasDraft {
            VStack(alignment: .leading, spacing: 8) {
                linkField
                Button(action: submitLink) {
                    Text(working ? T("detail.checking") : T("add.fetch")).font(Typo.text(17, .medium)).foregroundStyle(Palette.accent)
                        .frame(minHeight: 44).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(working)
            }
            .padding(.top, 28)
        } else if showsLinkTag {
            // Das Feld ist höher als die Zeile im Reiter Foto. Um genau so viel beginnt die Fläche tiefer, dann bleibt die Mitte gleich.
            // Dafür entfällt der Abstand unten; auf dem kleinen iPhone stieße „Beispiel“ sonst an das Feld.
            exampleTag("shop.example/…", size: 24).padding(.top, max(0, fieldHeight - lineHeight - Self.below))
        }
    }

    private var linkField: some View {
        TextField(T("add.way.link"), text: $link, prompt: Text(verbatim: "https://").foregroundStyle(Palette.placeholder))
            .keyboardType(.URL).textInputAutocapitalization(.never).autocorrectionDisabled()
            .submitLabel(.go).onSubmit(submitLink)
            .focused($linkFocused)
            .font(Typo.text(17)).foregroundStyle(Palette.ink)
            .accessibilityIdentifier("linkField")
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .padding(.horizontal, 16)
            .frame(minHeight: 56)
            .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).strokeBorder(Palette.line, lineWidth: 1))
    }

    /// Erst der Preis groß mit der Goldlinie darunter, dann die Angaben als schmale Zeilen.
    private var form: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("add.price")).font(Typo.label).foregroundStyle(Palette.muted)
            HStack(alignment: .center, spacing: 12) {
                TextField(T("add.price"), text: $price, prompt: Text(verbatim: 0.0.editable).foregroundStyle(Palette.placeholder))
                    .keyboardType(.decimalPad)
                    .font(Typo.price(64, .bold, .largeTitle)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: price.count < 8 && !typeSize.isAccessibilitySize, vertical: false)
                    .onChange(of: price) { _, _ in suggestTarget() }
                    .accessibilityIdentifier("priceField")
                CurrencyMenu(code: $currency)
                Spacer(minLength: 0)
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            // Preis bekannt: den Wunschpreis gleich an der Goldlinie ziehen. Sonst ein einfaches Feld.
            if let base = totalToday {
                GapLine(current: base, target: PriceParser.number(target) ?? PriceRules.suggestedTarget(base), currency: currency)
                GoldLine(steps: [.init(date: now, price: base)],
                         target: Binding(get: { PriceParser.number(target) ?? PriceRules.suggestedTarget(base) },
                                         set: { new in target = new.map(\.editable) ?? ""; targetEdited = true }),
                         currency: currency, now: now, lineAt: 92, compact: true) { typing = true }
                    .padding(.top, 12)
                    .alert(T("detail.target"), isPresented: $typing) {
                        TextField(T("detail.target"), text: $target).keyboardType(.decimalPad)
                        Button(T("action.save")) { targetEdited = true }
                    }
            }
            VStack(spacing: 0) {
                field(T("add.product"), text: $title)
                field(T("add.shop"), text: $shop)
                field(T("add.shipping"), text: $shipping, decimal: true, placeholder: T("add.shipping.placeholder"))
                    .onChange(of: shipping) { _, _ in suggestTarget() }
                if totalToday == nil {
                    field(T("detail.target"), text: $target, decimal: true)
                        .onChange(of: target) { _, new in if new != autoTarget { targetEdited = true } }
                }
                if way != .link { field(T("add.linkShort"), text: $link, url: true, placeholder: "https://…") }
                GaugeRule()
            }
            .padding(.top, 12)
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    /// Preis heute plus Versand (Grundlage für Vorschlag und Schnellknöpfe).
    private var totalToday: Double? {
        PriceRules.total(price: PriceParser.number(price), shipping: PriceRules.shippingValue(shipping))
    }

    private func suggestTarget() {
        guard !targetEdited, let t = totalToday else { return }
        autoTarget = PriceRules.suggestedTarget(t).editable
        target = autoTarget
    }

    /// Zeile mit Bezeichnung links und Eingabe rechts; in sehr großer Schrift untereinander. Tippen in die Zeile trifft das Feld.
    private func field(_ label: String, text: Binding<String>, decimal: Bool = false, url: Bool = false,
                       placeholder: String = "") -> some View {
        FlexRow(spacing: 16) {
            Text(label).font(Typo.text(17)).foregroundStyle(Palette.muted).layoutPriority(1)
            TextField(label, text: text, prompt: Text(placeholder).foregroundStyle(Palette.placeholder))
                .keyboardType(decimal ? .decimalPad : url ? .URL : .default)
                .textInputAutocapitalization(url ? .never : .sentences)
                .autocorrectionDisabled(url)
                .multilineTextAlignment(typeSize.isAccessibilitySize ? .leading : .trailing)
                .font(decimal ? Typo.price(17, .regular, .body) : Typo.text(17)).foregroundStyle(Palette.ink)
                .frame(minHeight: 52)
        }
        .overlay(alignment: .top) { GaugeRule() }
    }

    private var canSave: Bool { !title.trimmingCharacters(in: .whitespaces).isEmpty && (PriceParser.number(price) != nil || PriceRules.normalizedURL(link) != nil) }

    private func read(_ data: Data) async {
        guard core.gate.canScan else { showPaywall = true; return }
        working = true
        message = ""
        defer { working = false }
        let jpeg = UIImage(data: data)?.jpegData(compressionQuality: 0.7) ?? data
        do {
            let r = try await core.analysis.analyze(TagReading.self, imageJPEG: jpeg)
            guard r.is_offer, r.price > 0 else { message = T("add.notOffer"); way = .hand; return }
            core.gate.recordSuccessfulScan()
            hasDraft = true
            title = r.title
            shop = r.shop
            price = r.price.editable
            photoPrice = price
            if let code = Currencies.code(r.currency) { currency = code }
            if !r.url.isEmpty, link.isEmpty { link = r.url }
            // Ohne eingerichtete Auswertung steht hier ein Beispiel, nicht das eigene Foto: am Ergebnis sagen, wo es zählt.
            if core.analysis.isDemo { message = T("add.demo") }
            Haptics.success()
        } catch {
            message = (error as? LocalizedError)?.errorDescription ?? T("add.failed")
        }
    }

    private func fetchLink() async {
        guard !working, let url = PriceRules.normalizedURL(link) else { return }
        working = true
        message = ""
        linkFocused = false
        defer { working = false }
        link = url.absoluteString
        if filled.url != link { leavePage() }
        filled.url = link
        if shop.isEmpty, let host = url.host() {
            shop = PriceRules.shortHost(host)
            filled.shop = shop
        }
        do {
            let found = try await PriceFetcher().fetch(url)
            if title.isEmpty || title == filled.title, let t = found.title {
                title = PriceParser.decodeEntities(t)
                filled.title = title
            }
            hasDraft = true
            if found.needsChoice {
                variantChoice = VariantChoice(variants: found.variants)
                message = T("status.error.variants")
            } else {
                variantKey = found.variantKey
                fromOnly = found.isFromPrice
                if found.isFromPrice {
                    // Ein „ab“-Preis gehört vielleicht zu einer anderen Ausführung: nicht übernehmen, eintragen lassen.
                    adopt(found.currency)
                    message = T("add.fromPrice")
                } else {
                    take(price: found.price, currency: found.currency, shipping: found.shipping, stock: found.inStock)
                }
            }
        } catch {
            hasDraft = true
            message = (error as? PriceFetcher.Failure) == .network ? T("status.error.network") : T("add.linkNoPrice")
        }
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

    private func save() {
        guard !working else { return }
        let typed = link.trimmingCharacters(in: .whitespaces)
        // Nach dem Holen steht eine andere Adresse im Feld: erst deren Preis zeigen, nicht den der vorigen Seite unter ihr sichern.
        if way == .link, !filled.url.isEmpty, typed != filled.url, PriceRules.normalizedURL(link) != nil {
            Task { await fetchLink() }
            return
        }
        let p = PriceParser.number(price)
        let url = PriceRules.normalizedURL(link)
        let samePage = !filled.url.isEmpty && typed == filled.url
        // Stellt der Nutzer Preis oder Währung um, ist es seine Angabe und nicht mehr die der Seite.
        let fromPage = !fromOnly && filled.isPagePrice(price, link: typed) && (pageCurrency == nil || pageCurrency == currency)
        let fromPhoto = way == .photo || (!photoPrice.isEmpty && price == photoPrice)
        let w = Watch(title: title.trimmingCharacters(in: .whitespaces), shop: shop.trimmingCharacters(in: .whitespaces),
                      urlString: url?.absoluteString ?? "", currency: currency, price: p,
                      source: fromPage ? .web : fromPhoto ? .photo : .manual,
                      targetPrice: PriceParser.number(target), shipping: PriceRules.shippingValue(shipping))
        w.shippingFromShop = samePage && !filled.shipping.isEmpty && shipping == filled.shipping
        if url != nil, p != nil, fromPage || (fromOnly && samePage) {
            w.lastCheck = Date()
            if !w.links.isEmpty {
                w.links[0].variantKey = variantKey
                w.links[0].inStock = inStock
                w.links[0].checkedAt = Date()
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
            if url != nil, w.lastCheck == nil {
                await WatchService.check(w)
                try? context.save()
            }
        }
        dismiss()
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
