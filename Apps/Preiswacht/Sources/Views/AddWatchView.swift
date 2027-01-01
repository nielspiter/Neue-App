import SwiftUI
import SwiftData
import PhotosUI
import AVFoundation
import PhotoCore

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

    /// Wohin der volle Knopf unter dem Formular führt: immer der nächste Schritt. Ohne brauchbaren Link bewacht die App nichts, also holt
    /// er zuerst den Link.
    enum Abschluss: Equatable {
        case linkFehlt, holen, ausfuehrung, preisFehlt, anlegen, merken

        /// `geholt`: die Adresse, von der das Formular stammt. Steht jetzt eine andere im Feld, erst deren Preis zeigen.
        /// `lesbar`: Von dieser Seite kam ein Preis. Sonst kann die App ihn auch später nicht prüfen, also verspricht der Knopf es nicht;
        /// ohne eigenen Preis (`hatPreis`) fragt er danach.
        static func von(link: String, geholt: String, hatEntwurf: Bool, lesbar: Bool = true, hatPreis: Bool = true) -> Abschluss {
            guard let adresse = PriceRules.normalizedURL(link)?.absoluteString else { return .linkFehlt }
            guard hatEntwurf, !geholt.isEmpty else { return .anlegen }
            return adresse != geholt ? .holen : lesbar ? .anlegen : hatPreis ? .merken : .preisFehlt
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
    /// Was im Formular steht und was daraus wird.
    @State private var f = Eingabe()
    @State private var showPaywall = false
    @State private var pickerItem: PhotosPickerItem?
    @State private var showCamera = false
    @State private var working = false
    /// Das Foto, das gerade gelesen wird: Es füllt solange das Schild.
    @State private var foto: UIImage?
    /// Aufgenommen, aber noch nicht gelesen, etwa ohne Netz: „Nochmal versuchen“ nimmt dasselbe Foto.
    @State private var altesFoto: Data?
    /// Der Satz über „Nochmal versuchen“: warum es noch nicht gelesen ist.
    @State private var fotoSatz = ""
    @State private var gesichert = false
    @State private var nichtGesichert = false
    @State private var consent = false
    @State private var showConsent = false
    @State private var variantChoice: VariantChoice?
    /// Was nach der Zustimmung geöffnet wird.
    @State private var afterConsent: (() -> Void)?
    @State private var showLibrary = false
    /// Das Blatt zum Eintippen des Wunschpreises ist offen.
    @State private var typing = false
    /// Liegt etwas in der Zwischenablage? Nur nachsehen, nicht lesen: Sonst fragt iOS nach.
    @State private var canPaste = false
    /// Reiter Link: Das Feld steht statt des Schilds da. Beim Wechsel des Fokus nach einer Meldung bleibt es stehen.
    @State private var linkOffen = false
    @State private var linkBleibt = false
    @FocusState private var linkFocused: Bool
    @State private var priceFocused = false
    /// Neue Gestaltung zum Testen.
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    /// Neue Gestaltung: Der Preis einer Seite ohne lesbaren Preis ist eingetragen, jetzt gilt das ganze Formular.
    @State private var preisSteht = false
    /// Linkzeile im Formular.
    @FocusState private var zeileFocused: Bool
    /// Auf Fotos bleibt alles leer, bis das Blatt der Zustimmung oder die Tastatur kommt.
    @State private var wartetAufsFoto = ["zustimmung", "hand-wunsch", "ausfuehrung", "link-fehler", "link-tippen"].contains(ShotDemo.form ?? "")
    /// Höhe von Titel, Reitern und Meldung: Das Schild bekommt den Rest.
    @State private var kopfHoch: CGFloat = 0

    private var big: Bool { typeSize.isAccessibilitySize }
    /// Neue Gestaltung: Die Seite nennt keinen lesbaren Preis, und mehr als diese eine Frage steht nicht da.
    private var fragtPreis: Bool {
        LookVariant.shown(lookRaw) == .bold && !zeileFocused && OhnePreisForm.gilt(f, way: way, tippt: priceFocused, fertig: preisSteht)
    }
    private var hasForm: Bool { way == .hand || f.hasDraft }
    /// Nur „Welche Ausführung?“ ist offen: Preis, Versand und Wunschpreis warten.
    private var fragt: Bool { f.fragtAusfuehrung(way) }
    /// Statt der geholten Seite steht schon eine andere im Feld. `sicht`: was davon noch gilt.
    private var neuerLink: Bool { f.andereSeite(tippt: zeileFocused) }
    private var sicht: Eingabe { f.sicht(tippt: zeileFocused) }
    /// Eine getane Bitte verschwindet, aber erst nach dem Tippen: Sonst rutscht das Preisfeld unter dem Finger weg. Steht statt der
    /// geholten Seite schon eine andere im Feld, gilt nicht mehr, was die App über jene sagte.
    private var zeigtNotiz: Bool {
        f.zeigtMeldung && !zeigtFeld && !(f.hinweisErledigt && !priceFocused) && !(neuerLink && f.giltNurDort)
    }
    /// Reiter Link mit Eingabefeld, bevor eine Seite geholt ist.
    private var zeigtFeld: Bool { way == .link && !f.hasDraft && !working && (linkOffen || !f.link.isEmpty) }

    var body: some View {
        GeometryReader { geo in content(geo.size.height) }
            // Die Knöpfe stehen immer ganz da, auch über der Tastatur; das Formular rollt darunter.
            .safeAreaInset(edge: .bottom, spacing: 0) { foot }
            .opacity(wartetAufsFoto ? 0 : 1)
            .background(Palette.sheet.ignoresSafeArea())
            .presentationBackground(Palette.sheet)
            .onAppear(perform: start)
            .modifier(ClipWatch(filled: $canPaste))
            .onChange(of: linkFocused) { _, an in
                if an { wartetAufsFoto = false }
                // Tastatur geschlossen, Feld leer: Das Schild kommt zurück.
                guard !an, !linkBleibt, !working, f.link.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                linkOffen = false
                f.message = ""
            }
            .onChange(of: priceFocused) { _, an in if !an, f.hatPreis { preisSteht = true } }
            // Plus ist da: Das wartende Foto wird gleich gelesen.
            .onChange(of: showPaywall) { _, offen in if !offen, core.purchases.hasAccess { liesNochmal() } }
            .onChange(of: pickerItem) { _, item in
                guard let item else { return }
                Task {
                    let geladen = try? await item.loadTransferable(type: Data.self)
                    if let data = f.bild(geladen) { await read(data) } else { sprichMeldung() }
                    pickerItem = nil
                }
            }
            .modifier(blaetter)
            .meldetNichtGesichert($nichtGesichert)
            .modifier(FotoRuhe { nav.addRuhig = true })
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
                 }, onVariant: takeVariant, gewaehlt: f.variantKey, steht: { wartetAufsFoto = false })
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
                    BlattKopf(T("add.title"), begonnen: f.begonnen || altesFoto != nil || (working && way == .photo))
                    Reiter(way: $way) { reiterGewechselt() }.padding(.top, 8)
                    if zeigtNotiz, !fragtPreis { notice.padding(.top, 16) }
                }
                .hoehe($kopfHoch)
                if fragtPreis {
                    OhnePreisForm(f: $f, tippt: $priceFocused).padding(.top, 16)
                } else if hasForm {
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
            // Ist die Ausführung die einzige Frage, steht sie als Überschrift über den Zeilen, ein Fehler darunter.
            if fragt {
                Text(T("variant.question")).schrift(.abschnitt, .semibold).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
            }
            if let satz = f.meldungstext(fragt: fragt) {
                Text(satz).schrift(.neben, .medium)
                    .foregroundStyle(f.messageIsNote || f.message.isEmpty ? Palette.ink : Palette.up).fixedSize(horizontal: false, vertical: true)
            }
            // Ist das die einzige Frage, stehen die Ausführungen gleich darunter.
            if !f.varianten.isEmpty, !fragt {
                Handlung(title: T("variant.choose"), action: waehleAusfuehrung).accessibilityIdentifier("chooseVariant")
            }
            if altesFoto != nil, f.message == fotoSatz { Handlung(title: T("pay.retry"), action: liesNochmal).disabled(working).accessibilityIdentifier("retryPhoto") }
            if f.offline { Handlung(title: T("add.fetch")) { Task { await fetchLink() } }.disabled(working).accessibilityIdentifier("retryLink") }
        }
    }

    /// Ein Hinweis gilt nur für seinen Reiter. Ein noch nicht gelesenes Foto wartet weiter.
    private func reiterGewechselt() {
        f.message = ""
        if way == .photo, altesFoto != nil { f.sage(fotoSatz, hinweis: true) }
    }

    private func liesNochmal() {
        guard let altesFoto else { return }
        Task { await read(altesFoto) }
    }

    private func waehleAusfuehrung() { variantChoice = VariantChoice(variants: f.angebot) }

    /// Setzt die Schreibmarke ins Preisfeld.
    private func preisVerlangen() { Task { await Fokus.halte($priceFocused) } }

    private func warne(_ text: String) {
        f.sage(text)
        sprichMeldung()
    }

    private func sprichMeldung() {
        if !f.message.isEmpty { UIAccessibility.post(notification: .announcement, argument: f.message) }
    }

    // MARK: Anfang

    /// Das Schild am Faden, so breit wie der Platz, und direkt darunter, was gebraucht wird und wozu. In beiden Reitern an derselben Stelle.
    private var beispiel: some View {
        let holt = way == .link && working, amFoto = way == .photo
        let host = PriceRules.normalizedURL(f.link)?.host().map(PriceRules.shortHost)
        let mal: CGFloat = big ? 0.85 : min(1.18, (Screen.width - 40) / 300)
        return VStack(spacing: 0) {
            PriceTag(text: amFoto ? 84.9.money(Currencies.device) : holt ? host ?? f.link : "shop.example/…", inhalt: amFoto ? .preis : .adresse,
                     ecke: big || holt ? nil : T("add.example"), foto: amFoto && working ? foto : nil)
                .scaleEffect(mal).frame(width: 300 * mal, height: 190 * mal)
                .accessibilityHidden(true)
            VStack(spacing: 4) {
                Text(T(amFoto ? "add.photo.short" : "add.link.short")).schrift(.text, .semibold).foregroundStyle(Palette.ink)
                Text(T(amFoto ? "add.photo.needsLink" : "add.link.how")).schrift(.neben).foregroundStyle(Palette.muted)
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
            FormFuss { if fragtPreis { preisKnoepfe } else { formKnoepfe } }
        } else if way == .photo {
            startFuss(T("add.library"), zweiter: { ask { showLibrary = true } }) {
                BlockButton(title: T(working ? "add.reading" : "add.camera"), symbol: "camera", busy: working) { ask(oeffneKamera) }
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

    /// Einmalig vor dem ersten Foto um Zustimmung fragen, als eigenes Blatt. Fehlt der Auswertungsdienst, gleich sagen, nicht erst nach dem Foto.
    private func ask(_ next: @escaping () -> Void) {
        if core.analysis.isDemo { return warne(T("add.demo")) }
        if consent { next() } else {
            afterConsent = next
            showConsent = true
        }
    }

    /// Ohne Erlaubnis bliebe die Kamera ohne ein Wort schwarz.
    private func oeffneKamera() {
        if CameraPicker.gesperrt(AVCaptureDevice.authorizationStatus(for: .video)) { return warne(T("add.camera.denied")) }
        showCamera = true
    }

    // MARK: Link eingeben

    private var linkEingabe: some View {
        VStack(alignment: .leading, spacing: 0) {
            TextField(T("add.way.link"), text: $f.link, prompt: Text(verbatim: "https://").foregroundStyle(Palette.placeholder))
                .keyboardType(.URL).textInputAutocapitalization(.never).autocorrectionDisabled()
                .submitLabel(.go).onSubmit(submitLink)
                .focused($linkFocused)
                .schrift(.text).foregroundStyle(Palette.ink)
                .accessibilityIdentifier("linkField")
                .padding(.horizontal, 16)
                .frame(minHeight: 56)
                .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).strokeBorder(f.message.isEmpty ? Palette.line : Palette.up, lineWidth: 1))
                .padding(.top, 24)
            if !f.message.isEmpty { notice.padding(.top, 8) }
            Group {
                if f.link.trimmingCharacters(in: .whitespaces).isEmpty {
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
        if f.adresse == nil { noLink() } else { Task { await fetchLink() } }
    }

    /// Ein kopierter Link wird mit einem Tipp geholt.
    private func pasted(_ text: String) {
        guard let url = PriceRules.normalizedURL(text) else { return noLink() }
        Task {
            f.link = url.absoluteString
            await fetchLink()
        }
    }

    // MARK: Formular

    /// Erst der Preis groß mit der Goldlinie darunter, dann die Angaben als Zeilen. In allen drei Wegen gleich.
    private var form: some View {
        VStack(alignment: .leading, spacing: 0) {
            if neuerLink, sicht.price.isEmpty {
                preisKopf
                nochNichtGeholt
            } else if !fragt {
                preisKopf
                PreisFeld(titel: T("add.price"), text: $f.price, currency: $f.currency, tippt: $priceFocused)
                    .onChange(of: f.price) { _, _ in f.preisGetippt() }
                // Bei sehr großer Schrift steht der Satz zum Knopf hier, der Fuß wäre sonst zu hoch.
                if big, let satz = f.ungeprueft { ungeprueft(satz).padding(.top, 8).padding(.bottom, 16) }
                // Preis bekannt: den Wunschpreis gleich an der Goldlinie ziehen. Sonst eine einfache Zeile.
                if let base = sicht.totalToday { wunsch(base) }
            } else if f.schritt(way) == .ausfuehrung {
                VariantenListe(variants: f.varianten, pick: takeVariant).padding(.bottom, 16)
            }
            zeilen.padding(.top, fragt || sicht.totalToday == nil ? 12 : 0)
        }
    }

    private var preisKopf: some View {
        FlexRow {
            Text(T("add.price")).schrift(.neben).foregroundStyle(Palette.muted)
            FlexGap()
            if let titel = Self.fotoTitel(way, hadPhoto: f.hadPhoto) { fotoMenue(T(titel)) }
        }
    }

    /// Zum neuen Link gibt es noch keinen Preis: weder der alte noch sein Wunschpreis stehen da, als gälten sie.
    private var nochNichtGeholt: some View {
        VStack(alignment: .leading, spacing: 0) {
            GrosserSatz(T("price.none"))
            Text(T("add.newLink")).schrift(.text, .semibold).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
        }
        .padding(.bottom, 12)
        .accessibilityIdentifier("newLink")
    }

    /// Ein Feld zeigt, was für den Link im Formular gilt; geschrieben wird nur, was der Nutzer wirklich ändert.
    private func feld(_ stelle: WritableKeyPath<Eingabe, String>) -> Binding<String> {
        Binding(get: { sicht[keyPath: stelle] }, set: { neu in
            if neu != sicht[keyPath: stelle] { f[keyPath: stelle] = neu }
        })
    }

    @ViewBuilder private func grund(_ text: String?) -> some View {
        if let text {
            Text(text).schrift(.klein).foregroundStyle(Palette.up).fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: big ? .leading : .trailing).padding(.bottom, 10)
        }
    }

    /// Preisschild aufnehmen oder ein Bildschirmfoto wählen, auch wenn das Formular schon steht. Ein geholter Link bleibt dabei erhalten.
    private func fotoMenue(_ titel: String) -> some View {
        Menu {
            Button { ask(oeffneKamera) } label: { Label(T("add.camera"), systemImage: "camera") }
            Button { ask { showLibrary = true } } label: { Label(T("add.library"), systemImage: "photo") }
        } label: {
            Text(titel).schrift(.neben, .medium).foregroundStyle(Palette.accent).treffbar()
        }
        .accessibilityIdentifier("newPhoto")
    }

    @ViewBuilder private func wunsch(_ base: Double) -> some View {
        let ziel = PriceParser.number(sicht.target) ?? PriceRules.suggestedTarget(base)
        GapLine(current: base, target: ziel, currency: f.currency)
        GoldLine(steps: [.init(date: now, price: base)],
                 target: Binding(get: { ziel }, set: { f.sichereWunsch($0) }),
                 currency: f.currency, now: now, ort: .formular, onType: { typing = true }) { EmptyView() }
            .padding(.top, 8)
            .sheet(isPresented: $typing) {
                WunschSheet(name: f.title.trimmingCharacters(in: .whitespaces), heute: base, currency: f.currency, bisher: ziel,
                            vorschlag: PriceRules.suggestedTarget(base)) { f.sichereWunsch($0) }
                    .modifier(FotoRuhe { wartetAufsFoto = false })
            }
    }

    private var wunschFeld: Binding<String> {
        Binding(get: { sicht.target }, set: { if $0 != sicht.target { f.setzeWunsch($0) } })
    }

    private var zeilen: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Direkt unter dem Preis, wo sonst die Goldlinie liegt.
            if !fragt || neuerLink, sicht.totalToday == nil {
                Formzeile(T("detail.target")) {
                    Formfeld(titel: T("detail.target"), text: wunschFeld, art: .betrag, platz: T("add.optional"))
                }
                grund(sicht.wunschGrund)
            }
            // Solange die Ausführung offen ist, bleibt es bei der einen Frage; Name und Laden folgen danach.
            if !fragt || neuerLink {
                Formzeile(T("add.product")) { Formfeld(titel: T("add.product"), text: feld(\.title), platz: T("empty.title")).accessibilityIdentifier("productField") }
            }
            if let v = f.gewaehlt {
                Formzeile(T("variant.row")) {
                    Handlung(title: v.anzeige, stil: .text, weight: .regular, action: waehleAusfuehrung)
                        .accessibilityLabel(T("variant.row")).accessibilityValue(v.anzeige).accessibilityIdentifier("chosenVariant")
                }
            }
            if !fragt || neuerLink {
                Formzeile(T("add.shop")) { Formfeld(titel: T("add.shop"), text: feld(\.shop), platz: T("add.optional")) }
                Formzeile(T("add.shipping")) {
                    Formfeld(titel: T("add.shipping"), text: feld(\.shipping), art: .betrag, platz: T("add.optional"))
                        .onChange(of: f.shipping) { _, _ in f.suggestTarget() }
                }
                grund(sicht.versandGrund)
            }
            Formzeile(T("add.way.link")) {
                Formfeld(titel: T("add.way.link"), text: $f.link, art: .link, platz: "https://…").focused($zeileFocused).accessibilityIdentifier("linkField")
            }
            // Auf dem kleinen iPhone folgt gleich die Linie des Fußes.
            if !Screen.isSmall { GaugeRule() }
        }
    }

    /// Mit Link „Wache anlegen“; steht eine andere Adresse im Feld als die geholte, erst deren Preis holen. Während des Holens gesperrt.
    /// Kann die App die Seite nicht lesen, fragt der Knopf nach dem Preis und merkt ihn dann nur; darunter steht, dass sie ihn nicht prüft.
    /// Ohne Link holt der volle Knopf den Link, und darunter steht, was ohne ihn geht: nur merken.
    @ViewBuilder private var formKnoepfe: some View {
        if working {
            BlockButton(title: T("add.fetching"), busy: true) {}
        } else {
            switch f.schritt(way) {
            case .holen:
                BlockButton(title: T("add.fetch")) { Task { await fetchLink() } }.accessibilityIdentifier("saveWatch")
            case .anlegen:
                BlockButton(title: T("add.save"), action: save).disabled(!f.canSave).accessibilityIdentifier("saveWatch")
            case .ausfuehrung:
                // Die Ausführungen stehen im Formular und sind selbst die Knöpfe.
                TextKnopf(title: T("add.priceSelf"), leise: true) {
                    f.selbst = true
                    preisVerlangen()
                }
                .accessibilityIdentifier("ownPrice")
            case .preisFehlt:
                BlockButton(title: T("detail.manual"), blass: true, action: preisVerlangen).accessibilityIdentifier("askPrice")
            case .merken:
                VStack(spacing: 0) {
                    BlockButton(title: T("add.keepPrice"), action: save).disabled(!f.canSave).accessibilityIdentifier("saveWatch")
                    if !big, let satz = f.ungeprueft {
                        ungeprueft(satz).multilineTextAlignment(.center).frame(maxWidth: .infinity).padding(.top, 8).padding(.bottom, 4)
                    }
                }
            case .linkFehlt:
                VStack(spacing: 0) {
                    if zeileFocused, canPaste {
                        PasteBar(onText: linkEinsetzen).accessibilityIdentifier("pasteLink")
                    } else {
                        BlockButton(title: T(big ? "add.pasteLink" : "add.linkWatch"), flach: big, action: linkVerlangen)
                            .accessibilityLabel(T("add.linkWatch")).accessibilityIdentifier("addLinkRow")
                    }
                    // Beim Eintippen braucht das Formular den Platz.
                    if !zeileFocused { nurMerken }
                }
            }
        }
    }

    /// Neue Gestaltung, Seite ohne lesbaren Preis: eintragen oder einen anderen Link nehmen. Gesichert wird erst im Formular danach.
    private var preisKnoepfe: some View {
        VStack(spacing: 0) {
            if f.hatPreis {
                BlockButton(title: T("noPrice.next")) { priceFocused = false }.accessibilityIdentifier("priceDone")
            } else {
                BlockButton(title: T("detail.manual"), action: preisVerlangen).accessibilityIdentifier("askPrice")
            }
            if !priceFocused { TextKnopf(title: T("noPrice.other"), action: andererLink).accessibilityIdentifier("otherLink") }
        }
    }

    private func andererLink() {
        f = OhnePreisForm.neu(nach: f)
        tippeLink()
    }

    private func ungeprueft(_ satz: String) -> some View {
        Text(satz).schrift(.klein).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
    }

    /// Bei sehr großer Schrift sind beide Knöpfe kurz benannt, damit sie zusammen in den Fuß passen. Vorgelesen wird der ganze Satz.
    private var nurMerken: some View {
        TextKnopf(title: T(big ? "add.keepShort" : "add.keepOnly"), action: save).disabled(!f.canSave)
            .accessibilityLabel(T("add.keepOnly")).accessibilityIdentifier("keepOnly")
    }

    /// Schreibmarke in die Linkzeile. Steht dort etwas, das kein Link ist, sagt die Meldung es.
    private func linkVerlangen() {
        if !f.link.trimmingCharacters(in: .whitespaces).isEmpty { warne(T("add.link.missing")) }
        Task { await Fokus.halte($zeileFocused) }
    }

    private func linkEinsetzen(_ text: String) {
        guard let url = PriceRules.normalizedURL(text) else { return warne(T("add.link.missing")) }
        f.link = Self.kurz(url)
        warne("")
        zeileFocused = false
    }

    // MARK: Lesen und Holen

    private func read(_ data: Data) async {
        // Zuerst: Sonst böte die App Plus für etwas an, das gerade gar nicht geht.
        guard !core.analysis.isDemo else { return warne(T("add.demo")) }
        // Das Foto bleibt, bis es gelesen ist: ohne Netz, und auch, während die Bezahlseite offen ist.
        altesFoto = data
        guard core.gate.canScan else {
            way = .photo
            fotoSatz = T("photo.waits")
            f.sage(fotoSatz, hinweis: true)
            showPaywall = true
            return
        }
        // Klappt das Lesen nicht, steht danach wieder da, was vorher da war.
        let vorher = (way, f.hasDraft)
        let bild = UIImage(data: data)
        foto = bild
        working = true
        f.hasDraft = false
        way = .photo
        warne("")
        defer {
            working = false
            foto = nil
        }
        let jpeg = bild?.jpegData(compressionQuality: 0.7) ?? data
        do {
            let r = try await Auslesen.lies(jpeg, core)
            f.hadPhoto = true
            altesFoto = nil
            guard r.is_offer, r.price > 0 else {
                way = .hand
                f.hasDraft = vorher.1
                // Wie bei einer Seite ohne Preis: ein Hinweis, kein Fehler des Nutzers.
                f.sage(T("add.notOffer"), hinweis: true)
                sprichMeldung()
                return
            }
            f.gelesen(r)
            Haptics.success()
        } catch {
            (way, f.hasDraft) = vorher
            fotoSatz = (error as? LocalizedError)?.errorDescription ?? T("add.failed")
            warne(fotoSatz)
        }
    }

    private func fetchLink() async {
        guard !working, let url = PriceRules.normalizedURL(f.link) else { return }
        working = true
        preisSteht = false
        linkFocused = false
        defer { working = false }
        let vorher = f.beginne(url)
        do {
            let found = try await PriceFetcher().fetch(url)
            f.geholt(found)
            // Im Reiter Link stehen die Ausführungen schon auf der Seite, sonst kommen sie als Blatt.
            if found.needsChoice, !f.fragtAusfuehrung(way) { waehleAusfuehrung() }
            // Einen selbst getippten Preis ersetzt der Preis der neuen Seite: Das muss man lesen können.
            if f.befund.isEmpty, vorher.neueSeite { melde(T("add.newPage"), sichtbar: vorher.eigenerPreis) }
        } catch {
            f.gescheitert((error as? PriceFetcher.Failure) ?? .network)
        }
        sprichMeldung()
    }

    private func melde(_ text: String, sichtbar: Bool) {
        if sichtbar { f.sage(text, hinweis: true) } else { UIAccessibility.post(notification: .announcement, argument: text) }
    }

    /// „shop-a.example/p/1“: Den Anfang ergänzt die App beim Holen und Sichern selbst.
    nonisolated static func kurz(_ url: URL) -> String {
        let text = url.absoluteString
        let kurz = text.hasPrefix("https://") ? String(text.dropFirst(8)) : text
        return PriceRules.normalizedURL(kurz)?.absoluteString == text ? kurz : text
    }

    private func takeVariant(_ v: PriceParser.Variant) {
        f.waehle(v)
        Haptics.tick()
        UIAccessibility.post(notification: .announcement, argument: v.anzeige + ", " + v.price.money(f.currency))
    }

    private func save() {
        // Zwei schnelle Tipps legen nur eine Wache an.
        guard !working, !gesichert else { return }
        let w = f.wache(way)
        context.insert(w)
        // Die Eingaben bleiben stehen, wenn es nicht geklappt hat.
        guard context.halteFest(sagt: false) else { return nichtGesichert = true }
        gesichert = true
        Haptics.success()
        Task {
            _ = await Reminders.requestPermission()
            // Foto oder Handeingabe mit Link: gleich einmal nachsehen, was die Shop-Seite sagt.
            if w.url != nil, w.lastCheck == nil {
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
            f.title = T("demo.w1")
            f.shop = "shop-a.example"
            f.price = 284.0.editable
        }
        func geholt(preis: Bool) {
            way = .link
            f.hasDraft = true
            ausgefuellt()
            if !preis { f.price = "" }
            f.link = "shop-a.example/p/1"
            f.fetchedAt = preis ? now : nil
            f.filled = PageFill(url: "https://shop-a.example/p/1", title: f.title, shop: f.shop, price: f.price)
        }
        func gefunden(_ varianten: [PriceParser.Variant]) {
            geholt(preis: false)
            f.fetchedAt = now
            f.varianten = varianten
            f.angebot = varianten
            f.befund = "variants"
            // Den Namen hat der Nutzer selbst geschrieben: Die Wahl ersetzt ihn nicht.
            f.filled.title = ""
        }
        switch form {
        case "foto": way = .photo
        case "foto-laedt":
            way = .photo
            foto = ShotDemo.preisschild
            working = true
        case "foto-gelesen":
            way = .photo
            f.hasDraft = true
            f.hadPhoto = true
            ausgefuellt()
        case "foto-ohne":
            way = .hand
            f.hadPhoto = true
            f.sage(T("add.notOffer"), hinweis: true)
        case "zustimmung":
            way = .photo
            spaeter {
                showConsent = true
            }
        case "link": way = .link
        case "link-tippen":
            zeigeSpaetestens()
            way = .link
            f.link = "shop-a.example/p/1"
            spaeter(tippeLink)
        case "link-fehler":
            zeigeSpaetestens()
            way = .link
            spaeter(noLink)
        case "link-laedt":
            way = .link
            f.link = "https://shop-a.example/p/1"
            working = true
        case "ausfuehrung":
            // Schon gewählt, noch einmal geöffnet.
            gefunden(Self.beispielVarianten)
            f.waehle(Self.beispielVarianten[0])
            spaeter {
                waehleAusfuehrung()
            }
        case "link-geholt": geholt(preis: true)
        case "link-anders":
            geholt(preis: true)
            f.link = "shop-d.example/p/7"
        case "link-ohne":
            geholt(preis: false)
            f.gescheitert(.noPrice)
        case "link-ohne-tippen":
            geholt(preis: false)
            f.gescheitert(.noPrice)
            spaeter(preisVerlangen)
        case "link-ohne-preis":
            geholt(preis: false)
            f.gescheitert(.noPrice)
            f.price = 284.0.editable
            f.suggestTarget()
        case "link-dann-foto":
            geholt(preis: false)
            f.befund = "noPrice"
            way = .photo
        case "ausfuehrung-offen", "ausfuehrung-selbst":
            gefunden(Self.beispielVarianten)
            f.selbst = form == "ausfuehrung-selbst"
        case "ausfuehrung-viele":
            let viele: [(String, Double)] = [("128 GB", 289), ("256 GB", 349), ("512 GB", 429)]
            for (groesse, preis) in viele {
                for farbe in ["Schwarz", "Weiß", "Blau"] {
                    let name = farbe + ", " + groesse
                    f.angebot.append(PriceParser.Variant(key: name, name: name, price: preis, currency: "EUR"))
                }
            }
            gefunden(f.angebot)
        case "ausfuehrung-gewaehlt":
            gefunden(Self.beispielVarianten)
            f.waehle(Self.beispielVarianten[0])
        case "hand":
            way = .hand
            ausgefuellt()
        case "hand-wunsch":
            way = .hand
            ausgefuellt()
            spaeter {
                typing = true
            }
        case "versand-unlesbar":
            geholt(preis: true)
            f.shipping = "abc"
        case "versand-frei":
            geholt(preis: true)
            f.shipping = "frei"
        default: break
        }
    }

    /// Kommt die Tastatur nicht, zeigt das Foto die Seite trotzdem.
    private func zeigeSpaetestens() {
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(12))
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

/// Liest ein Foto aus und zählt es, wenn ein Preis darauf stand. Fehlt der Auswertungsdienst, gäbe der Kern nur ein Beispiel zurück: Das ist
/// nie das Ergebnis eines eigenen Fotos.
enum Auslesen {
    struct NichtMoeglich: LocalizedError {
        var errorDescription: String? { T("add.demo") }
    }

    @MainActor static func lies(_ jpeg: Data, _ core: CoreServices) async throws -> TagReading {
        guard !core.analysis.isDemo else { throw NichtMoeglich() }
        let r = try await core.analysis.analyze(TagReading.self, imageJPEG: jpeg)
        if r.is_offer, r.price > 0 { core.gate.recordSuccessfulScan() }
        return r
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
    let gewaehlt: String
    /// Nur für Bildschirmfotos: Das Blatt darüber steht.
    let steht: () -> Void

    func body(content: Content) -> some View {
        content
            .fullScreenCover(isPresented: $showCamera) { CameraPicker(onImage: onPhoto).ignoresSafeArea() }
            .fullScreenCover(isPresented: $showPaywall) { Bezahlseite { showPaywall = false }.environment(core) }
            .photosPicker(isPresented: $showLibrary, selection: $pickerItem, matching: .images)
            .sheet(isPresented: $showConsent, onDismiss: onConsentClosed) { ZustimmungSheet(dienst: core.config.aiService.name, onJa: onConsent).modifier(FotoRuhe(steht: steht)) }
            .sheet(item: $variantChoice) { choice in VariantSheet(variants: choice.variants, gewaehlt: gewaehlt, pick: onVariant).modifier(FotoRuhe(steht: steht)) }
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

    /// Verweigert oder gesperrt (etwa durch Bildschirmzeit). Noch nicht gefragt zählt nicht: Dann fragt iOS selbst.
    static func gesperrt(_ status: AVAuthorizationStatus) -> Bool { status == .denied || status == .restricted }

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

        /// Nichts Lesbares kommt leer an: Dann sagt die App, dass kein Link da war.
        private func hand(_ text: String?) {
            DispatchQueue.main.async { self.onText?(text ?? "") }
        }
    }
}
