import SwiftUI

/// „Schildertafel mit Haltesperre“ (Platz 1): wenige riesige Schilder für Eltern/Großeltern oder Kinder.
/// Oben ein Sperrband: Festhalten (2 s) entsperrt das Ändern der Lieblingssender; alles andere bleibt aus dem Weg.
struct TafelView: View {
    @Environment(TVStore.self) private var store
    @Environment(AppNav.self) private var nav
    @AppStorage(Prefs.favouritesKey) private var favouritesRaw = "1,2,3"
    @State private var unlocked = false
    @State private var holding = false
    @State private var editing: Int?
    @State private var draft = ""

    private var favourites: [String] {
        let list = favouritesRaw.split(separator: ",").map(String.init)
        return Array((list + ["1", "2", "3"]).prefix(3))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                PageTitle(text: T("tab.tafel"))
                lockBand
                if let e = store.lastError { ErrorBar(error: e) { nav.showCheck = true } }
                sign(T("tafel.power"), symbol: "power", danger: true) { store.press(.power) }
                HStack(spacing: 12) {
                    sign(T("tafel.quieter"), symbol: "speaker.minus", repeats: true) { store.press(.volumeDown) }
                    sign(T("tafel.louder"), symbol: "speaker.plus", repeats: true) { store.press(.volumeUp) }
                }
                FieldTitle(text: T("tafel.favourites"))
                HStack(spacing: 12) {
                    ForEach(Array(favourites.enumerated()), id: \.offset) { i, ch in
                        PultKey(ch, height: 110) {
                            if unlocked { editing = i; draft = ch } else { tune(ch) }
                        }
                        .font(StyleFont.number(34))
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
            TextField("12", text: $draft).keyboardType(.numberPad)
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
        PultKey(danger: danger, height: 96, action: action, repeats: repeats) {
            VStack(spacing: 6) {
                Image(systemName: symbol).font(.system(size: 30, weight: .semibold))
                Text(title).font(StyleFont.label(22))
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
        let clean = draft.filter(\.isNumber)
        if !clean.isEmpty { list[i] = String(clean.prefix(4)) }
        favouritesRaw = list.joined(separator: ",")
        editing = nil
    }
}
