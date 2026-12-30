import SwiftUI
import UIKit

/// Seite mit Zurück: Name als Titel; ist er weggerollt, steht er mit dem Wert in der Kopfleiste. Sie deckt an jeder Rollposition.
struct Unterseite<Inhalt: View, Fuss: View>: View {
    let titel: String
    var wert: String? = nil
    /// Nur für Bildschirmfotos: zu einer Stelle rollen.
    var rolle: ((ScrollViewProxy) async -> Void)? = nil
    @ViewBuilder let inhalt: () -> Inhalt
    /// Angedockt über der Menüleiste.
    @ViewBuilder let fuss: () -> Fuss
    @State private var stand = KopfStand()
    @Environment(\.dismiss) private var dismiss
    @Environment(\.rand) private var rand

    var body: some View {
        let unten = rand.top + rand.kopfleiste, ruhe = rand.top + rand.unterZurueck
        ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Titel(titel, zeilen: nil)
                        .onGeometryChange(for: KopfStand.self, of: { geo in
                            let f = geo.frame(in: .global)
                            return KopfStand(oben: f.minY, unten: f.maxY, leiste: unten, ruhe: ruhe)
                        }) { stand = $0 }
                    inhalt()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, rand.unterZurueck).padding(.horizontal, 20).padding(.bottom, 20)
            }
            .task { await rolle?(scroll) }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { fuss() }
        .ueberLeiste()
        .overlay(alignment: .top) { kopf }
        .toolbar(.hidden, for: .navigationBar)
        .background { Wischzurueck() }
    }

    private var kopf: some View {
        Kopfleiste(titel: titel, wert: wert, weg: stand.titelWeg, immer: true, linie: stand.gerollt)
            .overlay(alignment: .leading) {
                Button { dismiss() } label: {
                    Zeichen(art: .zurueck, dick: 2.2).foregroundStyle(Palette.ink).frame(width: 44, height: 44).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .padding(.leading, 5)
                .accessibilityLabel(T("pay.back"))
                .accessibilityIdentifier("back")
            }
    }
}

/// Was die Kopfleiste einer Unterseite zeigt, nur aus der Lage des Titels gerechnet: So stimmt es auch, wenn sich die Höhe der Seite ändert.
struct KopfStand: Equatable, Sendable {
    /// Es liegt schon Inhalt unter der Leiste: Linie.
    var gerollt = false
    /// Der Titel ist ganz unter der Leiste verschwunden: Er steht jetzt in ihr.
    var titelWeg = false

    init() {}

    /// Ober- und Unterkante des Titels, Unterkante der Leiste und die Oberkante des Titels in Ruhe.
    init(oben: CGFloat, unten: CGFloat, leiste: CGFloat, ruhe: CGFloat) {
        gerollt = oben < ruhe - 1
        titelWeg = unten <= leiste
    }
}

/// Leiste unter der Uhr. Der Titel steht ganz da oder gar nicht (`weg`), ohne Übergang: Halb durchsichtig stünden zwei Texte übereinander.
struct Kopfleiste: View {
    let titel: String
    var wert: String? = nil
    let weg: Bool
    /// Auch ohne Titel deckend, weil der Zurück-Pfeil darauf steht.
    var immer = false
    var linie = false
    @Environment(\.rand) private var rand

    var body: some View {
        ZStack {
            if weg {
                HStack(spacing: 0) {
                    Text(titel).schrift(.griff, .semibold).lineLimit(1).truncationMode(.tail)
                    // Der Name kürzt sich, der Preis nie.
                    if let wert { Text(" · " + wert).schrift(.griff, .semibold).lineLimit(1).fixedSize().layoutPriority(1) }
                }
                .foregroundStyle(Palette.ink)
                .padding(.horizontal, 64).frame(maxWidth: .infinity)
                .accessibilityHidden(true)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: rand.kopfleiste)
        .background {
            if weg || immer {
                Palette.paper.overlay(alignment: .bottom) { if weg || linie { GaugeRule() } }
            }
        }
        .transaction { $0.animation = nil }
    }
}

/// Ohne Leiste von iOS fehlt sonst das Zurückwischen vom linken Rand.
private struct Wischzurueck: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> Seite { Seite() }
    func updateUIViewController(_ seite: Seite, context: Context) {}

    final class Seite: UIViewController, UIGestureRecognizerDelegate {
        private weak var vorher: UIGestureRecognizerDelegate?

        override func viewDidAppear(_ animated: Bool) {
            super.viewDidAppear(animated)
            guard let wisch = navigationController?.interactivePopGestureRecognizer, wisch.delegate !== self else { return }
            vorher = wisch.delegate
            wisch.delegate = self
            wisch.isEnabled = true
        }

        override func viewWillDisappear(_ animated: Bool) {
            super.viewWillDisappear(animated)
            guard let wisch = navigationController?.interactivePopGestureRecognizer, wisch.delegate === self else { return }
            wisch.delegate = vorher
        }

        func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
            (navigationController?.viewControllers.count ?? 0) > 1
        }
    }
}

// MARK: Blätter

/// Kopf jedes Blatts: Titel links, „Abbrechen“ rechts in derselben Zeile. Passt ein Wort des Titels nicht daneben, steht „Abbrechen“ darüber.
/// Wer nur auswählt und nichts eintippt, schließt mit einem Kreuz.
struct BlattKopf: View {
    let titel: String
    let kreuz: Bool
    /// Es steht schon etwas im Formular: Wischen schließt das Blatt dann nicht, und „Abbrechen“ fragt einmal nach.
    let begonnen: Bool
    @State private var fragt = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    var mass = Mass()

    init(_ titel: String, kreuz: Bool = false, begonnen: Bool = false) {
        self.titel = titel
        self.kreuz = kreuz
        self.begonnen = begonnen
    }

    /// Auf schmalen iPhones braucht der Titel bei sehr großer Schrift den Platz.
    private var stil: Stil { typeSize.isAccessibilitySize && Screen.width < 390 ? .neben : .text }

    /// Das längste Wort des Titels neben „Abbrechen“; niedrige Blätter sind 16 schmaler als der Schirm.
    static func passt(_ titel: String, platz: CGFloat, size: CGFloat, abbrechen: CGFloat) -> Bool {
        let wort = titel.split(separator: " ").map { Typo.width(String($0), size, .semibold) }.max() ?? 0
        return wort + abbrechen + 6 <= platz
    }

    var body: some View {
        if kreuz {
            HStack(alignment: .top, spacing: 0) {
                Titel(titel, allein: false)
                Spacer(minLength: 0)
                schliessen
            }
        } else if Self.passt(titel, platz: Screen.width - 56, size: mass.size(.titel), abbrechen: Typo.width(T("action.cancel"), mass.size(stil), .medium)) {
            HStack(alignment: .top, spacing: 0) {
                Titel(titel, allein: false)
                Spacer(minLength: 0)
                abbrechen
            }
        } else {
            VStack(alignment: .trailing, spacing: 0) {
                abbrechen
                Titel(titel)
            }
        }
    }

    private var abbrechen: some View {
        Handlung(title: T("action.cancel"), stil: stil) { if begonnen { fragt = true } else { dismiss() } }
            .frame(height: mass.line(.titel)).fixedSize().padding(.leading, 4)
            .accessibilityIdentifier("cancel")
            .interactiveDismissDisabled(begonnen)
            .confirmationDialog(T("draft.title"), isPresented: $fragt, titleVisibility: .visible) {
                Button(T("draft.discard"), role: .destructive) { dismiss() }
                Button(T("draft.keep"), role: .cancel) {}
            }
    }

    private var schliessen: some View {
        Button { dismiss() } label: {
            // Die rechte Spitze liegt auf der Textkante.
            Zeichen(art: .kreuz, size: 20, dick: 2.2).foregroundStyle(Palette.ink).treffbar(12, 12).offset(x: 3.5)
        }
        .buttonStyle(.plain)
        .frame(height: mass.line(.titel)).padding(.leading, 12)
        .accessibilityLabel(T("pay.close"))
        .accessibilityIdentifier("cancel")
    }
}

/// Niedriges Blatt, genau so hoch wie sein Inhalt; passt er nicht auf den Schirm, rollt es.
struct KleinesBlatt<Inhalt: View>: View {
    let titel: String
    var kreuz = false
    @ViewBuilder let inhalt: () -> Inhalt
    @State private var hoch: CGFloat = 360

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                BlattKopf(titel, kreuz: kreuz)
                inhalt()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20).padding(.top, 20).padding(.bottom, 16)
            .hoehe($hoch)
        }
        .scrollBounceBehavior(.basedOnSize)
        .presentationDetents([.height(hoch)])
        .presentationBackground(Palette.sheet)
    }
}

/// Fester Fuß unter einem Formular: Haarlinie und der volle Knopf.
struct FormFuss<Knopf: View>: View {
    @ViewBuilder let knopf: () -> Knopf
    @Environment(\.rand) private var rand
    /// Über der Tastatur fehlt der Rand des iPhones: Der Knopf bekommt dort einen eigenen Abstand.
    @State private var tastatur = false

    var body: some View {
        knopf()
            .padding(.horizontal, 20).padding(.top, 12).padding(.bottom, tastatur ? 12 : rand.unten(34, klein: 12))
            .background(Palette.sheet.ignoresSafeArea(edges: .bottom))
            .overlay(alignment: .top) { GaugeRule() }
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in tastatur = true }
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in tastatur = false }
    }
}

// MARK: Formular

/// Setzt die Schreibmarke in ein Feld, das gerade erst erscheint: Solange das Blatt noch aufgeht, lehnt iOS das ab. Dann noch einmal.
enum Fokus {
    @MainActor static func halte(_ feld: FocusState<Bool>.Binding) async {
        await halte(Binding(get: { feld.wrappedValue }, set: { feld.wrappedValue = $0 }))
    }

    /// Dasselbe für das große Preisfeld, das seine Schreibmarke selbst zeichnet.
    @MainActor static func halte(_ feld: Binding<Bool>) async {
        // Auf Fotos kommt die Tastatur erst, wenn das Blatt steht und zu sehen ist.
        if ShotDemo.isShot { await ShotDemo.warteBisRuhig(1) }
        var steht = 0
        for _ in 0..<14 {
            try? await Task.sleep(for: .milliseconds(150))
            if feld.wrappedValue { steht += 1 } else {
                steht = 0
                feld.wrappedValue = true
            }
            if steht == 3 { return }
        }
    }
}

/// Zeile eines Formulars: Bezeichnung links in Nebentext, Wert rechts; bei sehr großer Schrift untereinander.
struct Formzeile<Wert: View>: View {
    let titel: String
    @ViewBuilder let wert: () -> Wert
    @Environment(\.dynamicTypeSize) private var typeSize

    init(_ titel: String, @ViewBuilder wert: @escaping () -> Wert) {
        self.titel = titel
        self.wert = wert
    }

    var body: some View {
        let big = typeSize.isAccessibilitySize
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(spacing: 12))
        layout {
            Text(titel).schrift(.text).foregroundStyle(Palette.muted).fixedSize(horizontal: !big, vertical: true)
            wert().frame(maxWidth: .infinity, alignment: big ? .leading : .trailing)
        }
        .padding(.vertical, big ? 12 : 4).frame(minHeight: 52)
        .overlay(alignment: .top) { GaugeRule() }
        .contentShape(Rectangle())
    }
}

/// Eingabe in einer Formularzeile.
struct Formfeld: View {
    enum Art { case text, betrag, link }

    let titel: String
    @Binding var text: String
    var art: Art = .text
    var platz = ""
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        TextField(titel, text: $text, prompt: Text(platz).foregroundStyle(Palette.placeholder))
            .keyboardType(art == .betrag ? .decimalPad : art == .link ? .URL : .default)
            .textInputAutocapitalization(art == .link ? .never : .sentences)
            .autocorrectionDisabled(art == .link)
            .multilineTextAlignment(typeSize.isAccessibilitySize ? .leading : .trailing)
            .schrift(.text).foregroundStyle(Palette.ink)
            .frame(minHeight: 44)
    }
}

/// Letzte Zeile beim Eintragen eines Kaufs. Solange kein Link da ist, steht dort vor dem Sichern, was das heißt, und der Weg zum Link.
struct LinkZeile: View {
    @Binding var link: String
    @State private var offen = false
    /// Das Feld bekommt gerade erst den Fokus.
    @State private var wartet = false
    @FocusState private var tippt: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    private var leer: Bool { link.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        if offen || !leer {
            Formzeile(T("add.way.link")) {
                Formfeld(titel: T("add.way.link"), text: $link, art: .link, platz: "https://…").focused($tippt).accessibilityIdentifier("linkField")
            }
            .onChange(of: tippt) { _, an in
                if an { offen = true } else if leer, !wartet { offen = false }
            }
        } else {
            Button {
                offen = true
                wartet = true
                Task {
                    await Fokus.halte($tippt)
                    wartet = false
                }
            } label: { satz }
                .buttonStyle(.plain)
                .accessibilityIdentifier("addLinkRow")
        }
    }

    private var satz: some View {
        FlexRow {
            Text(T("add.noLink")).schrift(.neben).foregroundStyle(Palette.ink).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(T("add.pasteLink")).schrift(.text, .medium).foregroundStyle(Palette.accent).fixedSize(horizontal: !typeSize.isAccessibilitySize, vertical: true)
        }
        .padding(.vertical, 4).frame(minHeight: 52)
        .overlay(alignment: .top) { GaugeRule() }
        .contentShape(Rectangle())
    }
}

/// Großes Preisfeld mit der Währung daneben. Leer steht eine blasse 0 mit Schreibmarke.
struct PreisFeld: View {
    let titel: String
    @Binding var text: String
    @Binding var currency: String
    /// Die Währung steht fest: Nebentext ohne Pfeil.
    var fest = false
    @Binding var tippt: Bool
    var mass = Mass()

    var body: some View {
        // Lange Beträge werden kleiner statt abgeschnitten.
        let platz = Screen.width - 40 - 24 - Ziffern.zurWaehrung - Typo.width(currency, mass.size(.text), .medium)
        let voll = mass.size(.preis), breit = Ziffern.ende(text, voll)
        let size = breit > platz ? max(17, voll * platz / breit) : voll
        // Das Feld reicht über die ganze Zeile, damit beim Tippen nichts rollt; die Währung steht darüber gleich hinter der Zahl.
        ZStack(alignment: .leading) {
            ZiffernEingabe(titel: titel, text: $text, tippt: $tippt, size: size)
                .frame(height: Ziffern.zeile(size)).padding(.leading, text.isEmpty ? 0 : Ziffern.anfang(text, size))
            if text.isEmpty, !tippt {
                Rectangle().fill(Palette.accent).frame(width: Ziffern.strich, height: Ziffern.hoch * size)
                    .offset(y: Ziffern.mitte(size)).allowsHitTesting(false).accessibilityHidden(true)
            }
            waehrung.padding(.leading, Ziffern.ende(text, size) + Ziffern.zurWaehrung)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: mass.line(.preis))
    }

    @ViewBuilder private var waehrung: some View {
        if fest { Text(currency).schrift(.text).foregroundStyle(Palette.muted) } else { CurrencyMenu(code: $currency) }
    }
}

/// Maße des großen Preisfelds. Die Schreibmarke ist so hoch wie die Ziffern und steht 4 pt hinter der letzten; die von iOS reicht bei
/// dieser Schrift bis in die Beschriftung darüber und klebt an der Zahl.
enum Ziffern {
    static let strich: CGFloat = 3, abstand: CGFloat = 4
    /// Von der letzten Ziffer bis zur Währung: Platz für Abstand und Strich, dann noch einmal Luft.
    static let zurWaehrung: CGFloat = 16
    /// Höhe der Ziffern und Lage der Grundlinie in Onest, je Punkt Schriftgröße.
    static let hoch: CGFloat = 0.715, grundlinie: CGFloat = 0.97

    static func attribute(_ size: CGFloat, _ farbe: UIColor) -> [NSAttributedString.Key: Any] {
        [.font: Typo.uiFont(size, .light), .kern: Stil.preis.tracking * size, .foregroundColor: farbe]
    }

    /// Höhe des Felds: genau eine Zeile.
    static func zeile(_ size: CGFloat) -> CGFloat { (size * Typo.leading).rounded(.up) }

    /// So weit liegt die Mitte der Ziffern unter der Mitte der Zeile.
    static func mitte(_ size: CGFloat) -> CGFloat { size * (grundlinie - hoch / 2 - Typo.leading / 2) }

    /// Wo der Text in der Zeile beginnt: die Ziffer an derselben Kante wie der übrige Text, die blasse 0 hinter der Schreibmarke.
    static func anfang(_ text: String, _ size: CGFloat) -> CGFloat {
        (text.isEmpty ? strich + 5 : 0) + 1.5 - Typo.bearing(text.isEmpty ? "0" : text, size, .light)
    }

    /// Rechte Kante der letzten gezeichneten Ziffer in der Zeile.
    static func ende(_ text: String, _ size: CGFloat) -> CGFloat {
        let zeigt = text.isEmpty ? "0" : text
        let breit = (zeigt as NSString).size(withAttributes: attribute(size, .black)).width
        return anfang(text, size) + breit - Stil.preis.tracking * size - Typo.nachlauf(zeigt, size, .light)
    }

    /// Die Schreibmarke im Feld. `x`: wo iOS sie setzt; am Ende des Texts zählt die Kante der letzten Ziffer.
    static func marke(_ text: String, _ size: CGFloat, hoehe: CGFloat, x: CGFloat, amEnde: Bool) -> CGRect {
        let links = text.isEmpty ? 0 : amEnde ? ende(text, size) - anfang(text, size) + abstand : x - strich / 2
        let oben = (hoehe - size * Typo.leading) / 2 + (grundlinie - hoch) * size
        return CGRect(x: links, y: oben, width: strich, height: hoch * size)
    }
}

/// Textfeld für den großen Preis. Ein Feld von UIKit, weil nur dort die Schreibmarke einstellbar ist.
struct ZiffernEingabe: UIViewRepresentable {
    let titel: String
    @Binding var text: String
    @Binding var tippt: Bool
    let size: CGFloat

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> Feld {
        let feld = Feld()
        feld.delegate = context.coordinator
        feld.addTarget(context.coordinator, action: #selector(Coordinator.geaendert(_:)), for: .editingChanged)
        feld.keyboardType = .decimalPad
        feld.borderStyle = .none
        feld.tintColor = UIColor(Palette.accent)
        feld.accessibilityLabel = titel
        feld.accessibilityIdentifier = "priceField"
        return feld
    }

    func updateUIView(_ feld: Feld, context: Context) {
        context.coordinator.parent = self
        if feld.text != text { feld.text = text }
        feld.setze(size)
        feld.will(tippt)
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView feld: Feld, context: Context) -> CGSize? {
        CGSize(width: proposal.width ?? 200, height: Ziffern.zeile(size))
    }

    final class Coordinator: NSObject, UITextFieldDelegate {
        var parent: ZiffernEingabe

        init(_ parent: ZiffernEingabe) { self.parent = parent }

        @objc func geaendert(_ feld: UITextField) { parent.text = feld.text ?? "" }

        func textFieldDidBeginEditing(_ feld: UITextField) { if !parent.tippt { parent.tippt = true } }

        func textFieldDidEndEditing(_ feld: UITextField) {
            // Auch beim Verschwinden der Seite: erst danach melden.
            DispatchQueue.main.async { [weak self, weak feld] in
                guard let self, feld?.isFirstResponder != true, self.parent.tippt else { return }
                self.parent.tippt = false
            }
        }
    }

    final class Feld: UITextField {
        private var groesse: CGFloat = 0
        /// Der letzte Wunsch von außen. Nur sein Wechsel bewegt die Tastatur, nicht jedes Neuzeichnen.
        private var gewollt = false

        func setze(_ size: CGFloat) {
            guard size != groesse else { return }
            groesse = size
            defaultTextAttributes = Ziffern.attribute(size, UIColor(Palette.ink))
            attributedPlaceholder = NSAttributedString(string: "0", attributes: Ziffern.attribute(size, UIColor(Palette.placeholder)))
        }

        func will(_ tippt: Bool) {
            guard tippt != gewollt else { return }
            gewollt = tippt
            Task { @MainActor [weak self] in
                // Solange das Blatt noch aufgeht, kann iOS ablehnen: dann noch einmal.
                for _ in 0..<14 {
                    guard let self, self.gewollt == tippt else { return }
                    if self.isFirstResponder == tippt { return }
                    if tippt { _ = self.becomeFirstResponder() } else { _ = self.resignFirstResponder() }
                    if self.isFirstResponder == tippt { return }
                    try? await Task.sleep(for: .milliseconds(150))
                }
            }
        }

        override func becomeFirstResponder() -> Bool {
            let da = super.becomeFirstResponder()
            if da, ShotDemo.isShot { DispatchQueue.main.async { [weak self] in self?.stilleMarke() } }
            return da
        }

        /// Auf Bildschirmfotos blinkt nichts: dieselbe Schreibmarke an derselben Stelle, nur ruhig.
        private func stilleMarke() {
            guard tintColor != .clear else { return }
            let marke = UIView(frame: caretRect(for: endOfDocument).insetBy(dx: 0.5, dy: 0))
            marke.backgroundColor = UIColor(Palette.accent)
            tintColor = .clear
            addSubview(marke)
        }

        override func textRect(forBounds bounds: CGRect) -> CGRect { bounds }
        override func editingRect(forBounds bounds: CGRect) -> CGRect { bounds }
        /// Die blasse 0 steht hinter der Schreibmarke.
        override func placeholderRect(forBounds bounds: CGRect) -> CGRect {
            let links = Ziffern.anfang("", groesse)
            return CGRect(x: bounds.minX + links, y: bounds.minY, width: max(0, bounds.width - links), height: bounds.height)
        }

        /// Die Zeile von Onest ist höher als ihr Platz; was darüber liegt, bleibt tippbar.
        override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
            bounds.insetBy(dx: 0, dy: bounds.height * 0.07).contains(point)
        }

        override func caretRect(for position: UITextPosition) -> CGRect {
            let iOS = super.caretRect(for: position)
            return Ziffern.marke(text ?? "", groesse, hoehe: bounds.height, x: iOS.minX, amEnde: compare(position, to: endOfDocument) == .orderedSame)
        }
    }
}
