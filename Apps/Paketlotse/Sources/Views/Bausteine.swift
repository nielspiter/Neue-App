import SwiftUI
import SwiftData
import UIKit
import PhotoCore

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
                .background(aktiv ? Palette.text : Palette.linie, in: RoundedRectangle(cornerRadius: hoehe / 2, style: .circular))
                .opacity(configuration.isPressed ? 0.8 : 1)
                .contentShape(Rectangle())
        }
    }
}

/// Zweiter Schritt unter dem Hauptknopf: Umriss statt Fläche. Nie zwei schwarze Knöpfe auf einer Seite.
struct UmrissStil: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View { Flaeche(configuration: configuration) }

    private struct Flaeche: View {
        let configuration: ButtonStyleConfiguration
        @Environment(\.dynamicTypeSize) private var stufe

        var body: some View {
            let hoehe: CGFloat = stufe.isAccessibilitySize ? 84 : 48
            configuration.label
                .schrift(.knopf)
                .multilineTextAlignment(.center)
                .foregroundStyle(Palette.text)
                .padding(.horizontal, 20).padding(.vertical, stufe.isAccessibilitySize ? 8 : 0)
                .frame(maxWidth: .infinity, minHeight: hoehe)
                .overlay { RoundedRectangle(cornerRadius: hoehe / 2, style: .circular).strokeBorder(Palette.neben, lineWidth: 1) }
                .opacity(configuration.isPressed ? 0.6 : 1)
                .contentShape(Rectangle())
        }
    }
}

/// Kurzer Umriss-Knopf rechts in einer Zeile: 44 hoch, so breit wie sein Wort.
struct KurzStil: ButtonStyle {
    var rand: CGFloat = 20

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .schrift(.knopf)
            .lineLimit(1)
            .foregroundStyle(Palette.text)
            .padding(.horizontal, rand)
            .frame(minHeight: 44)
            .overlay { Capsule(style: .circular).strokeBorder(Palette.neben, lineWidth: 1) }
            .opacity(configuration.isPressed ? 0.7 : 1)
            .contentShape(Capsule(style: .circular))
    }
}

/// Nach jedem Erledigen kurz blass: So lange zählt kein weiterer Tipp (`AppNav.tippFrei`).
struct BlassNachTipp: ViewModifier {
    @Environment(AppNav.self) private var nav

    func body(content: Content) -> some View {
        content.opacity(nav.blass ? 0.4 : 1).animation(.easeInOut(duration: 0.15), value: nav.blass)
    }
}

/// Der eine Hauptknopf des obersten Pakets, auf allen Seiten gleich breit und hoch, darunter „Ändern“.
struct KnopfZeile: View {
    let knopf: String
    var gesperrt = false
    /// Bei sehr großer Schrift zwischen Knopf und „Ändern“: der Ort einer Abholung.
    var dazwischen = ""
    /// Wozu die Knöpfe gehören, für VoiceOver: „Winterjacke, Ich hab’s abgeholt“.
    let name: String
    let kennung: String
    let aendern: () -> Void
    let erledigen: () -> Void
    @Environment(\.dynamicTypeSize) private var stufe

    /// Knopf, Abstand und eine Zeile „Ändern“, wie `body` sie zeichnet. Danach richtet sich, ob der Code zwei Zeilen bekommt.
    static func hoehe(_ stufe: DynamicTypeSize) -> CGFloat { 56 + Mass.knopf + Stil.mittel.satz(stufe).zeile }

    var body: some View {
        let gross = stufe.isAccessibilitySize
        VStack(alignment: .leading, spacing: gross ? 16 : Mass.knopf) {
            Button(knopf, action: erledigen)
                .buttonStyle(KnopfStil())
                .modifier(BlassNachTipp())
                .allowsHitTesting(!gesperrt)
                .accessibilityLabel(T("action.named", name, knopf))
                .accessibilityIdentifier(kennung)
            if gross, !dazwischen.isEmpty { Text(dazwischen).schrift(.unterzeile).foregroundStyle(Palette.neben).accessibilityHidden(true) }
            TextKnopf(T("action.change"), aktion: aendern)
                .accessibilityLabel(T("action.named", name, T("action.change")))
                .accessibilityIdentifier(kennung + "Edit")
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Maße einer Nebenzeile: links der Text, rechts der kurze Umriss-Knopf. Der Text behält mindestens 112, sonst steht der Knopf darunter.
struct NebenMass: Equatable {
    static let luecke: CGFloat = 16
    static let mindestens: CGFloat = 112

    /// Seitlicher Rand im Knopf.
    let rand: CGFloat
    let darunter: Bool
    /// Bleibt für den Text.
    let platz: CGFloat

    /// `daneben`: die Zeile links vom Knopf. Passt sie nicht, wird er schmaler; reicht auch das nicht, kürzt sie sich selbst.
    init(knopf: String, daneben: String, breite: CGFloat, stufe: DynamicTypeSize) {
        let wort = Stil.knopf.breite(knopf, stufe)
        func rest(_ rand: CGFloat) -> CGFloat { breite - wort - 2 * rand - Self.luecke }
        let schmal = Stil.neben.breite(daneben, stufe) > rest(20) || rest(20) < Self.mindestens
        rand = schmal ? 16 : 20
        platz = rest(schmal ? 16 : 20)
        darunter = platz < Self.mindestens
    }
}

/// Weitere Abholung oder Retoure: Tippen auf den Text öffnet sie, der Knopf erledigt genau diese.
struct NebenZeile<Oben: View, Daneben: View, Unten: View>: View {
    let name: String
    let knopf: String
    /// Text in `daneben`, nach dem sich die Breite des Knopfs richtet.
    var breitester = ""
    let vorlesen: String
    let tippen: () -> Void
    let erledigen: () -> Void
    /// Über dem Knopf, in voller Breite.
    @ViewBuilder let oben: () -> Oben
    /// Links vom Knopf, er steht mittig dazu.
    @ViewBuilder let daneben: () -> Daneben
    /// Unter dem Knopf, wieder in voller Breite.
    @ViewBuilder let unten: () -> Unten
    @Environment(\.dynamicTypeSize) private var stufe

    var body: some View {
        let gross = stufe.isAccessibilitySize
        let mass = NebenMass(knopf: knopf, daneben: breitester, breite: Mass.textBreite, stufe: stufe)
        Group {
            if gross || mass.darunter {
                VStack(alignment: .leading, spacing: Mass.knopf) {
                    VStack(alignment: .leading, spacing: 0) {
                        text(oben)
                        text(daneben)
                        text(unten)
                    }
                    if gross { fertig.buttonStyle(UmrissStil()) } else { fertig.buttonStyle(KurzStil()) }
                }
            } else {
                VStack(alignment: .leading, spacing: 0) {
                    text(oben)
                    HStack(alignment: .center, spacing: NebenMass.luecke) {
                        text(daneben).frame(width: mass.platz, alignment: .leading)
                        fertig.buttonStyle(KurzStil(rand: mass.rand)).fixedSize()
                    }
                    text(unten)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        // Zwölf oben und unten: 24 Abstand zwischen den Zeilen, und die ganze Höhe lässt sich antippen.
        .padding(.vertical, gross ? 16 : 12)
        .background {
            Button(action: tippen) { Color.clear.contentShape(Rectangle()) }
                .buttonStyle(.plain)
                .accessibilityLabel(vorlesen)
                .accessibilitySortPriority(1)
        }
        .transition(AnyTransition.opacity.animation(.easeInOut(duration: 0.2)))
    }

    /// Der Text lässt Tipps zur Fläche dahinter durch; VoiceOver hört ihn dort als einen Satz.
    private func text<V: View>(_ inhalt: () -> V) -> some View {
        VStack(alignment: .leading, spacing: 0) { inhalt() }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    private var fertig: some View {
        Button(knopf, action: erledigen)
            .modifier(BlassNachTipp())
            .accessibilityLabel(T("action.named", name, knopf))
            .accessibilityIdentifier("rowDone")
    }
}

/// Feine Linie zwischen der obersten Sache und den weiteren darunter.
struct Trennung: View {
    var body: some View { Linie().padding(.top, 20).padding(.bottom, 8) }
}

/// „noch 6 Tage, bis Do. 31. Dez.“: vorn dunkel und halbfett, der Tag in Nebentextfarbe.
struct FristText: View {
    let zeile: FristZeile
    @Environment(\.dynamicTypeSize) private var stufe

    var body: some View {
        let z = stufe.isAccessibilitySize ? zeile.untereinander : zeile.gebunden
        let vorn = Text(z.stark).fontWeight(.semibold).foregroundStyle(LageText.farbe(z.ton))
        let ganz: Text = vorn + Text(z.rest).foregroundStyle(Palette.neben)
        ganz.schrift(.neben)
    }
}

/// „Schuhhaus Bremer · 89,95 €“ in einer Zeile. Reicht der Platz nicht, kürzt sich der Laden, nie der Betrag.
struct LadenZeile: View {
    let laden: String
    let betrag: String

    var body: some View {
        HStack(spacing: 0) {
            if !laden.isEmpty { Text(laden).lineLimit(1).truncationMode(.tail) }
            if !betrag.isEmpty { Text(laden.isEmpty ? betrag : " · " + betrag).lineLimit(1).fixedSize().layoutPriority(1) }
        }
        .schrift(.neben)
        .foregroundStyle(Palette.neben)
    }
}

/// Textknopf für das, was man selten braucht („Löschen“, „Entfernen“). Tippfläche 44 hoch, Abstände zählen trotzdem ab dem Text.
struct TextKnopf: View {
    let titel: String
    let aktion: () -> Void
    @Environment(\.dynamicTypeSize) private var stufe

    init(_ titel: String, aktion: @escaping () -> Void) {
        self.titel = titel
        self.aktion = aktion
    }

    var body: some View {
        let gross = stufe.isAccessibilitySize
        Button(action: aktion) {
            Text(titel).schrift(.mittel).foregroundStyle(Palette.neben)
                .multilineTextAlignment(gross ? .leading : .center)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: gross ? .leading : .center)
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

/// Höhe einer Zeile: 52 mit Linie, 48 ohne. Bei sehr großer Schrift mehr Luft, sonst klebt der Text an den Linien.
private struct ZeilenRahmen: ViewModifier {
    let linie: Bool
    @Environment(\.dynamicTypeSize) private var stufe

    func body(content: Content) -> some View {
        content.padding(.vertical, stufe.isAccessibilitySize ? 12 : 4).frame(minHeight: linie ? 52 : 48)
            .overlay(alignment: .top) { if linie { Linie() } }
            .contentShape(Rectangle())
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

/// Zeile eines Formulars. Linien gibt es nur an Feldern und Tabellen, auf „Ich“ stehen die Zeilen ohne.
struct Zeile<Content: View>: View {
    var linie = true
    @ViewBuilder let content: () -> Content

    var body: some View {
        FlexRow(content: content)
            .schrift(.zeile)
            .foregroundStyle(Palette.text)
            .modifier(ZeilenRahmen(linie: linie))
    }
}

/// Zeile, die etwas öffnet: Beschriftung und Pfeil.
struct PfeilZeile: View {
    let titel: String
    let linie: Bool
    let aktion: () -> Void

    init(_ titel: String, linie: Bool = true, aktion: @escaping () -> Void) {
        self.titel = titel
        self.linie = linie
        self.aktion = aktion
    }

    var body: some View {
        Button(action: aktion) { PfeilInhalt(titel: titel, linie: linie) }.buttonStyle(.plain)
    }
}

/// Aussehen der Pfeil-Zeile. `auswahl`: Die Zeile öffnet eine Auswahl, dann steht rechts dasselbe Zeichen wie an jeder anderen Auswahl.
struct PfeilInhalt: View {
    let titel: String
    var auswahl = false
    var linie = true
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
        .modifier(ZeilenRahmen(linie: linie))
    }
}

/// „Abholen bis | Frist eintragen“: Fehlt der letzte Abholtag, steht hier der Weg dorthin, nie ein angenommenes Datum.
struct FristFehlt: View {
    let aktion: () -> Void

    var body: some View {
        Button(action: aktion) {
            Zeile {
                Text(T("pickup.deadline")).fixedSize(horizontal: false, vertical: true)
                FlexGap()
                LeererWert(text: T("pickup.setDeadline"))
            }
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("setDeadline")
    }
}

/// Noch nichts eingetragen: Aufforderung in Nebentextfarbe mit Pfeil.
struct LeererWert: View {
    let text: String

    var body: some View {
        HStack(spacing: 6) {
            Text(text).foregroundStyle(Palette.neben)
            Pfeil()
        }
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
    let linie: Bool
    @Binding var wahl: Wert
    let werte: [Wert]
    let name: (Wert) -> String

    init(_ titel: String, linie: Bool = true, wahl: Binding<Wert>, werte: [Wert], name: @escaping (Wert) -> String) {
        self.titel = titel
        self.linie = linie
        _wahl = wahl
        self.werte = werte
        self.name = name
    }

    var body: some View {
        Zeile(linie: linie) {
            Text(titel).fixedSize(horizontal: false, vertical: true)
            FlexGap()
            Menu {
                Picker(titel, selection: $wahl) {
                    ForEach(werte, id: \.self) { Text(name($0)).tag($0) }
                }
            } label: {
                WahlWert(text: name(wahl), farbe: Palette.neben)
            }
            // Tippfläche 44, die Zeile rechnet mit dem Text.
            .padding(.vertical, -11)
            .accessibilityLabel(titel)
            .accessibilityValue(name(wahl))
        }
    }
}

struct WahlWert: View {
    let text: String
    var stil = Stil.zeile
    let farbe: Color
    /// Steht links statt am rechten Rand einer Zeile.
    var links = false
    @Environment(\.dynamicTypeSize) private var stufe

    var body: some View {
        HStack(spacing: 6) {
            Text(text).schrift(stil).foregroundStyle(farbe)
                .multilineTextAlignment(links || stufe.isAccessibilitySize ? .leading : .trailing).fixedSize(horizontal: false, vertical: true)
            AuswahlPfeil()
        }
        // Eine Zeile Text ist damit 44 hoch, zwei wachsen mit.
        .padding(.vertical, 11)
        .contentShape(Rectangle())
    }
}

/// Zeile mit Schalter in Paketblau.
struct SchalterZeile: View {
    let titel: String
    @Binding var an: Bool
    var stil = Stil.zeile
    var linie = true
    /// Höhe ohne Linie: 48, ein Unterpunkt 44.
    var hoehe: CGFloat = 48
    @Environment(\.isEnabled) private var aktiv

    init(_ titel: String, an: Binding<Bool>, stil: Stil = .zeile, linie: Bool = true, hoehe: CGFloat = 48) {
        self.titel = titel
        _an = an
        self.stil = stil
        self.linie = linie
        self.hoehe = hoehe
    }

    var body: some View {
        let zeile = Toggle(isOn: $an) {
            Text(titel).schrift(stil).foregroundStyle(aktiv ? Palette.text : Palette.neben).fixedSize(horizontal: false, vertical: true)
        }
        .tint(Palette.schalter)
        // Der Schalter von iOS ragt zwei Punkte über seinen Platz hinaus.
        .padding(.trailing, 2)
        if linie { zeile.modifier(ZeilenRahmen(linie: true)) } else { zeile.padding(.vertical, 4).frame(minHeight: hoehe) }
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

/// Linie unter einem Feld, dessen Eingabe nicht stimmt.
struct FehlerLinie: View {
    var body: some View { Rectangle().fill(Palette.problem).frame(height: 1.5).accessibilityHidden(true) }
}

/// Warum eine Eingabe nicht stimmt, direkt unter ihrem Feld.
struct FehlerText: View {
    let text: String

    var body: some View {
        Text(text).schrift(.nebenStark).foregroundStyle(Palette.problem).fixedSize(horizontal: false, vertical: true)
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
                if let tag { Text(tag.shortDay) } else { LeererWert(text: leer) }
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
                        TextKnopf(T("action.remove")) {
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
        .environment(\.calendar, TextLanguage.calendar)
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
        .padding(.top, Mass.kopfOben)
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
                        .padding(.top, Mass.titelUnterKopf)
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
    /// Ändert sich dieser Wert, rollt die Seite nach oben.
    var oben: UUID? = nil
    /// Meldet, wo die Leiste beginnt: So weit reicht der Platz ohne Rollen.
    var platzBis: (CGFloat) -> Void = { _ in }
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
                Leiste()
                    .overlay(alignment: .top) { Linie().opacity(verdeckt ? 1 : 0) }
            }
            .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).minY } action: {
                leisteOben = $0
                platzBis($0)
            }
        }
        .background(Palette.grund.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }
}

/// Untere Leiste: drei Wörter und das Plus (neue Gestaltung: mit Zeichen, der gewählte Reiter auf blauer Fläche), auf allen Reitern an derselben Stelle. Das Plus legt an, was zum Reiter passt.
struct Leiste: View {
    @Environment(AppNav.self) private var nav
    @Environment(CoreServices.self) private var core
    @Query private var shipments: [Shipment]
    @Query private var returns: [ReturnCase]
    @AppStorage(LookVariant.storageKey) private var gestaltung = LookVariant.classic.rawValue

    var body: some View {
        HStack(spacing: 0) {
            if LookVariant.shown(gestaltung) == .bold {
                zeichenReiter(.shipments, "tab.shipments", "shippingbox")
                zeichenReiter(.pickup, "tab.pickup", "mappin.and.ellipse")
                zeichenReiter(.returns, "tab.returns", "arrow.uturn.backward")
                Spacer().frame(width: 12)
            } else {
                reiter(.shipments, "tab.shipments")
                Spacer(minLength: 4)
                reiter(.pickup, "tab.pickup")
                Spacer(minLength: 4)
                reiter(.returns, "tab.returns")
                Spacer(minLength: 4)
            }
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
        }
        .padding(.horizontal, Mass.rand)
        .padding(.top, 8)
        .padding(.bottom, Mass.niedrig ? 8 : 2)
        .frame(maxWidth: Mass.breiteste)
        .frame(maxWidth: .infinity)
        .background(Palette.grund.ignoresSafeArea(edges: .bottom))
        // Feste Größe wie in Apples Leisten; langes Drücken zeigt den Reiter groß.
        .dynamicTypeSize(.large)
    }

    /// Zeichen über dem Wort, alle drei gleich breit. Die Wahl zeigt sich dreifach: blaue Fläche, kräftige Schrift, dunkle Farbe.
    private func zeichenReiter(_ tab: AppNav.Tab, _ key: String, _ zeichen: String) -> some View {
        let an: Bool = nav.tab == tab
        let farbe: Color = an ? Palette.text : Palette.neben
        return Button {
            if !an { Haptics.tick() }
            nav.waehle(tab)
        } label: {
            VStack(spacing: 2) {
                Image(systemName: zeichen).font(.system(size: 18, weight: an ? .semibold : .regular))
                    .frame(width: 58, height: 30)
                    .background(an ? StapelFarbe.abholung.vorn : Color.clear, in: Capsule())
                Text(T(key)).font(.system(size: 13, weight: an ? .semibold : .regular)).lineLimit(1).minimumScaleFactor(0.8)
            }
            .foregroundStyle(farbe)
            .frame(maxWidth: .infinity, minHeight: 52)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T(key))
        .accessibilityShowsLargeContentViewer { Label(T(key), systemImage: zeichen) }
        .accessibilityAddTraits(an ? [.isSelected] : [])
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
            HStack(spacing: UndoSatz.luecke(stufe)) {
                HStack(spacing: 10) {
                    // Bei sehr großer Schrift braucht das Wort den Platz.
                    if u.band, !stufe.isAccessibilitySize { BandRest().fill(Palette.band).frame(width: 28, height: 12).accessibilityHidden(true) }
                    was(u)
                }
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

    private func was(_ u: AppNav.Undo) -> some View {
        Text(UndoSatz.text(u, breite: Mass.textBreite, stufe: stufe))
            .schrift(.text)
            .foregroundStyle(Palette.text)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.vertical, stufe.isAccessibilitySize ? 8 : 0)
            .accessibilityLabel(u.ganz)
    }
}

/// „Kaffeebohnen abgeholt“. Passt das nicht neben „Rückgängig“ in eine Zeile (bei sehr großer Schrift zwei), nur „Abgeholt“.
@MainActor
enum UndoSatz {
    /// Bei sehr großer Schrift enger: Sonst passt „Zustellversuch“ auf dem kleinen iPhone nur knapp neben „Rückgängig“.
    static func luecke(_ stufe: DynamicTypeSize) -> CGFloat { stufe.isAccessibilitySize ? 8 : 16 }

    static func text(_ u: AppNav.Undo, breite: CGFloat, stufe: DynamicTypeSize) -> String {
        let gilt = min(stufe, .accessibility1)
        let platz = breite - luecke(gilt) - Stil.stark.breite(T("action.undo"), gilt) - (u.band && !gilt.isAccessibilitySize ? 38 : 0)
        // Auch kein Wort darf mitten durch brechen.
        let worteGanz = u.ganz.components(separatedBy: " ").allSatisfy { Stil.text.breite($0, gilt) <= platz }
        return worteGanz && Stil.text.zeilen(u.ganz, in: platz, gilt) <= (gilt.isAccessibilitySize ? 2 : 1) ? u.ganz : u.kurz
    }
}

/// Linke Spalte von Start und Verlauf. Zum Inhalt bleiben mindestens 16 frei: Erst entfällt der Wochentag, dann wird die Schrift kleiner, nie bricht sie um.
struct WannSatz: Equatable {
    static let hoechstens: CGFloat = Mass.spalte - 16
    let text: String
    let groesse: CGFloat

    init(_ text: String, kurz: String?, stufe: DynamicTypeSize) {
        let voll = Stil.wann.satz(stufe)
        func breite(_ t: String, _ groesse: CGFloat) -> CGFloat {
            (t as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: groesse, weight: .medium)]).width
        }
        let kuerzer = breite(text, voll.groesse) > Self.hoechstens ? kurz ?? text : text
        var groesse = voll.groesse
        while groesse > 11, breite(kuerzer, groesse) > Self.hoechstens { groesse -= 1 }
        self.text = kuerzer
        self.groesse = groesse
    }
}

struct WannText: View {
    let text: String
    var kurz: String? = nil
    @Environment(\.dynamicTypeSize) private var stufe

    var body: some View {
        if stufe.isAccessibilitySize {
            if !text.isEmpty { Text(text).schrift(.wann).foregroundStyle(Palette.text) }
        } else {
            let s = WannSatz(text, kurz: kurz, stufe: stufe)
            Text(s.text).font(.system(size: s.groesse, weight: .medium)).foregroundStyle(Palette.text).lineLimit(1).fixedSize()
                .frame(width: Mass.spalte, alignment: .leading)
        }
    }
}

/// Zeile mit linker Spalte: Die Grundlinien beider Seiten sind gleich. Bei sehr großer Schrift steht das Wort darüber.
struct SpaltenZeile<Inhalt: View>: View {
    let links: String
    var kurz: String? = nil
    @ViewBuilder let inhalt: () -> Inhalt
    @Environment(\.dynamicTypeSize) private var stufe

    var body: some View {
        if stufe.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 0) {
                WannText(text: links)
                inhalt()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                WannText(text: links, kurz: kurz)
                inhalt().frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}

/// Eine Sendung in der Startliste: links wann, rechts Name und Dienst, bei Abholungen Code, Ort und Frist. Nie mit Bild.
struct StartZeile: View {
    let sendung: Shipment
    /// Leer, wenn das Wort schon in der Zeile darüber steht.
    var mitWann = true
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var stufe

    var body: some View {
        let wann = sendung.wann(now: nav.heute)
        SpaltenZeile(links: mitWann ? wann.text : "", kurz: wann.kurz) {
            VStack(alignment: .leading, spacing: 0) {
                NamenZeile(name: sendung.displayTitle, breite: stufe.isAccessibilitySize ? Mass.textBreite : Mass.textBreite - Mass.spalte)
                if wann == .abholen { AbholAngaben(sendung: sendung) } else { dienst }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
        }
        // Den halben Abstand bringt jede Zeile mit, und die ganze Fläche lässt sich antippen.
        .padding(.vertical, stufe.isAccessibilitySize ? 16 : Mass.zeileHalb)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(sendung.vorlesen(now: nav.heute))
    }

    /// „DPD · Verzögert“, „Hermes · Überfällig seit Mi. 23. Dez.“: Nur der Grund trägt Farbe. Ohne Namen heißt die Zeile schon wie der Dienst.
    @ViewBuilder
    private var dienst: some View {
        let wort = sendung.ausnahmeGrund(now: nav.heute)
        // „Bei Hermes nachsehen“ nennt den Dienst selbst.
        let vorn = sendung.hasName && wort != sendung.nachsehen ? sendung.carrier.displayName : ""
        if !wort.isEmpty {
            let anfang = Text(vorn.isEmpty ? "" : vorn + " · ").foregroundStyle(Palette.neben)
            let ganz: Text = anfang + Text(wort).fontWeight(.semibold).foregroundStyle(Palette.problem)
            ganz.schrift(.neben)
        } else if !vorn.isEmpty {
            Text(vorn).schrift(.neben).foregroundStyle(Palette.neben)
        }
    }
}

/// Name einer Sendung mit dem Pfeil, der zeigt, dass sie sich öffnen lässt. Alle Pfeile einer Seite stehen am rechten Rand untereinander.
struct NamenZeile: View {
    let name: String
    let breite: CGFloat
    @Environment(\.dynamicTypeSize) private var stufe

    /// Platz für den Pfeil samt Abstand.
    static func pfeilPlatz(_ stufe: DynamicTypeSize) -> CGFloat { stufe.isAccessibilitySize ? 32 : 20 }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            Getrennt(name, .text, breite: breite - Self.pfeilPlatz(stufe))
                .foregroundStyle(Palette.text).lineLimit(stufe.isAccessibilitySize ? nil : 2)
            Spacer(minLength: 8)
            Pfeil()
        }
    }
}

/// Code, Ort und Frist einer Abholung in einer Zeile; bei sehr großer Schrift erst Code, dann Frist, dann Ort.
struct AbholAngaben: View {
    let sendung: Shipment

    var body: some View {
        AbholCode(sendung: sendung)
        AbholRest(sendung: sendung)
    }
}

/// Der kleine Code. Fehlt er, steht das da; beim Nachbarn braucht es keinen, dann steht hier gleich der Ort.
struct AbholCode: View {
    let sendung: Shipment

    var body: some View {
        if !sendung.codeText.isEmpty {
            CodeText(code: sendung.codeText)
        } else if sendung.codeNoetig {
            Text(T("ticket.noCode")).schrift(.neben).foregroundStyle(Palette.text)
        } else {
            AbholOrt(sendung: sendung)
        }
    }
}

struct AbholRest: View {
    let sendung: Shipment
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var stufe

    var body: some View {
        let gross = stufe.isAccessibilitySize, mitOrt = !sendung.codeText.isEmpty || sendung.codeNoetig
        if !gross, mitOrt { AbholOrt(sendung: sendung) }
        if let zeile = sendung.fristZeile(now: nav.heute) { FristText(zeile: zeile) }
        if gross, mitOrt { AbholOrt(sendung: sendung) }
    }
}

private struct AbholOrt: View {
    let sendung: Shipment

    var body: some View { Text(sendung.placeShortText).schrift(.neben).foregroundStyle(Palette.neben) }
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
                // Nichts Lesbares kommt leer an: Dann sagt die App, dass keine Nummer da war.
                let text = value as? String ?? ""
                DispatchQueue.main.async { self?.onText?(text) }
            }
        }
    }
}
