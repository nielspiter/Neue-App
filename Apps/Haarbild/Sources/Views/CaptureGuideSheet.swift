import SwiftUI
import PhotoCore

/// Vor der Kamera: die Fotos vom letzten Mal als Vorlage und vier Regeln. Nur so lassen sich Checks ehrlich vergleichen.
struct CaptureGuideSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(CoreServices.self) private var core
    /// Letzter belastbarer Check: seine Fotos liegen gleich als Vorlage in der Kamera.
    let template: HairCheck?
    /// Letzter Check überhaupt, für den Hinweis „noch etwas früh“.
    let lastDate: Date?
    let now: Date
    let onStart: ([HairChange]) -> Void

    @State private var isWet = ScreenshotSupport.guideAnswer == "wet"
    @State private var changes: Set<HairChange> = ScreenshotSupport.guideAnswer == "cut" ? [.cut] : []

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                CloseButton { dismiss() }
            }
            .padding(.horizontal, Ink.margin)
            .padding(.top, 14)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text(template.map { T("guide.title", $0.date.dayMonth) } ?? T("guide.first.title")).headline()
                    Text(template == nil ? T("guide.first.sub") : T("guide.sub")).font(.body).foregroundStyle(Ink.muted)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 10)
                    sequence.padding(.top, 26)
                    if template != nil { SampleNote().padding(.horizontal, -Ink.margin) }
                    if HairMath.isTooSoon(last: lastDate, now: now) {
                        Text(T("guide.soon")).font(.body).foregroundStyle(Ink.text)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 24)
                    }
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(["light", "dry", "distance", "part"], id: \.self) { rule in
                            Hairline()
                            Text(T("guide.rule.\(rule)")).font(.body).foregroundStyle(Ink.text)
                                .fixedSize(horizontal: false, vertical: true)
                                .padding(.vertical, 13)
                        }
                        Hairline()
                    }
                    .padding(.top, 26)
                    questions.padding(.top, 30)
                    if !core.purchases.hasAccess {
                        Text(T("free.count", AppRecipe.freeUsed(core), core.gate.freeScans)).font(.body).foregroundStyle(Ink.text)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 18)
                    }
                    Text(T("guide.private", core.config.aiService.name)).font(.footnote).foregroundStyle(Ink.muted)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, core.purchases.hasAccess ? 18 : 6)
                }
                .padding(.horizontal, Ink.margin)
                .padding(.bottom, 24)
            }
            Button(T("guide.start")) { onStart(HairChange.allCases.filter(changes.contains)) }
                .buttonStyle(InkButton())
                .disabled(isWet)
                .padding(.horizontal, Ink.margin)
                .padding(.vertical, 12)
                .accessibilityIdentifier("guide.start")
        }
        .background(Ink.page.ignoresSafeArea())
    }

    /// Was einen Vergleich unehrlich machen würde, vorher gefragt. Beim ersten Mal zählt nur, ob das Haar trocken ist.
    private var questions: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(template == nil ? T("guide.ask.first") : T("guide.ask")).sectionTitle().padding(.bottom, 10)
            if template != nil {
                ForEach(HairChange.allCases) { change in
                    row(change.title, id: change.rawValue, isOn: changes.contains(change)) {
                        if changes.contains(change) { changes.remove(change) } else { changes.insert(change) }
                    }
                }
            }
            row(T("guide.wet"), id: "wet", isOn: isWet) { isWet.toggle() }
            Hairline()
            if isWet {
                Text(T("guide.wet.note")).font(.body.weight(.medium)).foregroundStyle(Ink.text).padding(.top, 14)
            } else if !changes.isEmpty {
                Text(T("guide.changed.note")).font(.body).foregroundStyle(Ink.text).padding(.top, 14)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func row(_ title: String, id: String, isOn: Bool, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tick()
            action()
        } label: {
            VStack(spacing: 0) {
                Hairline()
                HStack(spacing: 12) {
                    Text(title).font(.body).foregroundStyle(Ink.text)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 8)
                    Image(systemName: isOn ? "checkmark.circle.fill" : "circle").font(.title2)
                        .foregroundStyle(isOn ? Ink.text : Ink.quiet)
                        .accessibilityHidden(true)
                }
                .padding(.vertical, 11)
                .frame(minHeight: 51)
                .contentShape(Rectangle())
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
        .accessibilityIdentifier("guide.\(id)")
    }

    /// Drei Aufnahmen nacheinander, mit dem eigenen Foto vom letzten Mal, falls vorhanden.
    private var sequence: some View {
        HStack(alignment: .top, spacing: 8) {
            ForEach(HairZone.allCases) { zone in
                VStack(alignment: .leading, spacing: 3) {
                    ZonePhoto(image: template?.zoneImage(zone)).aspectRatio(3.0 / 4.0, contentMode: .fit)
                        .padding(.bottom, 5)
                    Text(zone.title).font(.subheadline.weight(.semibold)).foregroundStyle(Ink.text)
                    Text(zone == .hairline ? T("guide.required") : T("guide.optional")).font(.footnote).foregroundStyle(Ink.muted)
                }
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .combine)
            }
        }
    }
}
