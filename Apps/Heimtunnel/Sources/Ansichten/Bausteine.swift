import SwiftUI

/// Farbe einer Leuchte. `aus` ist ein leerer Ring (nichts geprüft / nicht prüfbar).
enum LeuchtenFarbe: Equatable {
    case gruen, bernstein, rot, aus

    init(_ a: Ampel) {
        switch a {
        case .gruen: self = .gruen
        case .gelb: self = .bernstein
        case .rot: self = .rot
        }
    }

    var farbe: Color {
        switch self {
        case .gruen: return HTStyle.Farbe.gut
        case .bernstein: return HTStyle.Farbe.warnung
        case .rot: return HTStyle.Farbe.schlecht
        case .aus: return HTStyle.Farbe.linie
        }
    }
}

/// Runde Leuchte (Ø 12 pt). Farbe nur als Punkt, nie als Fläche.
struct Leuchte: View {
    let farbe: LeuchtenFarbe
    var groesse: CGFloat = HTStyle.Mass.leuchte

    var body: some View {
        ZStack {
            if farbe == .aus {
                Circle().stroke(HTStyle.Farbe.linie, lineWidth: HTStyle.Mass.rahmen)
            } else {
                Circle().fill(farbe.farbe)
            }
        }
        .frame(width: groesse, height: groesse)
        .accessibilityHidden(true)
    }
}

/// Kleines Buchsen-Etikett in Mono-Schrift mit 1-pt-Rahmen („gemessen“, „vermutet“, „STANDARD“).
struct HerkunftsEtikett: View {
    let text: String

    var body: some View {
        Text(text)
            .font(HTStyle.Schrift.etikett)
            .foregroundStyle(HTStyle.Farbe.leise)
            .padding(.horizontal, 4)
            .padding(.vertical, 1)
            .background(HTStyle.aktiv.leicht ? HTStyle.Farbe.flaeche : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: HTStyle.Mass.radiusEtikett))
            .overlay(RoundedRectangle(cornerRadius: HTStyle.Mass.radiusEtikett)
                .stroke(HTStyle.aktiv.leicht ? Color.clear : HTStyle.Farbe.haar, lineWidth: HTStyle.Mass.linie))
            .fixedSize()
    }
}

/// Abschnitt: kleine Überschrift (keine Versalien) mit Haarlinie darunter.
struct Abschnitt<Inhalt: View>: View {
    let titel: String
    @ViewBuilder var inhalt: Inhalt

    var body: some View {
        VStack(alignment: .leading, spacing: HTStyle.Mass.eng) {
            Text(titel)
                .font(HTStyle.Schrift.abschnitt)
                .foregroundStyle(HTStyle.Farbe.leise)
                .accessibilityAddTraits(.isHeader)
            Rectangle().fill(HTStyle.Farbe.haar).frame(height: HTStyle.Mass.linie)
            inhalt
        }
        .padding(.top, HTStyle.Mass.abstand)
    }
}

/// Haarlinie über die ganze Breite.
struct Haarlinie: View {
    var body: some View {
        Rectangle().fill(HTStyle.Farbe.haar).frame(height: HTStyle.Mass.linie).accessibilityHidden(true)
    }
}

/// Eine Prüf-Zeile: Statuspunkt, Befund als Satz, darunter die Herkunft als Wort (Grotesk, gut lesbar).
struct PruefLeuchtenZeile: View {
    let leuchte: LeuchtenFarbe
    let text: String
    let herkunft: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Leuchte(farbe: leuchte)
                .alignmentGuide(.firstTextBaseline) { d in d[.bottom] - 1 }
            VStack(alignment: .leading, spacing: 2) {
                Text(text)
                    .font(HTStyle.Schrift.zeilenTitel)
                    .foregroundStyle(HTStyle.Farbe.text)
                    .fixedSize(horizontal: false, vertical: true)
                Text(herkunft)
                    .font(HTStyle.Schrift.herkunft)
                    .foregroundStyle(HTStyle.Farbe.leise)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 12)
        .frame(minHeight: HTStyle.Mass.minZiel)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Herkunft einer Aussage als kleines Zeichen mit Wort: voll = gemessen, Ring = vermutet, gestrichelt = nicht prüfbar.
struct HerkunftsMarke: View {
    let herkunft: Herkunft

    var body: some View {
        HStack(spacing: 5) {
            zeichen
                .frame(width: 7, height: 7)
                .accessibilityHidden(true)
            Text(T(herkunft.textKey))
                .font(HTStyle.Schrift.herkunft)
                .foregroundStyle(HTStyle.Farbe.text)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder
    private var zeichen: some View {
        switch herkunft {
        case .gemessen, .vonIOS:
            Circle().fill(HTStyle.Farbe.text)
        case .vermutet, .adresseOk:
            Circle().stroke(HTStyle.Farbe.text, lineWidth: HTStyle.Mass.linie)
        case .nichtPruefbar, .tagebuch:
            Circle().stroke(HTStyle.Farbe.leise, style: StrokeStyle(lineWidth: HTStyle.Mass.linie, dash: [1.5, 1.5]))
        }
    }
}

/// Stand eines Halts auf der Schritt-Linie.
enum SchrittStand: Equatable {
    case erledigt, jetzt, offen
}

/// Ein Halt auf einer senkrechten feinen Linie (Einrichten, Anmeldeseite): Punkt links, Inhalt rechts,
/// die Linie läuft bis zum nächsten Halt. Mit `nummer` wird der Punkt ein kleiner Kreis mit Ziffer.
struct SchrittHalt<Inhalt: View>: View {
    let stand: SchrittStand
    var nummer: Int? = nil
    var letzter = false
    @ViewBuilder var inhalt: Inhalt

    private var groesse: CGFloat { nummer == nil ? HTStyle.Mass.halt : HTStyle.Mass.haltNummer }

    var body: some View {
        inhalt
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, HTStyle.Mass.haltEinzug)
            .padding(.bottom, letzter ? 0 : 18)
            .background(alignment: .topLeading) {
                ZStack(alignment: .top) {
                    if !letzter {
                        Rectangle()
                            .fill(HTStyle.Farbe.linie)
                            .frame(width: HTStyle.Mass.linie)
                            .frame(maxHeight: .infinity)
                    }
                    marke
                        .padding(.top, nummer == nil ? 5 : 0)
                }
                .frame(width: HTStyle.Mass.haltNummer)
                .accessibilityHidden(true)
            }
    }

    @ViewBuilder
    private var marke: some View {
        ZStack {
            Circle().fill(fuellung)
            Circle().stroke(randFarbe, lineWidth: stand == .jetzt && nummer == nil ? 2 : HTStyle.Mass.linie)
            if let nummer {
                Text(verbatim: "\(nummer)")
                    .font(HTStyle.Schrift.miniStark)
                    .foregroundStyle(stand == .offen ? HTStyle.Farbe.leise : HTStyle.Farbe.aufAkzent)
            }
        }
        .frame(width: groesse, height: groesse)
    }

    private var fuellung: Color {
        switch stand {
        case .erledigt: return HTStyle.Farbe.gut
        case .jetzt: return nummer == nil ? HTStyle.Farbe.grund : HTStyle.Farbe.akzent
        case .offen: return HTStyle.Farbe.grund
        }
    }

    private var randFarbe: Color {
        switch stand {
        case .erledigt: return HTStyle.Farbe.gut
        case .jetzt: return HTStyle.Farbe.akzent
        case .offen: return nummer == nil ? HTStyle.Farbe.leise : HTStyle.Farbe.linie
        }
    }
}

/// Hinweis „gehört zu Plus“ mit Knopf zur Bezahlseite.
struct PlusHinweis: View {
    let text: String
    let oeffnen: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: HTStyle.Mass.eng) {
            Text(text)
                .font(HTStyle.Schrift.zeile)
                .foregroundStyle(HTStyle.Farbe.text)
                .fixedSize(horizontal: false, vertical: true)
            Button(T("plus.show"), action: oeffnen)
                .buttonStyle(HTNebenKnopf())
        }
    }
}

/// Waagrechte Linie in der Mitte des Rahmens (für Strecke, Tagesbänder, gestrichelte Abzweige).
struct GestrichelteLinie: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.midY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        return p
    }
}

/// Senkrechte Linie in der Mitte des Rahmens.
struct SenkrechteLinie: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        return p
    }
}

/// Zeilen, die bei Platzmangel umbrechen (Etiketten, Menüweg-Tasten).
struct UmbruchLayout: Layout {
    var abstand: CGFloat = 6

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let breite = proposal.width ?? .infinity
        var x: CGFloat = 0
        var y: CGFloat = 0
        var zeilenHoehe: CGFloat = 0
        var maxX: CGFloat = 0
        for sv in subviews {
            let g = sv.sizeThatFits(ProposedViewSize(width: breite, height: nil))
            if x > 0 && x + g.width > breite {
                x = 0
                y += zeilenHoehe + abstand
                zeilenHoehe = 0
            }
            x += g.width + abstand
            maxX = max(maxX, x - abstand)
            zeilenHoehe = max(zeilenHoehe, g.height)
        }
        let w = breite.isFinite ? breite : maxX
        return CGSize(width: w, height: y + zeilenHoehe)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var zeilenHoehe: CGFloat = 0
        for sv in subviews {
            let g = sv.sizeThatFits(ProposedViewSize(width: bounds.width, height: nil))
            if x > bounds.minX && x + g.width > bounds.maxX {
                x = bounds.minX
                y += zeilenHoehe + abstand
                zeilenHoehe = 0
            }
            sv.place(at: CGPoint(x: x, y: y), anchor: .topLeading, proposal: ProposedViewSize(width: min(g.width, bounds.width), height: g.height))
            x += g.width + abstand
            zeilenHoehe = max(zeilenHoehe, g.height)
        }
    }
}
