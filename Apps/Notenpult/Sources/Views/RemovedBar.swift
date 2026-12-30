import SwiftUI
import UIKit

/// Was sich nach dem Löschen noch zurückholen lässt.
enum Removed: Equatable {
    case session(PracticeSession)
    case take(Take)

    var text: String {
        switch self {
        case .session: return T("undo.entry")
        case .take: return T("undo.take")
        }
    }
}

/// „Eintrag gelöscht“ und „Rückgängig“. Läuft nicht von selbst ab; das Kreuz nimmt es weg.
struct RemovedBar: View {
    @Environment(PieceStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let text = store.removed?.text ?? ""
        let row = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 12))
        HStack(spacing: 12) {
            row {
                Text(text).stil(.body)
                Button(T("undo.action")) { store.undoRemove() }
                    .buttonStyle(PultLinkStyle(weight: .medium))
                    .accessibilityIdentifier("undo")
            }
            Spacer(minLength: 0)
            Button { store.forgetRemoved() } label: {
                Image(systemName: "xmark").font(.system(size: 14, weight: .medium)).foregroundStyle(Stil.muted)
                    .frame(width: 44, height: 44, alignment: .trailing)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("common.close"))
        }
        .frame(minHeight: 52)
        .onAppear { UIAccessibility.post(notification: .announcement, argument: text + ". " + T("undo.action")) }
    }
}

/// Der letzte Stand ließ sich nicht sichern. Er ist noch da, solange die App offen ist; die Zeile bleibt, bis es klappt.
struct SaveBar: View {
    @Environment(PieceStore.self) private var store

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("save.failed")).stil(.body)
            Button(T("pay.retry")) { store.save() }.buttonStyle(PultLinkStyle(weight: .medium)).accessibilityIdentifier("saveAgain")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 10)
        .onAppear { UIAccessibility.post(notification: .announcement, argument: T("save.failed")) }
    }
}
