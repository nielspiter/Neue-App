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
    let onStart: () -> Void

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
            Button(T("guide.start"), action: onStart)
                .buttonStyle(InkButton())
                .padding(.horizontal, Ink.margin)
                .padding(.vertical, 12)
                .accessibilityIdentifier("guide.start")
        }
        .background(Ink.page.ignoresSafeArea())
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
