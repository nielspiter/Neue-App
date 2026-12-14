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
    @State private var way: Way = .photo
    @State private var title = ""
    @State private var shop = ""
    @State private var link = ""
    @State private var price = ""
    @State private var currency = "EUR"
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
    @State private var clipHasURL = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text(T("add.title")).font(Typo.head(34)).foregroundStyle(Palette.ink)
                    if clipHasURL { clipBox }
                    picker
                    switch way {
                    case .photo: photoPart
                    case .link: linkPart
                    case .hand: EmptyView()
                    }
                    if !message.isEmpty {
                        Text(message).font(Typo.text(14, .medium)).foregroundStyle(Palette.up)
                    }
                    GaugeRule()
                    form
                    BlockButton(title: T("add.save"), symbol: "binoculars", action: save)
                        .disabled(!canSave)
                        .opacity(canSave ? 1 : 0.4)
                        .accessibilityIdentifier("saveWatch")
                }
                .padding(20)
            }
            .background(Palette.paper)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button(T("action.cancel")) { dismiss() } } }
            .onAppear {
                consent = AIConsent.isGiven(for: core.config.aiService)
                // Nur prüfen, OB ein Link kopiert ist (ohne Einfüge-Rückfrage); gelesen wird erst beim Tippen auf „Einfügen“.
                clipHasURL = UIPasteboard.general.hasURLs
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
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
            }
        }
    }

    @ViewBuilder private var photoPart: some View {
        if !consent {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("consent.short.title", core.config.aiService.name)).font(Typo.text(16, .semibold)).foregroundStyle(Palette.ink)
                Text(T("consent.short.body", core.config.aiService.name)).font(Typo.text(14)).foregroundStyle(Palette.muted)
                BlockButton(title: T("consent.short.agree"), filled: false) {
                    AIConsent.give(for: core.config.aiService)
                    consent = true
                }
            }
            .padding(14)
            .clipShape(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous)).overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.hair, lineWidth: 1))
        } else if working {
            HStack(spacing: 10) {
                ProgressView()
                Text(T("add.reading")).font(Typo.text(15, .medium)).foregroundStyle(Palette.ink)
            }
        } else {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("add.photo.hint")).font(Typo.text(14)).foregroundStyle(Palette.muted)
                HStack(spacing: 10) {
                    BlockButton(title: T("add.camera"), symbol: "camera") { showCamera = true }
                    PhotosPicker(selection: $pickerItem, matching: .images) {
                        HStack(spacing: 8) { Image(systemName: "photo"); Text(T("add.library")) }
                            .font(Typo.text(16, .bold, .headline))
                            .frame(maxWidth: .infinity, minHeight: 50)
                            .foregroundStyle(Palette.ink)
                            .clipShape(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous)).overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.hair, lineWidth: 1))
                    }
                }
                if core.analysis.isDemo {
                    Text(T("add.demo")).font(Typo.text(12, .regular, .caption)).foregroundStyle(Palette.muted)
                }
            }
        }
    }

    private var linkPart: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("add.link.hint")).font(Typo.text(14)).foregroundStyle(Palette.muted)
            HStack(spacing: 10) {
                TextField("https://", text: $link)
                    .keyboardType(.URL).textInputAutocapitalization(.never).autocorrectionDisabled()
                    .font(Typo.text(15)).padding(12)
                    .clipShape(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous)).overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.hair, lineWidth: 1))
                Button(T("add.paste")) { if let s = UIPasteboard.general.string { link = s } }
                    .font(Typo.text(14, .bold)).foregroundStyle(Palette.accent)
            }
            BlockButton(title: working ? T("detail.checking") : T("add.fetch"), symbol: "arrow.down.doc", filled: false) {
                Task { await fetchLink() }
            }
            .disabled(working || PriceRules.normalizedURL(link) == nil)
        }
    }

    private var form: some View {
        VStack(alignment: .leading, spacing: 12) {
            field(T("add.product"), text: $title)
            field(T("add.shop"), text: $shop)
            HStack(spacing: 12) {
                field(T("add.price"), text: $price, decimal: true)
                    .onChange(of: price) { _, _ in suggestTarget() }
                field(T("add.shipping"), text: $shipping, decimal: true, placeholder: T("add.shipping.placeholder"))
                    .onChange(of: shipping) { _, _ in suggestTarget() }
            }
            field(T("detail.target"), text: $target, decimal: true, marked: true)
                .onChange(of: target) { _, new in if new != autoTarget { targetEdited = true } }
            if let base = totalToday {
                QuickTargets(base: base, currency: currency, target: PriceParser.number(target)) { v in
                    target = String(format: "%.2f", v)
                }
            }
            if way != .link {
                field(T("add.linkOptional"), text: $link, url: true)
            }
        }
    }

    /// Preis heute plus Versand (Grundlage für Vorschlag und Schnellknöpfe).
    private var totalToday: Double? {
        PriceRules.total(price: PriceParser.number(price), shipping: PriceRules.shippingValue(shipping))
    }

    private func suggestTarget() {
        guard !targetEdited, let t = totalToday else { return }
        autoTarget = String(format: "%.2f", PriceRules.suggestedTarget(t))
        target = autoTarget
    }

    private func field(_ label: String, text: Binding<String>, decimal: Bool = false, url: Bool = false, marked: Bool = false,
                       placeholder: String = "") -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label.upper).font(Typo.label)
                .foregroundStyle(marked ? Palette.onMark : Palette.muted)
                .padding(.horizontal, marked ? 4 : 0).background(marked ? Palette.mark : Color.clear)
            TextField(placeholder, text: text)
                .keyboardType(decimal ? .decimalPad : url ? .URL : .default)
                .textInputAutocapitalization(url ? .never : .sentences)
                .font(decimal ? Typo.price(20) : Typo.text(17))
                .padding(.vertical, 6)
                .overlay(alignment: .bottom) { Rectangle().fill(Palette.hair).frame(height: 1) }
        }
    }

    private var canSave: Bool { !title.trimmingCharacters(in: .whitespaces).isEmpty && (PriceParser.number(price) != nil || PriceRules.normalizedURL(link) != nil) }

    private func read(_ data: Data) async {
        guard core.gate.canScan else { core.isPaywallPresented = true; return }
        working = true
        message = ""
        defer { working = false }
        let jpeg = UIImage(data: data)?.jpegData(compressionQuality: 0.7) ?? data
        do {
            let r = try await core.analysis.analyze(TagReading.self, imageJPEG: jpeg)
            guard r.is_offer, r.price > 0 else { message = T("add.notOffer"); return }
            core.gate.recordSuccessfulScan()
            title = r.title
            shop = r.shop
            price = String(format: "%.2f", r.price)
            if r.currency.count == 3 { currency = r.currency.uppercased() }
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
            price = String(format: "%.2f", found.price)
            if let c = found.currency, c.count == 3 { currency = c.uppercased() }
            if title.isEmpty, let t = found.title { title = PriceParser.decodeEntities(t) }
            if shipping.isEmpty, let ship = found.shipping { shipping = String(format: "%.2f", ship) }
        } catch {
            message = T("add.linkNoPrice")
        }
    }

    private func save() {
        let p = PriceParser.number(price)
        let url = PriceRules.normalizedURL(link)
        let w = Watch(title: title.trimmingCharacters(in: .whitespaces), shop: shop.trimmingCharacters(in: .whitespaces),
                      urlString: url?.absoluteString ?? "", currency: currency, price: p,
                      source: way == .photo ? .photo : way == .link ? .web : .manual,
                      targetPrice: PriceParser.number(target), shipping: PriceRules.shippingValue(shipping))
        if url != nil, way == .link { w.lastCheck = Date() }
        context.insert(w)
        try? context.save()
        Haptics.success()
        Task { _ = await Reminders.requestPermission() }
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
