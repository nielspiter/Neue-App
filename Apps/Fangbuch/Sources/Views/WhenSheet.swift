import SwiftUI
import PhotoCore

/// „Wann hast du den Fisch gefangen?“ Erscheint nur bei einem Foto aus der Mediathek ohne Aufnahmezeit. Ohne Antwort geht es nicht weiter,
/// denn der Tag entscheidet über die Schonzeit.
struct WhenSheet: View {
    @Environment(\.dismiss) private var dismiss
    let onDone: (CatchMoment) -> Void
    @State private var date = FangClock.now
    @State private var touched = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(T("when.title"))
                    .font(FangStyle.font(26, .semibold))
                    .accessibilityAddTraits(.isHeader)
                Text(T("when.why")).font(FangStyle.font(15)).foregroundStyle(FangStyle.sub)
                Button(T("when.now")) { finish(CatchMoment(date: FangClock.now, source: .justNow)) }
                    .buttonStyle(FangPrimaryButtonStyle())
                    .padding(.top, 4)
                DatePicker(T("detail.date"), selection: Binding(get: { date }, set: { date = $0; touched = true }), in: ...max(FangClock.now, date))
                    .localTime(WaterTime.calendar)
                    .font(FangStyle.font(17))
                    .tint(FangStyle.chartreuse)
                    .padding(.top, 8)
                Button(T("when.apply")) { finish(CatchMoment(date: date, source: .user)) }
                    .buttonStyle(FangOutlineButtonStyle())
                    .disabled(!touched)
                    .opacity(touched ? 1 : 0.5)
            }
            .fixedSize(horizontal: false, vertical: true)
            .foregroundStyle(FangStyle.ink)
            .padding(FangStyle.gutter)
            .padding(.top, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .fangBackground()
        .presentationDetents([.medium, .large])
        .interactiveDismissDisabled()
    }

    private func finish(_ moment: CatchMoment) {
        onDone(moment)
        dismiss()
    }
}
