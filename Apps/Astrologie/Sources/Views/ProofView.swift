import SwiftUI

/// Rechnung hinter einem Transit: wo der Planet am Himmel steht, wo der andere bei der Geburt stand und welcher Winkel dazwischen liegt.
struct TransitProof {
    let hit: TransitHit
    /// Beim Mond der Augenblick des genauen Winkels, sonst Mittag des Tages.
    let moment: Date
    let sky: Double
    let birth: Double
    /// Kürzerer Winkel zwischen beiden, 0…180 Grad.
    let angle: Double

    init?(hit: TransitHit, natal: [Planet: EclipticPosition], reference: Date) {
        guard let born = natal[hit.natal]?.longitude else { return nil }
        self.hit = hit
        moment = hit.exactAt ?? reference
        birth = born
        sky = Ephemeris.position(of: hit.transiting, jdUT: Ephemeris.julianDay(moment)).longitude
        angle = Aspects.separation(sky, born)
    }

    /// „14,3° Löwe“. Abgeschnitten statt gerundet, damit nie „30,0°“ dasteht.
    static func place(_ longitude: Double) -> String {
        let inSign = Ephemeris.norm(longitude).truncatingRemainder(dividingBy: 30)
        return ((inSign * 10).rounded(.down) / 10).oneDecimal + "° " + TransitText.sign(Sign(longitude: longitude))
    }
}

/// Was die Rechnung gerade zeigt (für das Blatt).
struct ProofItem: Identifiable {
    let id = UUID()
    let proof: TransitProof
}

/// „So gerechnet“: der eigene Nutzen von Aspekta in einem Blatt. Jede Aussage lässt sich mit einer Planeten-Tabelle und am echten Himmel
/// nachprüfen, und die App sagt, wo die Rechnung aufhört und die Deutung beginnt.
struct ProofView: View {
    let proof: TransitProof
    let birth: BirthData?
    let place: SkyPlace?
    let onSky: () -> Void
    let onClose: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    private var hit: TransitHit { proof.hit }
    private var timeKnown: Bool { birth?.timeKnown == true }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(TransitText.plain(hit))
                            .font(InkFont.title(26))
                            .foregroundStyle(Ink.ink)
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityAddTraits(.isHeader)
                        Text(TransitText.fine(hit, timeKnown: timeKnown)).font(InkFont.text(15)).foregroundStyle(Ink.mute)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    // Dieselbe Zeichnung wie auf „Heute“; ohne Ort gibt es keinen Horizont, dann genügen die Zahlen.
                    if let place, let birth {
                        AngleDome(scene: AngleScene(proof: proof, place: place), year: DateText.year(birth), showsSigns: true)
                            .padding(.horizontal, -Ink.gutter)
                        // Unten steht die Höhe am Himmel, eine andere Zahl als der Winkel im Bild.
                        Text(T("proof.picture")).font(InkFont.small()).foregroundStyle(Ink.mute)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    VStack(alignment: .leading, spacing: 0) {
                        row(T("proof.sky", TransitText.body(hit.transiting), momentText), TransitProof.place(proof.sky))
                        row(T("proof.birth", TransitText.body(hit.natal)), TransitProof.place(proof.birth))
                        row(T("proof.angle"), proof.angle.oneDecimal + "°")
                    }
                    Text(rule).font(InkFont.text(17)).foregroundStyle(Ink.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    if !timeKnown {
                        Text(T("proof.notime")).font(InkFont.text(15)).foregroundStyle(Ink.mute)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if let place { live(place) }
                    Hairline()
                    Text(T("proof.limit")).font(InkFont.text(15)).foregroundStyle(Ink.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(Ink.gutter)
            }
            .background(Ink.sheet.ignoresSafeArea())
            .navigationTitle(T("proof.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("sky.close"), action: onClose) }
            }
        }
        .dynamicTypeSize(...InkFont.largest)
    }

    /// Ohne Geburtszeit wäre die Uhrzeit des Mond-Winkels auf Minuten genau vorgetäuscht.
    private var momentText: String {
        guard hit.exactAt != nil else { return T("proof.noon") }
        return timeKnown ? DateText.time(proof.moment) : T("proof.today")
    }

    private var rule: String {
        let name = T("aspect.\(hit.kind)").firstUpper, degrees = Int(hit.kind.rawValue)
        if hit.transiting == .moon { return T("proof.rule.moon", name, degrees) }
        return T("proof.rule", name, degrees, (hit.kind.orb * 0.5).oneDecimal)
    }

    private func row(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Group {
                if typeSize.isAccessibilitySize { largeRow(title, value) } else { sideRow(title, value) }
            }
            .font(InkFont.text(17))
            .padding(.vertical, 12)
            Hairline()
        }
        .accessibilityElement(children: .combine)
    }

    /// Der Wert steht in jeder Zeile rechts neben der Bezeichnung; ist sie lang, bricht sie um.
    private func sideRow(_ title: String, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(title).foregroundStyle(Ink.mute).fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Text(value).foregroundStyle(Ink.ink).monospacedDigit().lineLimit(1).fixedSize()
        }
    }

    private func largeRow(_ title: String, _ value: String) -> some View {
        ViewThatFits(in: .horizontal) {
            sideRow(title, value).lineLimit(1)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).foregroundStyle(Ink.mute)
                Text(value).foregroundStyle(Ink.ink).monospacedDigit()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// Jetzt am Himmel: der Beweis für draußen.
    @ViewBuilder private func live(_ place: SkyPlace) -> some View {
        if let now = SkyRow.all(at: SkyClock.now, place: place).first(where: { $0.body == hit.transiting }) {
            VStack(alignment: .leading, spacing: 4) {
                Text(SkyText.focus(now.body, now.pos, isUp: now.isUp)).font(InkFont.text(17)).foregroundStyle(Ink.ink)
                    .fixedSize(horizontal: false, vertical: true)
                if let note = place.note { Text(note).font(InkFont.small()).foregroundStyle(Ink.mute) }
                InkLink(title: T("proof.look"), systemImage: "moon.stars", action: onSky)
            }
        }
    }
}
