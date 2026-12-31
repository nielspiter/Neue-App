import PhotoCore
import SwiftUI
import UIKit

// Neue Gestaltung (`LookVariant.bold`) für zwei Zustände, in denen FotoSaldo zu wenig sieht: Zugriff ausgeschaltet, und begrenzter Zugriff
// ohne einen einzigen Fund. Beide sagen in der Überschrift, was los ist, und zeigen den Weg in den Einstellungen.

/// Reine Regeln (getestet).
enum BoldAccess {
    /// Begrenzter Zugriff und nichts zu tun: „Hier ist schon aufgeräumt“ gälte nur für die freigegebenen Bilder.
    @MainActor static func seesTooLittle(_ access: LibraryStore.Access, _ report: LibraryReport) -> Bool {
        access == .limited && StartView.primary(report) == nil
    }

    /// Felder im Raster, immer volle Reihen zu vier.
    static func slots(isShort: Bool) -> Int { isShort ? 8 : 12 }

    /// Davon eigene Bilder. Mindestens die Hälfte bleibt grau: Der Rest der Mediathek fehlt.
    static func pictures(_ count: Int, slots: Int) -> Int { min(max(0, count), slots > 8 ? 5 : 4) }

    @MainActor static func openSettings(_ openURL: OpenURLAction) {
        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
    }
}

/// Zugriff ausgeschaltet: was das heißt, drei Schritte, darunter dieselben Zusagen wie bisher.
struct BoldAccessDenied: View {
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Auf kleinen iPhones und bei größter Schrift sagen die Worte allein, was anzutippen ist.
    private var showsRows: Bool { !LStyle.isShortScreen && !typeSize.isAccessibilitySize }

    var body: some View {
        let gap: CGFloat = LStyle.isShortScreen ? 12 : 20
        return VStack(alignment: .leading, spacing: 0) {
            Text(T("bold.denied.title")).lFont(.title).foregroundStyle(LStyle.fg).fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(T("access.denied")).lFont(.body).foregroundStyle(LStyle.mute).fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
            VStack(alignment: .leading, spacing: gap) {
                BoldStep(number: 1, title: T("bold.step.photos")) {
                    if showsRows { SettingsLine(title: T("bold.row.photos"), symbol: "photo", mark: "chevron.right", isChosen: false) }
                }
                BoldStep(number: 2, title: T("bold.step.full")) {
                    if showsRows { SettingsLine(title: T("bold.row.full"), symbol: nil, mark: "checkmark", isChosen: true) }
                }
                BoldStep(number: 3, title: T("bold.step.back")) { Hint(T("bold.step.back.sub")) }
            }
            .padding(.top, LStyle.isShortScreen ? 14 : 28)
            ThinRule().padding(.top, LStyle.isShortScreen ? 14 : 28).padding(.bottom, LStyle.isShortScreen ? 10 : 16)
            VStack(alignment: .leading, spacing: 8) {
                Hint(T("access.limited"))
                Hint(T("access.body") + " " + T("access.b3"))
            }
        }
    }
}

/// Ein nummerierter Schritt.
private struct BoldStep<Extra: View>: View {
    let number: Int
    let title: String
    @ViewBuilder let extra: () -> Extra
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let side: CGFloat = typeSize.isAccessibilitySize ? 38 : 28
        return HStack(alignment: .top, spacing: 12) {
            Text("\(number)").font(.custom(LType.strong, fixedSize: side * 0.54)).foregroundStyle(LStyle.bg)
                .frame(width: side, height: side)
                .background(Circle().fill(LStyle.fg))
            VStack(alignment: .leading, spacing: 4) {
                Text(title).lFont(.body).foregroundStyle(LStyle.fg).fixedSize(horizontal: false, vertical: true)
                extra()
            }
            .padding(.top, 2)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }
}

/// So sieht die Zeile in den Einstellungen des iPhones ungefähr aus. Nur ein Bild, nicht zum Antippen.
private struct SettingsLine: View {
    let title: String
    let symbol: String?
    let mark: String
    let isChosen: Bool

    var body: some View {
        HStack(spacing: 10) {
            if let symbol { Image(systemName: symbol).font(.system(size: 16)).foregroundStyle(LStyle.link).frame(width: 26) }
            Text(title).lFont(.small).foregroundStyle(LStyle.fg).lineLimit(1).minimumScaleFactor(0.7)
            Spacer(minLength: 8)
            Image(systemName: mark).font(.system(size: 14, weight: .semibold)).foregroundStyle(isChosen ? LStyle.link : LStyle.ring)
        }
        .padding(.horizontal, 14)
        .frame(height: 46)
        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(LStyle.card))
        .padding(.top, 4)
        // Der Schritt darüber sagt dasselbe.
        .accessibilityHidden(true)
    }
}

/// Begrenzter Zugriff ohne Fund: wie viel FotoSaldo überhaupt sieht, dieselben Bilder und graue Felder für alles andere.
struct BoldLimited: View {
    let count: Int
    /// Die neuesten freigegebenen Fotos, die bleiben.
    let photos: [LibItem]

    private var title: String { count == 0 ? T("bold.limited.none") : TCount("bold.limited.title", count) }
    private var message: String { count == 0 ? T("bold.limited.rest") : T("bold.limited.nothing") + " " + T("bold.limited.rest") }

    var body: some View {
        let isShort: Bool = LStyle.isShortScreen
        return VStack(alignment: .leading, spacing: 0) {
            Text(title).font(.custom(LType.strong, size: 26, relativeTo: .title)).tracking(-0.5).foregroundStyle(LStyle.fg)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("limited.title")
                .padding(.top, isShort ? 2 : 14)
            Text(message).lFont(.body).foregroundStyle(LStyle.mute).fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
            VStack(alignment: .leading, spacing: 8) {
                grid(isShort).accessibilityHidden(true)
                HStack(spacing: 6) {
                    Image(systemName: "eye.slash").foregroundStyle(LStyle.ring)
                    Text(T("bold.limited.grey")).foregroundStyle(LStyle.mute).fixedSize(horizontal: false, vertical: true)
                }
                .lFont(.small)
                .accessibilityHidden(true)
            }
            .padding(.top, isShort ? 14 : 24)
            ThinRule().padding(.top, isShort ? 12 : 22).padding(.bottom, isShort ? 10 : 16)
            Text(T("bold.limited.more")).lFont(.body).foregroundStyle(LStyle.fg).fixedSize(horizontal: false, vertical: true)
            Hint(T("bold.limited.local")).padding(.top, 4)
        }
        .padding(.bottom, 8)
    }

    private func grid(_ isShort: Bool) -> some View {
        let slots: Int = BoldAccess.slots(isShort: isShort)
        let own: [LibItem] = Array(photos.prefix(BoldAccess.pictures(photos.count, slots: slots)))
        let height: CGFloat = isShort ? 48 : 76
        let columns: [GridItem] = Array(repeating: GridItem(.flexible(), spacing: 4), count: 4)
        return LazyVGrid(columns: columns, spacing: 4) {
            ForEach(own) { item in
                Tile(item: item).frame(maxWidth: .infinity).frame(height: height).verdict(.stays, size: 20)
            }
            ForEach(own.count..<slots, id: \.self) { _ in
                RoundedRectangle(cornerRadius: LStyle.thumbRadius, style: .continuous).fill(LStyle.card)
                    .frame(height: height)
                    .overlay { Image(systemName: "eye.slash").font(.system(size: 16)).foregroundStyle(LStyle.ring) }
            }
        }
    }
}

/// Zuerst mehr freigeben, daneben bleibt der Durchgang erreichbar. In größter Schrift steht nur der Hauptknopf fest.
struct BoldLimitedFoot: View {
    let passTitle: String
    let onPass: () -> Void
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(spacing: 10) {
            Button { BoldAccess.openSettings(openURL) } label: { Text(T("bold.limited.open")).frame(maxWidth: .infinity) }
                .buttonStyle(LButtonStyle())
                .accessibilityIdentifier("limited.settings")
            if !typeSize.isAccessibilitySize { BoldPassButton(title: passTitle, action: onPass) }
        }
    }
}

/// „Durchgang Dezember“ als ruhige zweite Wahl.
struct BoldPassButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) { Text(title).frame(maxWidth: .infinity) }
            .buttonStyle(LButtonStyle(kind: .soft))
            .accessibilityIdentifier("limited.pass")
    }
}
