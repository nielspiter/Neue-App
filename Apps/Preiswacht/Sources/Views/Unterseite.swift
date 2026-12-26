import SwiftUI
import UIKit

/// Seite mit Zurück: Name als Titel; ist er weggerollt, steht er mit dem Wert in einer deckenden Kopfleiste.
struct Unterseite<Inhalt: View, Fuss: View>: View {
    let titel: String
    var wert: String? = nil
    /// Nur für Bildschirmfotos: zu einer Stelle rollen.
    var rolle: ((ScrollViewProxy) async -> Void)? = nil
    @ViewBuilder let inhalt: () -> Inhalt
    /// Angedockt über der Menüleiste.
    @ViewBuilder let fuss: () -> Fuss
    @State private var weg = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.rand) private var rand

    var body: some View {
        let kante = rand.top
        ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Titel(titel, zeilen: nil)
                        .onGeometryChange(for: Bool.self, of: { $0.frame(in: .global).maxY < kante }) { weg = $0 }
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
        ZStack(alignment: .leading) {
            if weg {
                HStack(spacing: 0) {
                    Text(titel).schrift(.griff, .semibold).lineLimit(1).truncationMode(.tail)
                    // Der Name kürzt sich, der Preis nie.
                    if let wert { Text(" · " + wert).schrift(.griff, .semibold).lineLimit(1).fixedSize().layoutPriority(1) }
                }
                .foregroundStyle(Palette.ink)
                .padding(.horizontal, 64).frame(maxWidth: .infinity)
                .accessibilityHidden(true)
                .transition(.opacity)
            }
            Button { dismiss() } label: {
                Zeichen(art: .zurueck, dick: 2.2).foregroundStyle(Palette.ink).frame(width: 44, height: 44).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.leading, 5)
            .accessibilityLabel(T("pay.back"))
            .accessibilityIdentifier("back")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: rand.kopfleiste)
        .background {
            if weg { Palette.paper.overlay(alignment: .bottom) { GaugeRule() }.transition(.opacity) }
        }
        .animation(.easeInOut(duration: 0.15), value: weg)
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
struct BlattKopf: View {
    let titel: String
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    var mass = Mass()

    init(_ titel: String) { self.titel = titel }

    /// Auf schmalen iPhones braucht der Titel bei sehr großer Schrift den Platz.
    private var stil: Stil { typeSize.isAccessibilitySize && Screen.width < 390 ? .neben : .text }

    /// Das längste Wort des Titels neben „Abbrechen“; niedrige Blätter sind 16 schmaler als der Schirm.
    static func passt(_ titel: String, platz: CGFloat, size: CGFloat, abbrechen: CGFloat) -> Bool {
        let wort = titel.split(separator: " ").map { Typo.width(String($0), size, .semibold) }.max() ?? 0
        return wort + abbrechen + 6 <= platz
    }

    var body: some View {
        if Self.passt(titel, platz: Screen.width - 56, size: mass.size(.titel), abbrechen: Typo.width(T("action.cancel"), mass.size(stil), .medium)) {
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
        Handlung(title: T("action.cancel"), stil: stil) { dismiss() }
            .frame(height: mass.line(.titel)).fixedSize().padding(.leading, 4)
            .accessibilityIdentifier("cancel")
    }
}

/// Niedriges Blatt, genau so hoch wie sein Inhalt; passt er nicht auf den Schirm, rollt es.
struct KleinesBlatt<Inhalt: View>: View {
    let titel: String
    @ViewBuilder let inhalt: () -> Inhalt
    @State private var hoch: CGFloat = 360

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                BlattKopf(titel)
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

    var body: some View {
        knopf()
            .padding(.horizontal, 20).padding(.top, 12).padding(.bottom, rand.unten(34, klein: 12))
            .background(Palette.sheet.ignoresSafeArea(edges: .bottom))
            .overlay(alignment: .top) { GaugeRule() }
    }
}

// MARK: Formular

/// Setzt die Schreibmarke in ein Feld, das gerade erst erscheint: Solange das Blatt noch aufgeht, lehnt iOS das ab. Dann noch einmal.
enum Fokus {
    @MainActor static func halte(_ feld: FocusState<Bool>.Binding) async {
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
    var tippt: FocusState<Bool>.Binding
    var mass = Mass()

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            HStack(spacing: 5) {
                if text.isEmpty, !tippt.wrappedValue {
                    Rectangle().fill(Palette.accent).frame(width: 3, height: 0.72 * mass.size(.preis)).accessibilityHidden(true)
                }
                feld
            }
            if fest { Text(currency).schrift(.text).foregroundStyle(Palette.muted) } else { CurrencyMenu(code: $currency) }
            Spacer(minLength: 0)
        }
        .contentShape(Rectangle())
        .onTapGesture { tippt.wrappedValue = true }
    }

    private var feld: some View {
        // Lange Beträge werden kleiner statt abgeschnitten.
        let platz = Screen.width - 40 - 12 - 24 - Typo.width(currency, mass.size(.text), .medium)
        let voll = mass.size(.preis), breit = Typo.width(text, voll, .light)
        let size = breit > platz ? max(17, voll * platz / breit) : voll
        return TextField(titel, text: $text, prompt: Text(verbatim: "0").foregroundStyle(Palette.placeholder))
            .keyboardType(.decimalPad)
            .font(.custom(Typo.face(.light), fixedSize: size)).tracking(Stil.preis.tracking * size)
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: true, vertical: false)
            .frame(height: mass.line(.preis))
            .padding(.leading, 1.5 - Typo.bearing(text.isEmpty ? "0" : text, size, .light))
            .focused(tippt)
            .accessibilityIdentifier("priceField")
    }
}
