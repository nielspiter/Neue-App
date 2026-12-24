import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Schriftrollen der App. Bis zur größten normalen Stufe Apples Textstile; ab Bedienungshilfen-Größe 1 wachsen Titel und Namen
/// bis zur höchsten Stufe, Nebentext und Knöpfe nur bis Stufe 3, damit Code und Name zuerst zu lesen sind.
enum Stil {
    /// `text` = Namen, `zeile` = Beschriftungen und Felder in Zeilen.
    case titel, text, zeile, stark, unterzeile, neben, klein, codeGross, code, knopf
}

private struct Schrift: ViewModifier {
    let stil: Stil
    @Environment(\.dynamicTypeSize) private var stufe

    func body(content: Content) -> some View {
        content.font(schrift).tracking(laufweite).dynamicTypeSize(...grenze)
    }

    private var gross: Bool { stufe.isAccessibilitySize }

    private var schrift: Font {
        switch stil {
        case .titel: return .system(gross ? .body : .largeTitle, weight: .semibold)
        case .text, .zeile: return .system(.body)
        case .stark, .knopf: return .system(.body, weight: .semibold)
        case .unterzeile: return .system(gross ? .callout : .body)
        case .neben: return .system(gross ? .callout : .subheadline)
        case .klein: return .system(.footnote)
        case .codeGross: return .system(size: 88, weight: .medium)
        case .code: return .system(.title, weight: .semibold)
        }
    }

    private var laufweite: CGFloat {
        switch stil {
        case .titel: return gross ? -1.5 : -0.9
        case .codeGross: return -3.5
        case .code: return 0
        default: return 0
        }
    }

    private var grenze: DynamicTypeSize {
        switch stil {
        case .titel, .text: return .accessibility5
        default: return .accessibility3
        }
    }
}

extension View {
    func schrift(_ stil: Stil) -> some View { modifier(Schrift(stil: stil)) }
}

/// Maße, die auf mehreren Bildschirmen gleich sind.
@MainActor
enum Mass {
    static let rand: CGFloat = 24
    static let listentext: CGFloat = 64
    /// Auf iPad und quer nicht breiter als gut lesbar.
    static let breiteste: CGFloat = 560
    /// Breite einer Textzeile zwischen den Rändern.
    static var textBreite: CGFloat { min(UIScreen.main.bounds.width, breiteste) - 2 * rand }
    /// Niedriger Bildschirm (iPhone SE, iPhone-Ansicht auf dem iPad): Das große Bild im Kopf entfällt.
    static var niedrig: Bool { UIScreen.main.bounds.height < 700 }
}

/// Hauptknopf in Schriftfarbe, 56 hoch, bei sehr großer Schrift 84.
struct KnopfStil: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View { Flaeche(configuration: configuration) }

    private struct Flaeche: View {
        let configuration: ButtonStyleConfiguration
        @Environment(\.isEnabled) private var aktiv
        @Environment(\.dynamicTypeSize) private var stufe

        var body: some View {
            let hoehe: CGFloat = stufe.isAccessibilitySize ? 84 : 56
            configuration.label
                .schrift(.knopf)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20).padding(.vertical, 8)
                .frame(maxWidth: .infinity, minHeight: hoehe)
                .foregroundStyle(aktiv ? Palette.grund : Palette.neben)
                .background(aktiv ? Palette.text : Palette.linie, in: RoundedRectangle(cornerRadius: hoehe / 2, style: .continuous))
                .opacity(configuration.isPressed ? 0.8 : 1)
                .contentShape(Rectangle())
        }
    }
}

/// Zweiter Schritt unter dem Hauptknopf („Ist angekommen“): Umriss statt Fläche, damit er als Knopf zu erkennen ist und der schwarze der eine bleibt.
struct UmrissStil: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View { Flaeche(configuration: configuration) }

    private struct Flaeche: View {
        let configuration: ButtonStyleConfiguration
        @Environment(\.dynamicTypeSize) private var stufe

        var body: some View {
            let hoehe: CGFloat = stufe.isAccessibilitySize ? 76 : 48
            configuration.label
                .schrift(.knopf)
                .multilineTextAlignment(.center)
                .foregroundStyle(Palette.text)
                .padding(.horizontal, 20).padding(.vertical, 8)
                .frame(maxWidth: .infinity, minHeight: hoehe)
                .overlay { RoundedRectangle(cornerRadius: hoehe / 2, style: .continuous).strokeBorder(Palette.neben, lineWidth: 1) }
                .opacity(configuration.isPressed ? 0.6 : 1)
                .contentShape(Rectangle())
        }
    }
}

/// Fuß eines Blatts mit „Speichern“. Bei sehr großer Schrift rollt der Inhalt darunter durch: Dann trennt ihn eine Linie.
struct BlattFuss: ViewModifier {
    @Environment(\.dynamicTypeSize) private var stufe

    func body(content: Content) -> some View {
        content.padding(.vertical, 12).overlay(alignment: .top) { if stufe.isAccessibilitySize { Linie() } }
    }
}

/// Textknopf, halbfett wie „Rückgängig“, damit er nicht wie eine Bildunterschrift aussieht. Tippfläche 44 hoch, Abstände zählen trotzdem ab dem Text.
struct TextKnopf: View {
    let titel: String
    var farbe = Palette.text
    var mittig = true
    let aktion: () -> Void
    @Environment(\.dynamicTypeSize) private var stufe

    init(_ titel: String, farbe: Color = Palette.text, mittig: Bool = true, aktion: @escaping () -> Void) {
        self.titel = titel
        self.farbe = farbe
        self.mittig = mittig
        self.aktion = aktion
    }

    var body: some View {
        let gross = stufe.isAccessibilitySize
        let links = !mittig || gross
        Button(action: aktion) {
            Text(titel).schrift(.stark).foregroundStyle(farbe)
                .multilineTextAlignment(links ? .leading : .center)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: links ? .leading : .center)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.vertical, gross ? 0 : -11)
    }
}

/// Teile nebeneinander, bei sehr großer Schrift untereinander.
struct FlexRow<Content: View>: View {
    var alignment: VerticalAlignment = .center
    var spacing: CGFloat = 12
    @ViewBuilder let content: () -> Content
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
                                                  : AnyLayout(HStackLayout(alignment: alignment, spacing: spacing))
        layout(content).frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Dehnt sich nur nebeneinander aus, untereinander verschwindet es.
struct FlexGap: View {
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if !typeSize.isAccessibilitySize { Spacer(minLength: 8) }
    }
}

struct Linie: View {
    var body: some View { Rectangle().fill(Palette.linie).frame(height: 1).accessibilityHidden(true) }
}

/// Luft über und unter dem Inhalt einer Zeile; bei sehr großer Schrift mehr, sonst klebt der Text an den Linien.
private struct ZeilenLuft: ViewModifier {
    @Environment(\.dynamicTypeSize) private var stufe

    func body(content: Content) -> some View {
        content.padding(.vertical, stufe.isAccessibilitySize ? 12 : 4).frame(minHeight: 52)
    }
}

/// Zeichen neben Text. Bei sehr großer Schrift wächst es mit, höchstens auf 28.
struct Zeichen: View {
    let name: String
    let groesse: CGFloat
    var staerke = Font.Weight.regular
    @Environment(\.dynamicTypeSize) private var stufe

    var body: some View {
        Image(systemName: name).font(.system(size: Self.punkte(groesse, stufe), weight: staerke)).accessibilityHidden(true)
    }

    static func punkte(_ groesse: CGFloat, _ stufe: DynamicTypeSize) -> CGFloat {
        guard stufe.isAccessibilitySize else { return groesse }
        let merkmale = UITraitCollection(preferredContentSizeCategory: stufe.kategorie)
        return min(28, UIFontMetrics(forTextStyle: .body).scaledValue(for: groesse, compatibleWith: merkmale))
    }
}

/// Zeile mit Linie oben, mindestens 52 hoch.
struct Zeile<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        FlexRow(content: content)
            .schrift(.zeile)
            .foregroundStyle(Palette.text)
            .modifier(ZeilenLuft())
            .overlay(alignment: .top) { Linie() }
            .contentShape(Rectangle())
    }
}

/// Zeile, die etwas öffnet: Beschriftung und Pfeil.
struct PfeilZeile: View {
    let titel: String
    let aktion: () -> Void

    init(_ titel: String, aktion: @escaping () -> Void) {
        self.titel = titel
        self.aktion = aktion
    }

    var body: some View {
        Button(action: aktion) { PfeilInhalt(titel: titel) }.buttonStyle(.plain)
    }
}

/// Aussehen der Pfeil-Zeile. `auswahl`: Die Zeile öffnet eine Auswahl, dann steht rechts dasselbe Zeichen wie an jeder anderen Auswahl.
struct PfeilInhalt: View {
    let titel: String
    var auswahl = false
    /// Rückt den Text ein, damit er unter den Texten der Zeilen darüber steht.
    var einzug: CGFloat = 0

    var body: some View {
        HStack(spacing: 12) {
            Text(titel).schrift(.zeile).foregroundStyle(Palette.text).multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            if auswahl { AuswahlPfeil() } else { Pfeil() }
        }
        .padding(.leading, einzug)
        .modifier(ZeilenLuft())
        .overlay(alignment: .top) { Linie() }
        .contentShape(Rectangle())
    }
}

/// Fehlt der letzte Abholtag, steht hier der Weg dorthin, nie ein angenommenes Datum. 44 hoch, Abstände zählen ab dem Text.
struct FristFehlt: View {
    let aktion: () -> Void
    @Environment(\.dynamicTypeSize) private var stufe

    var body: some View {
        Button(action: aktion) {
            HStack(spacing: 12) {
                Text(T("pickup.setDeadline")).schrift(.unterzeile).foregroundStyle(Palette.text).multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Pfeil()
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.vertical, stufe.isAccessibilitySize ? 0 : -11)
        .accessibilityIdentifier("setDeadline")
    }
}

/// Auswahlkreis: gewählt ein dicker Ring.
struct Wahlkreis: View {
    let an: Bool
    var groesse: CGFloat = 22

    var body: some View {
        Circle().strokeBorder(an ? Palette.text : Palette.neben, lineWidth: an ? 7 : 1.5).frame(width: groesse, height: groesse).accessibilityHidden(true)
    }
}

struct Pfeil: View {
    var name = "chevron.right"

    var body: some View {
        Zeichen(name: name, groesse: 15).foregroundStyle(Palette.neben)
    }
}

/// Auf und ab: Hier öffnet sich eine Auswahl.
struct AuswahlPfeil: View {
    var body: some View { Zeichen(name: "chevron.up.chevron.down", groesse: 13, staerke: .medium).foregroundStyle(Palette.neben) }
}

/// Zeile mit Auswahl: Wert und Auf-ab-Pfeil rechts.
struct AuswahlZeile<Wert: Hashable>: View {
    let titel: String
    @Binding var wahl: Wert
    let werte: [Wert]
    let name: (Wert) -> String

    init(_ titel: String, wahl: Binding<Wert>, werte: [Wert], name: @escaping (Wert) -> String) {
        self.titel = titel
        _wahl = wahl
        self.werte = werte
        self.name = name
    }

    var body: some View {
        Zeile {
            Text(titel).fixedSize(horizontal: false, vertical: true)
            FlexGap()
            Menu {
                Picker(titel, selection: $wahl) {
                    ForEach(werte, id: \.self) { Text(name($0)).tag($0) }
                }
            } label: {
                WahlWert(text: name(wahl), farbe: Palette.neben)
            }
            .accessibilityLabel(titel)
            .accessibilityValue(name(wahl))
        }
    }
}

struct WahlWert: View {
    let text: String
    var stil = Stil.zeile
    let farbe: Color
    @Environment(\.dynamicTypeSize) private var stufe

    var body: some View {
        HStack(spacing: 6) {
            Text(text).schrift(stil).foregroundStyle(farbe)
                .multilineTextAlignment(stufe.isAccessibilitySize ? .leading : .trailing).fixedSize(horizontal: false, vertical: true)
            AuswahlPfeil()
        }
        .frame(minHeight: 44)
        .contentShape(Rectangle())
    }
}

/// Zeile mit Schalter. Farbe an = Textfarbe, dunkel das Blau des Pakets, damit der weiße Knopf zu sehen bleibt.
struct SchalterZeile: View {
    let titel: String
    @Binding var an: Bool

    init(_ titel: String, an: Binding<Bool>) {
        self.titel = titel
        _an = an
    }

    var body: some View {
        Toggle(isOn: $an) {
            Text(titel).schrift(.zeile).foregroundStyle(Palette.text).fixedSize(horizontal: false, vertical: true)
        }
        .tint(Palette.schalter)
        // Der Schalter von iOS ragt zwei Punkte über seinen Platz hinaus.
        .padding(.trailing, 2)
        .modifier(ZeilenLuft())
        .overlay(alignment: .top) { Linie() }
    }
}

/// Eingabefeld mit gut lesbarem Platzhalter (der von iOS ist zu blass).
struct ClearField: View {
    let title: String
    @Binding var text: String
    var axis: Axis = .horizontal

    init(_ title: String, text: Binding<String>, axis: Axis = .horizontal) {
        self.title = title
        _text = text
        self.axis = axis
    }

    var body: some View {
        TextField(title, text: $text, prompt: Text(title).foregroundStyle(Palette.neben), axis: axis).foregroundStyle(Palette.text)
    }
}

/// Zeile für einen Tag. Ohne Tag steht dort die Aufforderung, nie ein angenommenes Datum; gesetzt wird erst auf den Knopf im Kalender.
struct DatumZeile: View {
    let titel: String
    let leer: String
    @Binding var tag: Date?
    var entfernbar = true
    @State private var offen = false

    var body: some View {
        Button { offen = true } label: {
            Zeile {
                Text(titel).fixedSize(horizontal: false, vertical: true)
                FlexGap()
                Text(tag?.shortDay ?? leer).foregroundStyle(tag == nil ? Palette.neben : Palette.text)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(titel)
        .accessibilityValue(tag?.fullDay ?? leer)
        .sheet(isPresented: $offen) { TagWaehler(titel: titel, tag: $tag, entfernbar: entfernbar) }
        // Nur für Bildschirmfotos: `-shotDay YES` öffnet den Kalender, sobald das Blatt darunter steht (sonst verschluckt iOS ihn manchmal).
        .task {
            guard UserDefaults.standard.bool(forKey: "shotDay") else { return }
            try? await Task.sleep(for: .milliseconds(700))
            offen = true
        }
    }
}

/// Kalenderblatt: Der Knopf nennt den Tag, der übernommen wird.
struct TagWaehler: View {
    let titel: String
    @Binding var tag: Date?
    let entfernbar: Bool
    @State private var wahl: Date
    @Environment(\.dismiss) private var dismiss

    init(titel: String, tag: Binding<Date?>, entfernbar: Bool) {
        self.titel = titel
        _tag = tag
        self.entfernbar = entfernbar
        _wahl = State(initialValue: tag.wrappedValue ?? .now)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Kopfzeile(links: .schliessen) { dismiss() }
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Getrennt(titel).foregroundStyle(Palette.text).fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    DatePicker(titel, selection: $wahl, displayedComponents: .date)
                        .datePickerStyle(.graphical)
                        .labelsHidden()
                        .tint(Palette.schalter)
                        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                        .padding(.vertical, 12)
                    Button(T("date.take", wahl.shortDay)) {
                        tag = Ledger.noon(wahl)
                        dismiss()
                    }
                    .buttonStyle(KnopfStil())
                    .accessibilityIdentifier("dateTake")
                    if entfernbar, tag != nil {
                        TextKnopf(T("action.remove"), farbe: Palette.neben) {
                            tag = nil
                            dismiss()
                        }
                        .padding(.top, 20)
                    }
                }
                .padding(.bottom, 24)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .padding(.horizontal, Mass.rand)
        .padding(.top, 8)
        .background(Palette.grund.ignoresSafeArea())
        .presentationDetents([.height(entfernbar && tag != nil ? 620 : 576), .large])
        .environment(\.locale, AppLang.locale)
    }
}

/// Kopfzeile einer Unterseite, 44 hoch: links zurück oder schließen, mittig der kleine Titel, rechts höchstens eine Sache.
struct Kopfzeile<Rechts: View>: View {
    enum Links { case zurueck, schliessen }

    let links: Links
    var mitte = ""
    let aktion: () -> Void
    @ViewBuilder let rechts: () -> Rechts

    var body: some View {
        ZStack {
            if !mitte.isEmpty {
                Text(mitte).font(.system(size: 17, weight: .semibold)).foregroundStyle(Palette.text).lineLimit(1)
                    .padding(.horizontal, 56).accessibilityHidden(true)
            }
            HStack(spacing: 0) {
                Button(action: aktion) {
                    Image(systemName: links == .zurueck ? "chevron.left" : "xmark").font(.system(size: 20, weight: .regular))
                        .foregroundStyle(Palette.text)
                        .frame(width: 44, height: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T(links == .zurueck ? "pay.back" : "pay.close"))
                .accessibilityIdentifier(links == .zurueck ? "back" : "close")
                Spacer(minLength: 0)
                rechts()
            }
        }
        .frame(height: 44)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }
}

extension Kopfzeile where Rechts == EmptyView {
    init(links: Links, mitte: String = "", aktion: @escaping () -> Void) {
        self.init(links: links, mitte: mitte, aktion: aktion) { EmptyView() }
    }
}

/// Seite, die sich über einen Reiter schiebt: Kopfzeile bleibt stehen, der große Titel rollt weg und erscheint dann klein darin.
struct Unterseite<Rechts: View, Inhalt: View>: View {
    var titel = ""
    @ViewBuilder let rechts: () -> Rechts
    @ViewBuilder let inhalt: () -> Inhalt
    @Environment(\.dismiss) private var dismiss
    @State private var kopfUnten: CGFloat = 0
    @State private var titelWeg = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if !titel.isEmpty {
                    let grenze = kopfUnten
                    Getrennt(titel).foregroundStyle(Palette.text).fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                        .padding(.top, 8)
                        .onGeometryChange(for: Bool.self) { $0.frame(in: .global).maxY < grenze } action: { titelWeg = $0 }
                }
                inhalt()
            }
            .padding(.horizontal, Mass.rand)
            .padding(.bottom, 32)
            .frame(maxWidth: Mass.breiteste, alignment: .leading)
            .frame(maxWidth: .infinity)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .top, spacing: 0) {
            Kopfzeile(links: .zurueck, mitte: titelWeg ? titel : "", aktion: { dismiss() }, rechts: rechts)
                .padding(.horizontal, Mass.rand)
                .frame(maxWidth: Mass.breiteste)
                .frame(maxWidth: .infinity)
                .background(Palette.grund.ignoresSafeArea(edges: .top))
                .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).maxY } action: { kopfUnten = $0 }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { UndoZeile() }
        .background(Palette.grund.ignoresSafeArea())
        .background(WischenZurueck())
        .toolbar(.hidden, for: .navigationBar)
        .accessibilityAction(.escape) { dismiss() }
    }
}

/// Ohne die Leiste von iOS schaltet sich das Zurückwischen vom Rand ab. Hier bleibt es an, solange es etwas zum Zurückgehen gibt.
private struct WischenZurueck: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> Waechter { Waechter() }
    func updateUIViewController(_ vc: Waechter, context: Context) {}

    final class Waechter: UIViewController, UIGestureRecognizerDelegate {
        private weak var vorher: UIGestureRecognizerDelegate?

        override func viewDidAppear(_ animated: Bool) {
            super.viewDidAppear(animated)
            guard let geste = navigationController?.interactivePopGestureRecognizer, geste.delegate !== self else { return }
            vorher = geste.delegate
            geste.delegate = self
            geste.isEnabled = true
        }

        override func viewWillDisappear(_ animated: Bool) {
            super.viewWillDisappear(animated)
            guard let geste = navigationController?.interactivePopGestureRecognizer, geste.delegate === self else { return }
            geste.delegate = vorher
        }

        func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
            (navigationController?.viewControllers.count ?? 0) > 1
        }
    }
}

/// Seite eines Reiters: Inhalt rollt, darunter steht die Leiste. Ihre Linie erscheint nur, wenn Inhalt darunter liegt.
struct TabSeite<Inhalt: View>: View {
    var mitPlus = true
    /// Ändert sich dieser Wert, rollt die Seite nach oben.
    var oben: UUID? = nil
    @ViewBuilder let inhalt: () -> Inhalt
    @State private var leisteOben: CGFloat = .infinity
    @State private var verdeckt = false

    var body: some View {
        let grenze = leisteOben
        ScrollViewReader { rolle in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) { inhalt() }
                    .padding(.horizontal, Mass.rand)
                    .frame(maxWidth: Mass.breiteste, alignment: .leading)
                    .onGeometryChange(for: Bool.self) { $0.frame(in: .global).maxY > grenze + 1 } action: { verdeckt = $0 }
                    .padding(.bottom, 16)
                    .frame(maxWidth: .infinity)
                    .id("inhalt")
            }
            .onChange(of: oben) { _, _ in rolle.scrollTo("inhalt", anchor: .top) }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 0) {
                UndoZeile()
                Leiste(mitPlus: mitPlus)
                    .overlay(alignment: .top) { Linie().opacity(verdeckt ? 1 : 0) }
            }
            .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).minY } action: { leisteOben = $0 }
        }
        .background(Palette.grund.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }
}

/// Untere Leiste: drei Wörter und das Plus. Das Plus legt an, was zum Reiter passt.
struct Leiste: View {
    let mitPlus: Bool
    @Environment(AppNav.self) private var nav
    @Environment(CoreServices.self) private var core
    @Query private var shipments: [Shipment]
    @Query private var returns: [ReturnCase]

    var body: some View {
        HStack(spacing: 0) {
            reiter(.shipments, "tab.shipments")
            Spacer(minLength: 4)
            reiter(.pickup, "tab.pickup")
            Spacer(minLength: 4)
            reiter(.returns, "tab.returns")
            Spacer(minLength: 4)
            Button {
                Haptics.tap()
                nav.anlegen(shipments: shipments, returns: returns, plus: core.purchases.hasAccess)
            } label: {
                Image(systemName: "plus").font(.system(size: 21, weight: .medium)).foregroundStyle(Palette.grund)
                    .frame(width: 52, height: 52)
                    .background(Palette.text, in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T(nav.tab == .returns ? "returns.new" : "add.new"))
            .accessibilityIdentifier("addButton")
            .opacity(mitPlus ? 1 : 0)
            .disabled(!mitPlus)
            .accessibilityHidden(!mitPlus)
        }
        .padding(.horizontal, Mass.rand)
        .padding(.top, 8)
        .padding(.bottom, 2)
        .frame(maxWidth: Mass.breiteste)
        .frame(maxWidth: .infinity)
        .background(Palette.grund.ignoresSafeArea(edges: .bottom))
        // Feste Größe wie in Apples Leisten; langes Drücken zeigt den Reiter groß.
        .dynamicTypeSize(.large)
    }

    private func reiter(_ tab: AppNav.Tab, _ key: String) -> some View {
        let an = nav.tab == tab
        return Button {
            if !an { Haptics.tick() }
            nav.waehle(tab)
        } label: {
            Text(T(key)).font(.system(size: 16, weight: an ? .semibold : .regular)).lineLimit(1).fixedSize()
                .foregroundStyle(an ? Palette.text : Palette.neben)
                .frame(minWidth: 44, minHeight: 52, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T(key))
        .accessibilityShowsLargeContentViewer { Text(T(key)) }
        .accessibilityAddTraits(an ? [.isSelected] : [])
    }
}

/// Fünf Sekunden lang über der Leiste: was gerade geschehen ist und „Rückgängig“.
struct UndoZeile: View {
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var stufe

    var body: some View {
        if let u = nav.undo {
            HStack(spacing: 12) {
                was(u)
                Spacer(minLength: 0)
                Button {
                    Haptics.tap()
                    nav.zuruecknehmen()
                } label: {
                    Text(T("action.undo")).schrift(.stark).foregroundStyle(Palette.text).frame(minHeight: 52).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .fixedSize()
                .accessibilityIdentifier("undo")
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .padding(.horizontal, Mass.rand)
            .frame(maxWidth: Mass.breiteste)
            .frame(maxWidth: .infinity)
            .background(Palette.grund)
            .overlay(alignment: .top) { Linie() }
            .transition(.opacity)
        }
    }

    /// „Kaffeebohnen abgeholt“: Wird es eng, kürzt sich der Name, nie das Wort dahinter. Bei sehr großer Schrift steht es darunter.
    @ViewBuilder
    private func was(_ u: AppNav.Undo) -> some View {
        Group {
            if stufe.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 0) {
                    if !u.name.isEmpty { Text(u.name).lineLimit(1) }
                    Text(u.name.isEmpty ? u.text : u.text.kleinAmAnfang).lineLimit(2)
                }
            } else {
                HStack(alignment: .firstTextBaseline, spacing: 0) {
                    if !u.name.isEmpty { Text(u.name).lineLimit(1).truncationMode(.tail) }
                    Text(u.hinterName).lineLimit(1).layoutPriority(1)
                }
            }
        }
        .schrift(.text)
        .foregroundStyle(Palette.text)
        .padding(.vertical, stufe.isAccessibilitySize ? 8 : 0)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(u.ganz)
    }
}

/// Eine Sendung als Zeile: Bild im 44er-Feld, Name, darunter Dienst und Zusatz; bei Abholungen Code, Ort und Frist.
struct SendungsZeile: View {
    enum Art { case start, startAbholung, abholliste }

    let sendung: Shipment
    var art = Art.start
    /// Gesetzt, wenn das Paket aus dem Kopf des Starts in diese Zeile gleitet.
    var raum: Namespace.ID? = nil
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var stufe

    private var gross: Bool { stufe.isAccessibilitySize }
    private var name: String { art == .startAbholung ? T("start.pickup", sendung.displayTitle) : sendung.displayTitle }

    var body: some View {
        HStack(alignment: .center, spacing: 0) {
            if !gross {
                let mitTag = art != .start || sendung.expectedDate != nil
                GleitBild(bild: PaketBild(sendung, breite: mitTag ? 44 : 36, hoehe: mitTag ? 42 : 35), id: sendung.uuid, raum: raum)
                    .frame(width: Mass.listentext, alignment: .leading)
            }
            VStack(alignment: .leading, spacing: 0) {
                Getrennt(name, .text).foregroundStyle(Palette.text).lineLimit(gross ? nil : 2)
                if art == .start { unterwegs } else { AbholAngaben(sendung: sendung) }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        // Zwölf oben und unten: 24 Abstand zwischen den Zeilen, und die ganze Fläche lässt sich antippen.
        .padding(.vertical, 12)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(art == .start ? sendung.vorlesen(now: nav.heute) : sendung.vorlesenAbholung(now: nav.heute))
    }

    private var unterwegs: some View {
        ZusatzText(vorn: sendung.hasName ? sendung.carrier.displayName : "", zusatz: sendung.zusatz(now: nav.heute))
            .schrift(.neben)
    }
}

/// „Hermes · Problem“: Nur das Wort trägt Farbe.
struct ZusatzText: View {
    let vorn: String
    let zusatz: Zusatz?

    var body: some View {
        if let zusatz {
            let anfang = Text(vorn.isEmpty ? "" : vorn + " · ").foregroundStyle(Palette.neben)
            let ende = Text(zusatz.rest.isEmpty ? "" : ", " + zusatz.rest).foregroundStyle(Palette.neben)
            anfang + wort(zusatz) + ende
        } else {
            Text(vorn).foregroundStyle(Palette.neben)
        }
    }

    private func wort(_ z: Zusatz) -> Text {
        switch z.ton {
        case .normal: return Text(z.wort).foregroundStyle(Palette.neben)
        case .warnt: return Text(z.wort).fontWeight(.semibold).foregroundStyle(Palette.problem)
        case .knapp: return Text(z.wort).foregroundStyle(Palette.knapp)
        }
    }
}

/// Frist mit Klebeband. Bei Retouren eigene Regel (`RetourenBand`), schmaler und ohne Tage darunter.
///
/// Frist einer Abholung, überall dort gleich, wo ihr Paket groß steht (Start, Abholen, Einzelansicht): der Satz, darunter das Klebeband.
/// Kein Band bei mehr als vierzehn Tagen, nach Ablauf und bei sehr großer Schrift; ohne eingetragenen Tag nichts.
/// VoiceOver übergeht beides, die Ansicht darum herum liest `fristGesprochen` mit.
struct AbholFrist: View {
    private enum Fuer { case abholung(Shipment), retoure(ReturnCase) }

    private let fuer: Fuer
    private let gerissen: Bool
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var stufe
    @Environment(\.accessibilityReduceMotion) private var ruhig
    @Query private var shipments: [Shipment]

    init(sendung: Shipment, gerissen: Bool = false) {
        fuer = .abholung(sendung)
        self.gerissen = gerissen
    }

    init(retoure: ReturnCase) {
        fuer = .retoure(retoure)
        gerissen = false
    }

    var body: some View {
        switch fuer {
        case .abholung(let sendung): abholung(sendung)
        case .retoure(let retoure): ruecksendung(retoure)
        }
    }

    private func ruecksendung(_ r: ReturnCase) -> some View {
        let schritt = RetourenSchritt(r, now: nav.heute)
        let belegt = stufe.isAccessibilitySize ? nil : RetourenBand.belegt(r, now: nav.heute)
        return VStack(alignment: .leading, spacing: 8) {
            Text(schritt.text).schrift(.stark).foregroundStyle(schritt.knapp ? Palette.knapp : Palette.text)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            if let belegt { Klebeband(felder: RetourenBand.felder, belegt: belegt, hoehe: 12) }
        }
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private func abholung(_ sendung: Shipment) -> some View {
        let gross = stufe.isAccessibilitySize
        if let satz = sendung.fristSatz(kurz: gross, now: nav.heute) {
            VStack(alignment: .leading, spacing: 16) {
                Text(satz).schrift(.stark).foregroundStyle(Frist(sendung.pickupDeadline, now: nav.heute).knapp ? Palette.knapp : Palette.text)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                if !gross, let band = FristBand.make(bis: sendung.pickupDeadline, now: nav.heute) { klebeband(band, sendung) }
            }
            .accessibilityHidden(true)
        }
    }

    /// Beim ersten Blick an einem neuen Tag reißt das Feld von gestern ab; mit „Bewegung reduzieren“ ist das Band gleich kurz.
    private func klebeband(_ band: FristBand, _ sendung: Shipment) -> some View {
        FristBandAnsicht(band: band, gerissen: gerissen && !ruhig, neuerTag: !ruhig && BandMerker.istNeuerTag(sendung.uuid, now: nav.heute))
            .onAppear { BandMerker.merke(sendung.uuid, offen: shipments.filter(\.needsPickup).map(\.uuid), now: nav.heute) }
            .id(band.tage.first)
    }
}

/// Code, Ort und Frist einer Abholung; bei sehr großer Schrift erst Code, dann Frist, dann Ort.
struct AbholAngaben: View {
    let sendung: Shipment
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var stufe

    var body: some View {
        CodeText(sendung: sendung)
        if stufe.isAccessibilitySize {
            if let frist = sendung.fristKurz(now: nav.heute) { ZusatzText(vorn: "", zusatz: frist).schrift(.neben) }
            Text(sendung.placeShort).schrift(.neben).foregroundStyle(Palette.neben)
        } else {
            ZusatzText(vorn: sendung.placeShort, zusatz: sendung.fristKurz(now: nav.heute)).schrift(.neben)
        }
    }
}

/// Kleiner Code. Bei sehr großer Schrift so groß, wie seine Länge es zulässt (`minimumScaleFactor` gehört nicht in eine Zeile).
struct CodeText: View {
    let sendung: Shipment
    @Environment(\.dynamicTypeSize) private var stufe

    var body: some View {
        let code = sendung.codeText
        Group {
            if code.isEmpty {
                // Beim Nachbarn braucht es keinen: Dann fehlt auch nichts.
                if sendung.codeNoetig { Text(T("ticket.noCode")).schrift(.unterzeile).foregroundStyle(Palette.neben) }
            } else if stufe.isAccessibilitySize {
                Text(code).font(.system(size: min(80, 560 / CGFloat(code.count)), weight: .semibold)).tracking(-2).foregroundStyle(Palette.text)
            } else {
                Text(code).schrift(.code).foregroundStyle(Palette.text)
            }
        }
        .accessibilityLabel(sendung.codeGesprochen)
    }
}

/// Solange ein Code zu zeigen ist, leuchtet der Bildschirm voll; danach gilt wieder die Helligkeit von vorher.
struct BrightWhileVisible: ViewModifier {
    let active: Bool
    @Environment(\.scenePhase) private var phase
    @State private var before: CGFloat?

    func body(content: Content) -> some View {
        content
            .onAppear { update(active) }
            .onDisappear { update(false) }
            .onChange(of: active) { _, on in update(on) }
            .onChange(of: phase) { _, now in update(active && now == .active) }
    }

    private func update(_ on: Bool) {
        // Bildschirmfotos und Tests: die Helligkeit des Simulators bleibt, wie sie ist.
        guard !UserDefaults.standard.bool(forKey: "seedDemo") else { return }
        if on, before == nil {
            before = UIScreen.main.brightness
            UIScreen.main.brightness = 1
        } else if !on, let old = before {
            UIScreen.main.brightness = old
            before = nil
        }
    }
}

/// Einfügen-Knopf von Apple, so breit wie sein Wort und 44 hoch: liest die Zwischenablage ohne Rückfrage, weil iOS den Tipp selbst sieht.
struct PasteBar: UIViewRepresentable {
    let onText: (String) -> Void

    func makeUIView(context: Context) -> Host {
        let host = Host()
        host.onText = onText
        host.pasteConfiguration = UIPasteConfiguration(forAccepting: NSString.self)
        let look = UIPasteControl.Configuration()
        look.baseBackgroundColor = UIColor(Palette.einfuegen)
        look.baseForegroundColor = UIColor(Palette.text)
        look.cornerStyle = .capsule
        look.displayMode = .labelOnly
        let control = UIPasteControl(configuration: look)
        host.knopf = control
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
        let wunsch = host.knopf?.intrinsicContentSize ?? .zero
        return CGSize(width: min(max(96, wunsch.width), Mass.textBreite), height: max(44, wunsch.height))
    }

    final class Host: UIView {
        var onText: ((String) -> Void)?
        weak var knopf: UIPasteControl?

        override func canPaste(_ itemProviders: [NSItemProvider]) -> Bool { itemProviders.contains { $0.canLoadObject(ofClass: NSString.self) } }

        override func paste(itemProviders: [NSItemProvider]) {
            guard let first = itemProviders.first(where: { $0.canLoadObject(ofClass: NSString.self) }) else { return }
            _ = first.loadObject(ofClass: NSString.self) { [weak self] value, _ in
                guard let text = value as? String else { return }
                DispatchQueue.main.async { self?.onText?(text) }
            }
        }
    }
}
