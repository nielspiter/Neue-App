import SwiftUI
import PhotoCore

/// Kurze Seite nach dem Fragebogen: die noch freie Woche und der schnellste Weg zum ersten Rezept.
struct ReadyView: View {
    let onContinue: () -> Void
    @State private var tapped = false
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Weg passend zur Antwort „Woher kommen Ihre Rezepte?“.
    private var fast: String {
        switch Prefs.source {
        case "books": return T("ready.fast.books")
        case "head": return T("ready.fast.head")
        case "social": return T("ready.fast.social")
        default: return T("ready.fast.text")
        }
    }

    private var week: [WochenZeile.Day] {
        Week.days(from: Week.start(of: CoreClock.now)).map { day in
            WochenZeile.Day(id: day, isToday: Calendar.current.isDate(day, inSameDayAs: CoreClock.now))
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                WochenZeile(days: week)
                    .accessibilityHidden(true)
                Text(T("ready.week"))
                    .font(Typo.small())
                    .foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 12)
                FittedTitle(T("ready.title"))
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 44)
                Text(T("ready.sub"))
                    .font(Typo.body())
                    .foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
                Hairline(color: Palette.line2)
                    .padding(.top, 32)
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("ready.fast.title"))
                        .font(Typo.rowTitle())
                        .foregroundStyle(Palette.ink)
                    Text(fast)
                        .font(Typo.body())
                        .foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, 20)
                .accessibilityElement(children: .combine)
            }
            .padding(.horizontal, 20)
            .padding(.top, typeSize.isAccessibilitySize ? 24 : 72)
            .padding(.bottom, 24)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom) {
            Button {
                guard !tapped else { return }
                tapped = true
                Haptics.tap()
                onContinue()
            } label: {
                Text(T("ready.continue"))
            }
            .buttonStyle(FilledButtonStyle())
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .softFooter()
        }
        .clearStatusBar()
        .screenBg()
    }
}
