import SwiftUI

/// „Schildertafel mit Haltesperre“ (Platz 1): wenige riesige Schilder für Eltern/Großeltern oder Kinder.
/// Oben rechts das Schloss: Festhalten (2 s) entsperrt das Ändern der Lieblingssender; alles andere bleibt aus dem Weg.
struct TafelView: View {
    @Environment(TVStore.self) private var store
    @Environment(AppNav.self) private var nav
    @AppStorage(Prefs.favouritesKey) private var favouritesRaw = ""
    @State private var unlocked = false
    @State private var holding = false
    @State private var askedHow = false
    @State private var editing: Int?
    @State private var draft = ""
    @State private var draftName = ""
    @Environment(\.dynamicTypeSize) private var size
    private var large: Bool { size.isAccessibilitySize }
    /// Schilder wachsen mit: Die Schrift ist immer größer als jeder Hinweis.
    private var signFont: CGFloat { large ? 30 : 22 }
    private var signHeight: CGFloat { large ? 120 : 96 }

    private var favourites: [Favourite] { Favourite.list(from: favouritesRaw) }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                HStack(spacing: 12) {
                    PageTitle(text: T("tab.tafel"))
                    lock
                }
                .frame(minHeight: 48)
                if let d = store.current { TVFrame(device: d) { nav.showCheck = true } }
                PageError()
                if unlocked {
                    Text(T("tafel.unlocked")).font(StyleFont.text(15)).foregroundStyle(Palette.sub)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                signs.opacity(store.reachable == false ? 0.35 : 1)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 16)
        }
        .alert(T("tafel.editTitle"), isPresented: Binding(get: { editing != nil }, set: { if !$0 { editing = nil } })) {
            TextField(T("tafel.editName"), text: $draftName)
            TextField(T("tafel.editNumber"), text: $draft).keyboardType(.numberPad)
            Button(T("common.save")) { save() }
            Button(T("common.cancel"), role: .cancel) { editing = nil }
        }
    }

    private var signs: some View {
        let pair = [T("tafel.prev"), T("tafel.next")]
        return VStack(spacing: 12) {
            sign(store.powerTitle, symbol: "power", danger: true) { store.press(.power) }
            HStack(spacing: 12) {
                sign(T("tafel.quieter"), symbol: "speaker.minus", repeats: true) { store.press(.volumeDown) }
                sign(T("tafel.louder"), symbol: "speaker.plus", repeats: true) { store.press(.volumeUp) }
            }
            // Bei sehr großer Schrift zwei Spalten statt drei.
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: large ? 2 : 3), spacing: 12) {
                ForEach(Array(favourites.enumerated()), id: \.offset) { i, f in
                    PultKey(height: signHeight, action: {
                        // Leeres Feld: gleich einrichten, da gibt es nichts zu schützen.
                        if unlocked || f.isEmpty { draft = f.number; draftName = f.name; editing = i } else { tune(f) }
                    }) { favouriteLabel(f) }
                }
            }
            HStack(spacing: 12) {
                let two = Self.needsTwoLines(pair, size: signFont, width: (UIScreen.main.bounds.width - 44) / 2 - 20)
                sign(pair[0], symbol: "chevron.down", twoLines: two, repeats: true) { store.press(.channelDown) }
                sign(pair[1], symbol: "chevron.up", twoLines: two, repeats: true) { store.press(.channelUp) }
            }
        }
    }

    /// Bricht eines der Wörter um, bekommen beide zwei Zeilen: Sonst stünden die Pfeile nebeneinander verschieden hoch.
    static func needsTwoLines(_ words: [String], size: CGFloat, width: CGFloat) -> Bool {
        let font = UIFont.systemFont(ofSize: size, weight: .semibold)
        return words.contains { ($0 as NSString).size(withAttributes: [.font: font]).width > width }
    }

    /// Schloss: Festhalten entsperrt; antippen sperrt wieder, und gesperrt sagt ein Tipp, wie es geht.
    private var lock: some View {
        HStack(spacing: 6) {
            Image(systemName: unlocked ? "lock.open.fill" : "lock.fill").font(.system(size: 15, weight: .semibold))
            Text(T(unlocked ? "tafel.lock.open" : (holding || askedHow ? "tafel.lock.how" : "tafel.lock.closed")))
                .font(StyleFont.button(15)).lineLimit(1).minimumScaleFactor(0.7)
        }
        .foregroundStyle(Palette.ink)
        .padding(.horizontal, 14)
        .frame(minHeight: 44)
        .background(Palette.card, in: Capsule())
        .overlay(Capsule().stroke(unlocked ? Palette.accent : Palette.hair, lineWidth: unlocked ? 2 : 1))
        .contentShape(Capsule())
        .fixedSize(horizontal: true, vertical: false)
        .onLongPressGesture(minimumDuration: 2, pressing: { holding = $0 }) {
            guard !unlocked else { return }
            unlocked = true
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
        .onTapGesture {
            if unlocked { unlocked = false } else {
                askedHow = true
                Task { try? await Task.sleep(for: .seconds(2)); askedHow = false }
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { unlocked.toggle() }
        .accessibilityHint(T("tafel.toggleLock"))
    }

    private func sign(_ title: String, symbol: String, danger: Bool = false, twoLines: Bool = false, repeats: Bool = false,
                      action: @escaping () -> Void) -> some View {
        PultKey(height: signHeight, action: action, repeats: repeats) {
            VStack(spacing: 6) {
                Image(systemName: symbol).font(.system(size: 30, weight: .semibold))
                    .frame(height: 34)
                    .foregroundStyle(danger ? Palette.power : Palette.ink)
                Text(title).font(.system(size: signFont, weight: .semibold))
                    .lineLimit(2, reservesSpace: twoLines).minimumScaleFactor(0.6).multilineTextAlignment(.center)
            }
            .padding(.vertical, 8)
        }
    }

    /// Sender eintippen: Ziffern nacheinander, dann OK.
    private func tune(_ f: Favourite) {
        let name = f.name.isEmpty ? f.number : f.name
        Task { @MainActor in
            for ch in f.number { if let n = Int(String(ch)) { store.press(.digit(n), saying: name); try? await Task.sleep(for: .milliseconds(250)) } }
            store.press(.ok, saying: name)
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
                Text(T("tafel.choose")).font(.system(size: large ? 24 : 15, weight: .semibold)).lineLimit(2).minimumScaleFactor(0.6).multilineTextAlignment(.center)
            }
        } else if f.name.isEmpty {
            Text(f.number).font(StyleFont.keyNumber(34)).lineLimit(1).minimumScaleFactor(0.5)
        } else {
            VStack(spacing: 4) {
                Text(f.name).font(.system(size: signFont, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.6)
                Text(f.number).font(StyleFont.keyNumber(large ? 20 : 15)).foregroundStyle(Palette.sub)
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
