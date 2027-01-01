import SwiftUI
import SwiftData
import PhotoCore

/// Nach dem Löschen steht „Rückgängig“ da. Das Angebot bleibt, bis es jemand nutzt, schließt oder den Reiter wechselt; es läuft nicht
/// von selbst ab. Nur im Arbeitsspeicher.
@MainActor
@Observable
final class UndoCenter {
    struct Offer: Identifiable {
        let id = UUID()
        let restore: @MainActor () -> Bool
    }

    private(set) var offer: Offer?
    /// „Alles löschen“ meldet sich hiermit.
    nonisolated static let erased = Notification.Name("bauch.erased")

    func propose(_ restore: @escaping @MainActor () -> Bool) { offer = Offer(restore: restore) }

    /// Klappt das Zurückholen nicht, bleibt das Angebot stehen.
    func undo() {
        guard let current = offer else { return }
        if current.restore() { clear() }
    }

    func clear() { offer = nil }
}

/// Was sich nach dem Löschen wieder genau so anlegen lässt.
protocol Restorable: PersistentModel {
    func copy() -> Self
}

extension ModelContext {
    /// Löscht und bietet „Rückgängig“ an. `false`, wenn das Sichern nicht geklappt hat; dann ist noch alles da.
    /// `restored`: was nach dem Zurückholen noch zu tun ist (Mitteilungen neu planen).
    @MainActor
    @discardableResult
    func remove<Model: Restorable>(_ items: [Model], undo: UndoCenter?, restored: @escaping @MainActor ([Model]) -> Void = { _ in }) -> Bool {
        // Vor dem Löschen abschreiben: Danach lassen sich die Einträge nicht mehr lesen.
        // Ein zweiter Tipp auf denselben Papierkorb trifft einen schon gelöschten Eintrag: Den darf niemand mehr lesen.
        let present = items.filter { !$0.isDeleted && $0.modelContext != nil }
        let kept = present.map { $0.copy() }
        for item in present { delete(item) }
        guard keep() else { return false }
        guard !kept.isEmpty else { return true }
        undo?.propose {
            let again = kept.map { $0.copy() }
            for item in again { self.insert(item) }
            guard self.keep() else { return false }
            restored(again)
            return true
        }
        return true
    }
}

extension FoodCheck: Restorable {
    func copy() -> FoodCheck { FoodCheck(copying: self) }
}

extension CaffeineEntry: Restorable {
    func copy() -> CaffeineEntry {
        let copy = CaffeineEntry(date: date, mg: mg, kind: kindRaw)
        copy.id = id
        return copy
    }
}

extension KickSession: Restorable {
    func copy() -> KickSession {
        let copy = KickSession(start: start, end: end, count: count, manual: manual)
        copy.id = id
        copy.last = last
        return copy
    }
}

extension Contraction: Restorable {
    func copy() -> Contraction {
        let copy = Contraction(start: start, end: end)
        copy.id = id
        return copy
    }
}

extension HealthValue: Restorable {
    func copy() -> HealthValue {
        let copy = HealthValue(date: date, kind: kind, value: value, value2: value2, unit: unit)
        copy.id = id
        copy.kindRaw = kindRaw
        return copy
    }
}

extension SymptomLog: Restorable {
    func copy() -> SymptomLog {
        let copy = SymptomLog(date: date, symptoms: symptoms, mood: mood, note: note)
        copy.id = id
        copy.symptomsRaw = symptomsRaw
        return copy
    }
}

extension Appointment: Restorable {
    func copy() -> Appointment {
        let copy = Appointment(date: date, kind: kindRaw, note: note, remind: remind)
        copy.id = id
        return copy
    }
}

extension ListItem: Restorable {
    func copy() -> ListItem {
        let copy = ListItem(list: list, key: key, custom: custom, done: done, order: order)
        copy.id = id
        return copy
    }
}

extension BumpPhoto: Restorable {
    func copy() -> BumpPhoto {
        let copy = BumpPhoto(date: date, week: week, photo: photo)
        copy.id = id
        return copy
    }
}

/// Hält das Angebot für alle Seiten darunter und zeigt die Zeile über der Menüleiste.
struct UndoHost: ViewModifier {
    /// Abstand nach unten: Höhe der Menüleiste.
    let lift: CGFloat
    let tab: String
    @State private var undo = UndoCenter()

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .bottom) {
                if undo.offer != nil { UndoBar(undo: undo).padding(.bottom, lift) }
            }
            .environment(undo)
            .task {
                // Nur für Bildschirmfotos (`-shotUndo YES`).
                guard UserDefaults.standard.bool(forKey: "shotUndo") else { return }
                try? await Task.sleep(for: .milliseconds(600))
                undo.propose { true }
            }
            .onChange(of: tab) { _, _ in undo.clear() }
            // Nach „Alles löschen“ darf nichts mehr zurückkommen (nach dem Ende der Begleitung gibt es keine Reiter).
            .onReceive(NotificationCenter.default.publisher(for: UndoCenter.erased)) { _ in undo.clear() }
    }
}

private struct UndoBar: View {
    let undo: UndoCenter

    var body: some View {
        HStack(spacing: 8) {
            Text(T("undo.deleted")).font(Pass.body(17)).foregroundStyle(Pass.ink)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 4)
            Button(T("undo.action")) {
                Haptics.tick()
                undo.undo()
            }
            .buttonStyle(PassLinkStyle())
            Button { undo.clear() } label: {
                Image(systemName: "xmark").font(.system(size: 15, weight: .semibold)).foregroundStyle(Pass.mute)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("common.close"))
        }
        .padding(.leading, 16).padding(.trailing, 6).padding(.vertical, 4)
        .background(Pass.field, in: RoundedRectangle(cornerRadius: Pass.corner, style: .continuous))
        .padding(.horizontal, 12)
        .onAppear { AccessibilityNotification.Announcement(T("undo.deleted") + ". " + T("undo.action")).post() }
    }
}
