import SwiftUI
import PhotoCore

/// Einmalige Zustimmung, bevor das erste Foto zur Auswertung übertragen wird.
struct ConsentView: View {
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    let onAgree: () -> Void
    let onCancel: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Image(systemName: "lock.shield.fill").font(.system(size: 44)).foregroundStyle(theme.accent)
                        .padding(.top, 20)
                    Text(T("consent.title")).font(theme.font(.title2, weight: .bold))
                    Text(T("consent.body")).font(theme.font(.body))
                    VStack(alignment: .leading, spacing: 10) {
                        Label(T("consent.p1"), systemImage: "arrow.up.circle")
                        Label(T("consent.p2"), systemImage: "trash.circle")
                        Label(T("consent.p3"), systemImage: "iphone")
                        Label(T("consent.p4"), systemImage: "person.crop.circle.badge.xmark")
                    }
                    .font(theme.font(.subheadline))
                    Link(T("consent.more"), destination: core.config.legal.privacy)
                        .font(theme.font(.footnote, weight: .semibold))
                }
                .padding(.horizontal, 22)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 8) {
                    Button(T("consent.agree"), action: onAgree).buttonStyle(.primary)
                    Button(T("consent.cancel"), action: onCancel).buttonStyle(.secondary)
                }
                .padding(.horizontal, 22)
                .padding(.vertical, 10)
                .background(.bar)
            }
        }
        .interactiveDismissDisabled()
    }
}

/// Text zum Teilen: die vier Kisten eines Raums.
enum ExportText {
    @MainActor
    static func boxes(for space: Space) -> String {
        var lines = ["Leichtraum · \(space.name)", ""]
        for decision in Decision.allCases {
            let items = space.items.filter { $0.decision == decision }
            guard !items.isEmpty else { continue }
            lines.append("\(decision.title) (\(items.count))")
            for item in items { lines.append("\(item.isDone ? "☑" : "☐") \(item.name)") }
            lines.append("")
        }
        let open = space.items.filter { $0.decision == nil }
        if !open.isEmpty {
            lines.append(T("export.open", open.count))
            for item in open { lines.append("☐ \(item.name)") }
        }
        return lines.joined(separator: "\n")
    }
}
