import SwiftUI
import UIKit

/// Titel eines Reiters: überall gleiche Höhe, gleicher Rand, gleiche Schrift. Darunter wahlweise eine graue Zeile, rechts ein Knopf.
struct SeitenKopf<Rechts: View>: View {
    let titel: String
    var zeile: String?
    @ViewBuilder var rechts: () -> Rechts

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            VStack(alignment: .leading, spacing: 1) {
                Text(titel)
                    .schrift(.reiter)
                    .foregroundStyle(Farbe.tinte)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .accessibilityAddTraits(.isHeader)
                if let zeile {
                    Text(zeile)
                        .schrift(.text)
                        .foregroundStyle(Farbe.leise)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 8)
            rechts()
        }
        .padding(.top, 5)
    }
}

extension SeitenKopf where Rechts == EmptyView {
    init(titel: String, zeile: String? = nil) {
        self.init(titel: titel, zeile: zeile, rechts: { EmptyView() })
    }
}

private struct NiedrigSchluessel: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    /// Kleines iPhone (Bildschirm unter 700 Punkte hoch): Fotos und Sätze werden kleiner, damit nichts Wichtiges unter dem Knopf liegt.
    var niedrig: Bool {
        get { self[NiedrigSchluessel.self] }
        set { self[NiedrigSchluessel.self] = newValue }
    }
}

/// Großer Satz einer Seite.
struct Satz: View {
    let text: String
    @Environment(\.niedrig) private var niedrig
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .schrift(niedrig ? .befundKlein : .befund)
            .foregroundStyle(Farbe.tinte)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Text unter dem großen Satz.
struct Beitext: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .schrift(.text)
            .foregroundStyle(Farbe.leise)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Umschalter: eines von wenigen Wörtern ist gewählt. Bei sehr großer Schrift untereinander; passen die Wörter nicht nebeneinander, rollen sie.
struct Umschalter<Wert: Hashable>: View {
    let werte: [Wert]
    let gewaehlt: Wert
    let name: (Wert) -> String
    let waehle: (Wert) -> Void
    @Environment(\.dynamicTypeSize) private var schrift

    var body: some View {
        Group {
            if schrift.isAccessibilitySize {
                VStack(spacing: 0) { ForEach(werte, id: \.self) { feld($0, breit: true) } }
            } else {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 0) { ForEach(werte, id: \.self) { feld($0, breit: true) } }
                    rollend
                }
            }
        }
        .background(Farbe.flaeche, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private var rollend: some View {
        ScrollViewReader { leser in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 0) { ForEach(werte, id: \.self) { feld($0, breit: false).id($0) } }
            }
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .onAppear { leser.scrollTo(gewaehlt, anchor: .center) }
            .onChange(of: gewaehlt) { _, neu in withAnimation { leser.scrollTo(neu, anchor: .center) } }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func feld(_ w: Wert, breit: Bool) -> some View {
        let an = w == gewaehlt
        return Button { waehle(w) } label: {
            Text(name(w))
                .schrift(an ? .nebenStark : .neben)
                .foregroundStyle(an ? Farbe.tinte : Farbe.leise)
                .lineLimit(1)
                .padding(.horizontal, breit ? 4 : 11)
                .frame(maxWidth: breit ? .infinity : nil, minHeight: 38)
                .background {
                    if an { Capsule().fill(Farbe.grund).shadow(color: .black.opacity(0.14), radius: 2, y: 1) }
                }
                .padding(3)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(an ? .isSelected : [])
    }
}

/// Kleine Beschriftung im Foto, weiß auf dunkel. Im schmalen Streifen kleiner und dichter.
struct FotoMarke: View {
    let text: String
    var schmal = false

    var body: some View {
        Text(text)
            .schrift(schmal ? .streifenMarke : .marke)
            .foregroundStyle(.white)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .padding(.horizontal, schmal ? 6 : 11)
            .padding(.vertical, schmal ? 4 : 5)
            .background(Farbe.dunkelImFoto.opacity(schmal ? 0.74 : 0.62), in: Capsule())
            .accessibilityHidden(true)
    }
}

/// Runder Knopf oben im Foto (Zurück, Schließen), 44 groß. Auf weißem Grund hell statt dunkel.
struct RundKnopf: View {
    let symbol: String
    let name: String
    var aufFoto = true
    let aktion: () -> Void

    var body: some View {
        Button(action: aktion) { RundZeichen(symbol: symbol, aufFoto: aufFoto) }
            .buttonStyle(.plain)
            .accessibilityLabel(name)
    }
}

/// Aussehen des runden Knopfs, auch für ein Menü.
struct RundZeichen: View {
    let symbol: String
    var aufFoto = true
    /// Statt des Zeichens dreht sich ein Rad.
    var arbeitet = false

    var body: some View {
        Group {
            if arbeitet {
                ProgressView().tint(aufFoto ? Color.white : Farbe.tinte)
            } else {
                Image(systemName: symbol).font(.system(size: 18, weight: .semibold))
            }
        }
        .foregroundStyle(aufFoto ? Color.white : Farbe.tinte)
        .frame(width: 44, height: 44)
        .background(aufFoto ? Farbe.dunkelImFoto.opacity(0.62) : Farbe.flaeche, in: Circle())
        // Feiner heller Rand: Vor dunklen Bäumen bliebe sonst nur der Pfeil übrig.
        .overlay { if aufFoto { Circle().strokeBorder(Color.white.opacity(0.35), lineWidth: 1) } }
        .contentShape(Circle())
    }
}

/// Pfeil am Ende einer antippbaren Zeile. Wächst mit der Schrift; schräg, wenn die Zeile aus der App hinausführt.
struct Pfeil: View {
    var hinaus = false

    var body: some View {
        Image(systemName: hinaus ? "arrow.up.right" : "chevron.right")
            .schrift(.feinStark)
            .foregroundStyle(Farbe.leise)
            .accessibilityHidden(true)
    }
}

/// Zwei Wörter unter einem Foto bei sehr großer Schrift: Im Foto würden sie das Motiv verdecken.
struct WortPaar: View {
    let links: String
    let rechts: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(links).schrift(.wort).foregroundStyle(Farbe.leise)
            Spacer(minLength: 8)
            Text(rechts).schrift(.marke).foregroundStyle(Farbe.akzent)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .accessibilityHidden(true)
    }
}

/// Zeichen für den Horizont: blasse Waagrechte, darüber die schiefe Linie.
struct HorizontZeichen: View {
    var body: some View {
        Canvas { zeichnung, g in
            let s = StrokeStyle(lineWidth: 2, lineCap: .round)
            var gerade = Path()
            gerade.move(to: CGPoint(x: g.width * 0.08, y: g.height * 0.5))
            gerade.addLine(to: CGPoint(x: g.width * 0.92, y: g.height * 0.5))
            zeichnung.stroke(gerade, with: .color(Farbe.akzent.opacity(0.3)), style: s)
            var schief = Path()
            schief.move(to: CGPoint(x: g.width * 0.1, y: g.height * 0.68))
            schief.addLine(to: CGPoint(x: g.width * 0.9, y: g.height * 0.32))
            zeichnung.stroke(schief, with: .color(Farbe.akzent), style: s)
        }
        .frame(width: 26, height: 22)
        .accessibilityHidden(true)
    }
}

/// Das Teilen-Blatt von iOS. Danach ist die Datei wieder weg, egal ob geteilt oder abgebrochen wurde.
struct TeilenBlatt: UIViewControllerRepresentable {
    let datei: URL
    /// Wirklich geteilt, nicht abgebrochen.
    var geteilt: () -> Void = {}

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let blatt = UIActivityViewController(activityItems: [datei], applicationActivities: nil)
        blatt.completionWithItemsHandler = { _, fertig, _, _ in
            Bildwerk.teilenAufraeumen()
            if fertig { geteilt() }
        }
        return blatt
    }

    func updateUIViewController(_ blatt: UIActivityViewController, context: Context) {}
}

struct TeilenZiel: Identifiable {
    let datei: URL
    var id: URL { datei }
}
