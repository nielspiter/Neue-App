import SwiftUI
import UIKit

/// Nummer und Dienst zum Bestätigen. Passt die Nummer zu mehreren Diensten, wählt der Nutzer (nie still falsch).
struct ShareView: View {
    let lade: () async -> String
    let zu: () -> Void

    private enum Stand: Equatable { case sucht, da, nichts, voll, fehler, gesichert }

    @State private var stand = Stand.sucht
    @State private var nummer = ""
    @State private var dienst: String?

    private var sicher: Bool { Carriers.isCertain(nummer) }
    private var kandidaten: [Carrier] { Carriers.detect(nummer) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(S(stand == .da ? "share.cancel" : "share.close"), action: zu)
                .font(.body).foregroundStyle(Farbe.neben).buttonStyle(.plain).frame(minHeight: 44)
                .accessibilityIdentifier("shareClose")
            ScrollView {
                VStack(alignment: .leading, spacing: 24) { inhalt }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 16)
            }
            .scrollBounceBehavior(.basedOnSize)
            if stand == .da { speichern }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Farbe.grund.ignoresSafeArea())
        .task { await suche() }
    }

    @ViewBuilder
    private var inhalt: some View {
        switch stand {
        case .sucht: ProgressView().frame(maxWidth: .infinity)
        case .da: gefunden
        case .nichts: meldung("share.none")
        case .voll: meldung("share.full")
        case .fehler: meldung("share.error")
        case .gesichert: meldung("share.saved")
        }
    }

    private func meldung(_ key: String) -> some View {
        Text(S(key)).font(.title3).foregroundStyle(Farbe.text).fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder
    private var gefunden: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(sicher ? name(Carriers.carrier(dienst ?? "")) : S("share.which"))
                .font(.title.weight(.bold)).foregroundStyle(Farbe.text).accessibilityAddTraits(.isHeader)
            Text(Carriers.grouped(nummer)).font(.body.monospacedDigit()).foregroundStyle(Farbe.neben)
        }
        .fixedSize(horizontal: false, vertical: true)
        VStack(alignment: .leading, spacing: 0) {
            if !sicher { ForEach(kandidaten) { wahl($0) } }
            // Von Hand gewählt und nicht unter den Vorschlägen: Auch das ist zu sehen.
            if !sicher, let dienst, !kandidaten.contains(where: { $0.id == dienst }) { wahl(Carriers.carrier(dienst)) }
            Menu {
                ForEach(Carriers.all) { c in Button(name(c)) { dienst = c.id } }
            } label: {
                Text(S("share.other")).font(.body).foregroundStyle(Farbe.neben).frame(minHeight: 52).contentShape(Rectangle())
            }
            .accessibilityIdentifier("shareOther")
        }
    }

    private func wahl(_ c: Carrier) -> some View {
        let an = dienst == c.id
        return Button { dienst = c.id } label: {
            HStack(spacing: 14) {
                Image(systemName: an ? "checkmark.circle.fill" : "circle").font(.system(size: 22)).foregroundStyle(an ? Farbe.text : Farbe.neben)
                    .accessibilityHidden(true)
                Text(name(c)).font(an ? .body.weight(.semibold) : .body).foregroundStyle(Farbe.text)
                Spacer(minLength: 0)
            }
            .frame(minHeight: 52)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(an ? .isSelected : [])
        .accessibilityIdentifier("share-" + c.id)
    }

    private var speichern: some View {
        Button(action: sichern) {
            Text(S("share.save")).font(.body.weight(.semibold)).foregroundStyle(dienst == nil ? Farbe.neben : Farbe.grund)
                .frame(maxWidth: .infinity, minHeight: 56)
                .background(dienst == nil ? Farbe.linie : Farbe.text, in: Capsule())
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(dienst == nil)
        .accessibilityIdentifier("shareSave")
    }

    private func name(_ c: Carrier) -> String { c.id == Carriers.other.id ? S("carrier.other") : c.name }

    private func suche() async {
        guard stand == .sucht else { return }
        guard let n = Carriers.extractNumber(from: await lade()) else { return stand = .nichts }
        guard Eingang.store.isAvailable else { return stand = .fehler }
        nummer = n
        dienst = Carriers.isCertain(n) ? Carriers.detect(n).first?.id : nil
        stand = Eingang.hatPlatz() ? .da : .voll
    }

    private func sichern() {
        guard let dienst, stand == .da else { return }
        let neu = GeteilteNummer(number: Carriers.normalize(nummer), carrierID: dienst)
        Eingang.ablegen(neu)
        // „Gespeichert“ steht nur da, wenn es wirklich in der Ablage liegt.
        guard Eingang.lesen().contains(where: { $0.id == neu.id }) else { return stand = .fehler }
        stand = .gesichert
        UIAccessibility.post(notification: .announcement, argument: S("share.saved"))
    }
}

/// Dieselben Farben wie in der App (`Palette`).
private enum Farbe {
    static let grund = dynamic(0xFFFFFF, 0x0D1118)
    static let text = dynamic(0x10151F, 0xF3F6FB)
    static let neben = dynamic(0x586273, 0xA0ACBE)
    static let linie = dynamic(0xE8ECF2, 0x232B38)

    private static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { traits in
            let v = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255, blue: CGFloat(v & 0xFF) / 255, alpha: 1)
        })
    }
}

/// Text der Erweiterung in der Sprache, die in der App gewählt ist, sonst wie das iPhone.
private func S(_ key: String) -> String {
    let wahl = Eingang.sprache()
    if !wahl.isEmpty, let pfad = Bundle.main.path(forResource: wahl, ofType: "lproj"), let bundle = Bundle(path: pfad) {
        return bundle.localizedString(forKey: key, value: nil, table: nil)
    }
    return NSLocalizedString(key, comment: "")
}
