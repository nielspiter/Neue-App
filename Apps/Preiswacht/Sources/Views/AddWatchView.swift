import SwiftUI
import SwiftData
import PhotosUI
import PhotoCore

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
    /// Versand, wie ihn die Shop-Seite nannte (vom Nutzer geänderter Versand zählt als eigener).
    @State private var shopShipping = ""
    /// Was nach der Zustimmung geöffnet wird.
    @State private var afterConsent: (() -> Void)?
    @State private var showLibrary = false
    @State private var typing = false
    @State private var clipHasURL = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text(T("add.title")).font(Typo.head(34)).foregroundStyle(Palette.ink)
                    picker
                    if clipHasURL, way == .link { clipBox }
                    switch way {
                    case .photo: photoPart
                    case .link: linkPart
                    case .hand: EmptyView()
                    }
                    if !message.isEmpty {
                        Text(message).font(Typo.text(14, .medium)).foregroundStyle(Palette.up)
                    }
                    if way == .hand || hasDraft {
                        form
                    }
                }
                .padding(20)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Palette.paper)
            // Der Knopf steht immer ganz da, das Formular rollt darunter.
            .safeAreaInset(edge: .bottom) {
                if way == .hand || hasDraft {
                    BlockButton(title: T("add.save"), action: save)
                        .disabled(!canSave)
                        .accessibilityIdentifier("saveWatch")
                        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                        .padding(.horizontal, 20).padding(.top, 12).padding(.bottom, 12)
                        .background(Palette.paper.ignoresSafeArea(edges: .bottom))
                        .overlay(alignment: .top) { Rectangle().fill(Palette.hair).frame(height: 1) }
                }
            }
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button(T("action.cancel")) { dismiss() } } }
            .onAppear {
                if ShotDemo.fillHand {
                    way = .hand
                    title = T("demo.w1")
                    shop = "shop-a.example"
                    price = 284.0.editable
                }
                consent = AIConsent.isGiven(for: core.config.aiService)
                // Nur prüfen, OB ein Link kopiert ist (ohne Einfüge-Rückfrage); gelesen wird erst beim Tippen auf „Einfügen“.
                clipHasURL = !ShotDemo.isOn && UIPasteboard.general.hasURLs
                if (clipHasURL && !hasDraft) || nav.addByLink { way = .link }
            }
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
                    if !v.name.isEmpty { title = v.name }
                    message = ""
                }
            }
        }
    }

    /// „Link erkannt“-Kasten (aus Entwurf V4 übernommen): ein kopierter Link wird mit einem Tipp bewacht.
    private var clipBox: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("add.clip.title").upper).font(Typo.label).foregroundStyle(Palette.muted)
            Text(T("add.clip.hint")).font(Typo.text(15, .medium)).foregroundStyle(Palette.ink)
            PasteButton(payloadType: URL.self) { urls in
                guard let url = urls.first else { return }
                Task { @MainActor in
                    link = url.absoluteString
                    way = .link
                    clipHasURL = false
                    await fetchLink()
                }
            }
            .buttonBorderShape(.roundedRectangle(radius: Palette.radius))
            .tint(Palette.accent)
            .labelStyle(.titleAndIcon)
            .accessibilityIdentifier("pasteLink")
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .clipShape(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous)).overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.hair, lineWidth: 1))
    }

    /// Drei Wege als eckige Schalter mit Unterstrich (keine Standard-Segmente).
    private var picker: some View {
        HStack(spacing: 0) {
            ForEach(Way.allCases, id: \.self) { w in
                Button {
                    way = w
                    message = ""
                } label: {
                    VStack(spacing: 6) {
                        Text(w.label.upper).font(Typo.label)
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

    /// Reiter Foto: nur die Kamerafläche und der Knopf (Design-Abnahme D5).
    @ViewBuilder private var photoPart: some View {
        if working {
            HStack(spacing: 10) {
                ProgressView()
                Text(T("add.reading")).font(Typo.text(15, .medium)).foregroundStyle(Palette.ink)
            }
            .frame(maxWidth: .infinity, minHeight: 120)
        } else if hasDraft {
            BlockButton(title: T("add.camera.again"), symbol: "camera", filled: false) { ask { showCamera = true } }
        } else {
            VStack(alignment: .leading, spacing: 12) {
                Button { ask { showCamera = true } } label: {
                    VStack(spacing: 14) {
                        Image(systemName: "viewfinder").font(.system(size: 54, weight: .light)).foregroundStyle(Palette.accent)
                        Text(T("add.photo.short")).font(Typo.text(16, .medium)).foregroundStyle(Palette.ink)
                            .multilineTextAlignment(.center).padding(.horizontal, 24)
                    }
                    .frame(maxWidth: .infinity, minHeight: 300)
                    .background(Palette.wash, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("cameraArea")
                BlockButton(title: T("add.camera"), symbol: "camera") { ask { showCamera = true } }
                Button(T("add.library")) { ask { showLibrary = true } }
                    .font(Typo.text(15, .medium)).foregroundStyle(Palette.accent)
                    .frame(maxWidth: .infinity, minHeight: 44)
                if core.analysis.isDemo {
                    Text(T("add.demo")).font(Typo.text(12, .regular, .caption)).foregroundStyle(Palette.muted)
                }
            }
        }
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
            .padding(24)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Palette.paper)
        .presentationDetents([.medium, .large])
    }

    private var linkPart: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("add.link.hint")).font(Typo.text(14)).foregroundStyle(Palette.muted)
            FlexRow(spacing: 10) {
                TextField("https://", text: $link, prompt: Text(verbatim: "https://").foregroundStyle(Palette.muted))
                    .keyboardType(.URL).textInputAutocapitalization(.never).autocorrectionDisabled()
                    .font(Typo.text(15)).padding(12)
                    .clipShape(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous)).overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.hair, lineWidth: 1))
                Button(T("add.paste")) { if let s = UIPasteboard.general.string { link = s } }
                    .font(Typo.text(15, .medium)).foregroundStyle(Palette.accent).frame(minHeight: 44)
            }
            BlockButton(title: working ? T("detail.checking") : T("add.fetch"), symbol: "arrow.down.doc", filled: false) {
                Task { await fetchLink() }
            }
            .disabled(working || PriceRules.normalizedURL(link) == nil)
        }
    }

    /// Erst der Preis groß mit der Goldlinie darunter, dann die Angaben als schmale Zeilen.
    private var form: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("add.price")).font(Typo.label).foregroundStyle(Palette.muted)
            HStack(alignment: .center, spacing: 12) {
                TextField(T("add.price"), text: $price, prompt: Text(verbatim: 0.0.editable).foregroundStyle(Palette.muted))
                    .keyboardType(.decimalPad)
                    .font(Typo.price(56, .bold, .largeTitle)).foregroundStyle(Palette.ink)
                    .minimumScaleFactor(0.5)
                    .fixedSize(horizontal: price.count < 8 && !typeSize.isAccessibilitySize, vertical: false)
                    .onChange(of: price) { _, _ in suggestTarget() }
                    .accessibilityIdentifier("priceField")
                CurrencyMenu(code: $currency)
                Spacer(minLength: 0)
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            // Preis bekannt: den Wunschpreis gleich an der Goldlinie ziehen. Sonst ein einfaches Feld.
            if let base = totalToday {
                GoldLine(steps: [.init(date: Calendar.current.startOfDay(for: .now), price: base)],
                         target: Binding(get: { PriceParser.number(target) ?? PriceRules.suggestedTarget(base) },
                                         set: { new in target = new.map(\.editable) ?? ""; targetEdited = true }),
                         currency: currency, height: 112, compact: true) { typing = true }
                    .padding(.top, 2)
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
            .padding(.top, 20)
        }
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
            Text(label).font(Typo.text(15)).foregroundStyle(Palette.muted).layoutPriority(1)
            TextField(label, text: text, prompt: Text(placeholder).foregroundStyle(Palette.muted))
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
            if let code = Currencies.code(r.currency) { currency = code }
            if !r.url.isEmpty, link.isEmpty { link = r.url }
            Haptics.success()
        } catch {
            message = (error as? LocalizedError)?.errorDescription ?? T("add.failed")
        }
    }

    private func fetchLink() async {
        guard let url = PriceRules.normalizedURL(link) else { return }
        working = true
        message = ""
        defer { working = false }
        link = url.absoluteString
        if shop.isEmpty, let host = url.host() { shop = PriceRules.shortHost(host) }
        do {
            let found = try await PriceFetcher().fetch(url)
            if title.isEmpty, let t = found.title { title = PriceParser.decodeEntities(t) }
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

    private func adopt(_ raw: String?) {
        pageCurrency = Currencies.code(raw)
        if let pageCurrency { currency = pageCurrency }
    }

    /// Gelesene Werte in die Felder übernehmen.
    private func take(price value: Double, currency code: String?, shipping ship: Double?, stock: Bool?) {
        price = value.editable
        adopt(code)
        if shipping.isEmpty, let ship {
            shipping = ship.editable
            shopShipping = shipping
        }
        inStock = stock
    }

    private func save() {
        let p = PriceParser.number(price)
        let url = PriceRules.normalizedURL(link)
        // Stellt der Nutzer die Währung um, ist der Preis seine Angabe und nicht mehr die der Seite.
        let fromPage = way == .link && !fromOnly && (pageCurrency == nil || pageCurrency == currency)
        let w = Watch(title: title.trimmingCharacters(in: .whitespaces), shop: shop.trimmingCharacters(in: .whitespaces),
                      urlString: url?.absoluteString ?? "", currency: currency, price: p,
                      source: way == .photo ? .photo : fromPage ? .web : .manual,
                      targetPrice: PriceParser.number(target), shipping: PriceRules.shippingValue(shipping))
        w.shippingFromShop = !shopShipping.isEmpty && shipping == shopShipping
        if url != nil, way == .link, p != nil, fromPage || fromOnly {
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

/// Kamera für das Preisschild (UIKit-Brücke). Das Foto wird nur zum Auslesen übertragen und nicht gespeichert.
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
