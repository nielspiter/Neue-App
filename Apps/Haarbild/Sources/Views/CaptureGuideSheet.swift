import SwiftUI
import PhotoCore

/// Vor der Kamera: zeigt die Fotos vom letzten Mal als Vorlage und die Regeln für die gleiche Perspektive.
/// Nur so lassen sich Checks über Monate ehrlich vergleichen.
struct CaptureGuideSheet: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    let last: HairCheck?
    let onStart: () -> Void

    private var tooSoon: Bool { HairMath.isTooSoon(last: last?.date) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(spacing: 6) {
                        Text(last == nil ? T("guide.first.title") : T("guide.title"))
                            .font(theme.heading(.title2))
                            .multilineTextAlignment(.center)
                        Text(last == nil ? T("guide.first.sub") : T("guide.sub", last!.date.formatted(.dateTime.day().month(.wide))))
                            .font(theme.font(.subheadline))
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)

                    sequence

                    if tooSoon, let last {
                        Card {
                            Label {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(T("guide.soon.title")).font(theme.font(.subheadline, weight: .semibold))
                                    Text(T("guide.soon.d", HairMath.daysUntil(Calendar.current.date(byAdding: .day, value: 14, to: last.date) ?? .now)))
                                        .font(theme.font(.caption))
                                        .foregroundStyle(.secondary)
                                }
                            } icon: {
                                Image(systemName: "hourglass").foregroundStyle(theme.accentSecondary)
                            }
                        }
                    }

                    Card {
                        VStack(alignment: .leading, spacing: 12) {
                            Text(T("guide.rules")).font(theme.heading(.headline))
                            rule("sun.max.fill", T("guide.rule.light"))
                            rule("drop.degreesign.slash", T("guide.rule.dry"))
                            rule("ruler", T("guide.rule.distance"))
                            rule("line.diagonal", T("guide.rule.part"))
                            rule("person.2.fill", T("guide.rule.crown"))
                        }
                    }
                    Label(T("guide.private"), systemImage: "lock.fill")
                        .font(theme.font(.footnote))
                        .foregroundStyle(.secondary)
                }
                .padding(20)
            }
            .screenBackground()
            .safeAreaInset(edge: .bottom) {
                Button(action: onStart) {
                    Label(T("guide.start"), systemImage: "camera.fill")
                }
                .buttonStyle(.primary)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(.bar)
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { dismiss() }
                }
            }
        }
    }

    /// Drei Aufnahmen nacheinander; mit Vorlage vom letzten Mal, falls vorhanden.
    private var sequence: some View {
        HStack(alignment: .top, spacing: 10) {
            ForEach(HairZone.allCases) { zone in
                VStack(spacing: 6) {
                    ZStack(alignment: .topLeading) {
                        ZonePhoto(data: last?.zonePhoto(zone), cornerRadius: 14)
                            .frame(height: 128)
                            .frame(maxWidth: .infinity)
                        Text("\(zone.photoIndex + 1)")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(theme.onAccent)
                            .frame(width: 22, height: 22)
                            .background(theme.gradient, in: Circle())
                            .padding(6)
                    }
                    Text(zone.title).font(theme.font(.caption, weight: .semibold))
                    Text(zone == .hairline ? T("guide.required") : T("guide.optional"))
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }

    private func rule(_ icon: String, _ text: String) -> some View {
        Label {
            Text(text).font(theme.font(.subheadline))
        } icon: {
            Image(systemName: icon).foregroundStyle(theme.accent)
        }
    }
}
