import SwiftUI
import PhotoCore

/// Paket Körperumbau: Karte im Fortschritt, direkt unter dem Gewicht. Sagt sachlich, dass das Ziel das Gewicht hält und
/// Maße und Fotos zeigen, ob sich etwas verändert; führt zu „Körper“ (Maße, Fotos). Keine Zahl, kein Versprechen.
/// Nur bei Körperumbau ohne Schutzfall (`RecompGoal.isActive`).
struct RecompProgressCard: View {
    var body: some View {
        Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 12) {
                Label(T("recomp.progress.title"), systemImage: "ruler")
                    .font(GPText.section.font)
                Text(T("recomp.fact")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                NavigationLink(value: ProgressArea.body) {
                    HStack {
                        Text(T("recomp.progress.open")).font(GPText.section.font)
                        Spacer(minLength: 8)
                        Image(systemName: "chevron.right").font(.caption.weight(.semibold)).foregroundStyle(.tertiary)
                    }
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
