import SwiftUI

/// „Schildertafel mit Haltesperre“ (Platz 1): wenige riesige Schilder für Eltern/Großeltern oder Kinder.
/// Oben ein Sperrband: Festhalten (2 s) entsperrt das Ändern der Lieblingssender; alles andere bleibt aus dem Weg.
struct TafelView: View {
    @Environment(TVStore.self) private var store
    @Environment(AppNav.self) private var nav
    @AppStorage(Prefs.favouritesKey) private var favouritesRaw = ""
    @State private var unlocked = false
    @State private var holding = false
    @State private var editing: Int?
    @State private var draft = ""
    @State private var draftName = ""

    private var favourites: [Favourite] { Favourite.list(from: favouritesRaw) }

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                PageTitle(text: T("tab.tafel"))
                lockBand
                if let e = store.lastError { ErrorBar(error: e) { nav.showCheck = true } }
                sign(store.powerTitle, symbol: "power", danger: true) { store.press(.power) }
                HStack(spacing: 12) {
                    sign(T("tafel.quieter"), symbol: "speaker.minus", repeats: true) { store.press(.volumeDown) }
                    sign(T("tafel.louder"), symbol: "speaker.plus", repeats: true) { store.press(.volumeUp) }
                }
                FieldTitle(text: T("tafel.favourites"))
                HStack(spacing: 12) {
                    ForEach(Array(favourites.enumerated()), id: \.offset) { i, f in
                        PultKey(height: 110, action: {
                            // Leeres Feld: gleich einrichten, da gibt es nichts zu schützen.
                            if unlocked || f.isEmpty { draft = f.number; draftName = f.name; editing = i } else { tune(f.number) }
                        }) { favouriteLabel(f) }
                    }
                }
                HStack(spacing: 12) {
                    sign(T("tafel.prev"), symbol: "chevron.down", repeats: true) { store.press(.channelDown) }
                    sign(T("tafel.next"), symbol: "chevron.up", repeats: true) { store.press(.channelUp) }
                }
                Text(unlocked ? T("tafel.editHint") : T("tafel.hint"))
                    .font(StyleFont.text(15)).foregroundStyle(Palette.sub)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(16)
        }
        .alert(T("tafel.editTitle"), isPresented: Binding(get: { editing != nil }, set: { if !$0 { editing = nil } })) {
            TextField(T("tafel.editName"), text: $draftName)
            TextField(T("tafel.editNumber"), text: $draft).keyboardType(.numberPad)
            Button(T("common.save")) { save() }
            Button(T("common.cancel"), role: .cancel) { editing = nil }
        }
    }

    /// Sperrband: Festhalten entsperrt; nochmal tippen sperrt wieder.
    private var lockBand: some View {
        HStack(spacing: 10) {
            Image(systemName: unlocked ? "lock.open" : "lock")
            Text(unlocked ? T("tafel.unlocked") : (holding ? T("tafel.holding") : T("tafel.locked")))
                .font(StyleFont.label(14))
            Spacer()
        }
        .padding(12)
        .foregroundStyle(Palette.ink)
        .background(unlocked ? Palette.card : Palette.tint, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(unlocked ? Palette.accent : Palette.hair, lineWidth: unlocked ? 2 : 1))
        .onLongPressGesture(minimumDuration: 2, pressing: { holding = $0 }) {
            unlocked = true
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
        .onTapGesture { if unlocked { unlocked = false } }
        .accessibilityElement(children: .combine)
        .accessibilityAction(named: T("tafel.toggleLock")) { unlocked.toggle() }
    }

    private func sign(_ title: String, symbol: String, danger: Bool = false, repeats: Bool = false, action: @escaping () -> Void) -> some View {
        PultKey(height: 96, action: action, repeats: repeats) {
            VStack(spacing: 6) {
                Image(systemName: symbol).font(.system(size: 30, weight: .semibold))
                    .foregroundStyle(danger ? Palette.power : Palette.ink)
                Text(title).font(StyleFont.key(22)).lineLimit(2).minimumScaleFactor(0.6).multilineTextAlignment(.center)
            }
        }
    }

    /// Sender eintippen: Ziffern nacheinander, dann OK.
    private func tune(_ channel: String) {
        Task { @MainActor in
            for ch in channel { if let n = Int(String(ch)) { store.press(.digit(n)); try? await Task.sleep(for: .milliseconds(250)) } }
            store.press(.ok)
        }
    }

    private func save() {
        guard let i = editing else { return }
        var list = favourites
        list[i] = Favourite(name: draftName, number: draft)
        favouritesRaw = Favourite.raw(list)
        editing = nil
    }

    @ViewBuilder
    private func favouriteLabel(_ f: Favourite) -> some View {
        if f.isEmpty {
            VStack(spacing: 6) {
                Image(systemName: "plus").font(.system(size: 22, weight: .semibold)).foregroundStyle(Palette.accent)
                Text(T("tafel.choose")).font(StyleFont.key(15)).lineLimit(2).minimumScaleFactor(0.6).multilineTextAlignment(.center)
            }
        } else if f.name.isEmpty {
            Text(f.number).font(StyleFont.keyNumber(34)).lineLimit(1).minimumScaleFactor(0.5)
        } else {
            VStack(spacing: 4) {
                Text(f.name).font(StyleFont.key(22)).lineLimit(1).minimumScaleFactor(0.6)
                Text(f.number).font(StyleFont.keyNumber(15)).foregroundStyle(Palette.sub)
            }
        }
    }
}

/// Lieblingssender: Name (frei gewählt) und Sendernummer. Gespeichert als „1|ARD,2|ZDF,“ (ältere Fassung: nur Nummern).
struct Favourite: Equatable {
    var name: String
    var number: String

    var isEmpty: Bool { number.isEmpty }

    init(name: String = "", number: String = "") {
        self.number = String(number.filter(\.isNumber).prefix(4))
        self.name = String(name.filter { $0 != "," && $0 != "|" }.trimmingCharacters(in: .whitespaces).prefix(20))
    }

    /// Immer genau drei Felder.
    static func list(from raw: String) -> [Favourite] {
        let list = raw.split(separator: ",", omittingEmptySubsequences: false).map { part -> Favourite in
            let bits = part.split(separator: "|", maxSplits: 1, omittingEmptySubsequences: false).map(String.init)
            return Favourite(name: bits.count > 1 ? bits[1] : "", number: bits.first ?? "")
        }
        return Array((list + [Favourite(), Favourite(), Favourite()]).prefix(3))
    }

    static func raw(_ list: [Favourite]) -> String {
        list.map { $0.isEmpty ? "" : "\($0.number)|\($0.name)" }.joined(separator: ",")
    }
}
