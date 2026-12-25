import SwiftUI
import UIKit

private struct TodayKey: EnvironmentKey {
    static var defaultValue: Date { .now }
}

extension EnvironmentValues {
    /// Der laufende Tag. Wechselt er, während die App offen ist, zeichnen sich alle Fristen neu.
    var today: Date {
        get { self[TodayKey.self] }
        set { self[TodayKey.self] = newValue }
    }
}

/// Hält `today` aktuell: um Mitternacht, nach einer Zeitumstellung und bei jeder Rückkehr in die App.
struct DayWatcher: ViewModifier {
    @Environment(\.scenePhase) private var scenePhase
    @State private var today = Date.now

    func body(content: Content) -> some View {
        content
            .environment(\.today, today)
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in today = .now }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { today = .now }
            }
    }
}

/// Der Abriss unter dem Brief: weißes Papier, oben gelocht, mit dem Strich vom Satz darüber.
struct Stub<Content: View>: View {
    var isTorn = true
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 4) { content }
            .padding(.horizontal, 20)
            .padding(.top, isTorn ? 28 : 20)
            .padding(.bottom, 20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Palette.sheet, in: TornPaper(top: isTorn))
    }
}

/// Strich mit Punkt: führt vom markierten Satz über die Lochung zum Datum.
struct StubPointer: View {
    /// Wie weit der Strich in das Papier darüber reicht.
    var reach: CGFloat = 18

    var body: some View {
        VStack(spacing: 0) {
            Rectangle().frame(width: 1.5, height: reach + 18)
            Circle().frame(width: 6, height: 6)
        }
        .foregroundStyle(Palette.ink)
        .offset(x: 21, y: -reach)
        .accessibilityHidden(true)
    }
}

/// Text wie mit dem gelben Marker angestrichen.
struct MarkedText: View {
    let text: String

    private var marked: AttributedString {
        var result = AttributedString(text)
        result[AttributeScopes.SwiftUIAttributes.BackgroundColorAttribute.self] = Palette.markText
        return result
    }

    var body: some View {
        Text(marked)
            .font(.post(.title3))
            .lineSpacing(5)
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .readingDirection(of: text)
    }
}

/// Angedeuteter Brief für leere Seiten: ein paar Zeilen, eine davon angestrichen.
struct SketchLines: View {
    var scale: CGFloat = 1

    var body: some View {
        VStack(alignment: .leading, spacing: 11 * scale) {
            line(0.42)
            line(0.94)
            line(0.72, isMarked: true)
            line(0.86)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityHidden(true)
    }

    private func line(_ share: CGFloat, isMarked: Bool = false) -> some View {
        Rectangle()
            .fill(isMarked ? Palette.markText : Palette.line.opacity(0.7))
            .frame(height: (isMarked ? 14 : 6) * scale)
            .scaleEffect(x: share, anchor: .leading)
    }
}

/// Blatt mit angedeutetem Brief, darunter der Abriss mit Text und Tasten.
struct SketchSheet<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        VStack(spacing: 1) {
            SketchLines()
                .padding(.horizontal, 20)
                .padding(.top, 24)
                .padding(.bottom, 30)
                .background(Palette.sheet, in: TornPaper(bottom: true))
            Stub { content }
                .overlay(alignment: .topLeading) { StubPointer() }
        }
    }
}

/// Bezahlseite: zwei Abrisse übereinander, wie sie nach zwei Briefen auf dem Tisch liegen.
struct SlipPair: View {
    var body: some View {
        ZStack {
            slip(T("hero.by", day(30)), T("deadline.kind.pay").sentenceStart).rotationEffect(.degrees(-5)).offset(x: -70, y: 8)
            slip(T("hero.on", day(4)), T("deadline.kind.appear").sentenceStart).rotationEffect(.degrees(4)).offset(x: 70, y: -4)
        }
        .frame(height: 168)
        .frame(maxWidth: .infinity)
        .dynamicTypeSize(.large)
        .accessibilityHidden(true)
    }

    private func day(_ offset: Int) -> String {
        (Calendar.current.date(byAdding: .day, value: offset, to: .now) ?? .now).dayMonthShort
    }

    private func slip(_ date: String, _ what: String) -> some View {
        VStack(spacing: 1) {
            SketchLines(scale: 0.8)
                .padding(EdgeInsets(top: 14, leading: 16, bottom: 16, trailing: 16))
                .background(Palette.sheet, in: TornPaper(bottom: true))
            VStack(alignment: .leading, spacing: 1) {
                Text(date).font(.post(fixed: 21)).foregroundStyle(Palette.ink).lineLimit(1).minimumScaleFactor(0.6)
                Text(what).font(.post(fixed: 13, strong: false)).foregroundStyle(Palette.soft).lineLimit(1).minimumScaleFactor(0.7)
            }
            .padding(EdgeInsets(top: 14, leading: 16, bottom: 12, trailing: 12))
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Palette.sheet, in: TornPaper(top: true))
        }
        .frame(width: 190)
        .compositingGroup()
        .shadow(color: .black.opacity(0.14), radius: 7, y: 3)
    }
}

/// Begrüßung: der erfundene Beispielbrief mit seinem Abriss, genau so, wie die App ihn später zeigt.
struct WelcomeLetter: View {
    /// Fristsatz im Beispielfoto (1320 × 1840, siehe beispielbrief.py): zwei Zeilen, leicht schräg.
    static let spot: QuoteSpot = {
        func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x / 1320, y: y / 1840) }
        return QuoteSpot(page: 0, quads: [
            .init(topLeft: point(262, 862), topRight: point(888, 874), bottomRight: point(887, 908), bottomLeft: point(261, 896)),
            .init(topLeft: point(116, 899), topRight: point(774, 911), bottomRight: point(773, 945), bottomLeft: point(115, 933))
        ])
    }()

    private static let photo = Bundle.main.url(forResource: "demo-scan", withExtension: "jpg").flatMap { UIImage(contentsOfFile: $0.path) }

    /// Erfundener Brief vom 20. November 2026: angekommen am 24., ein Monat, also 24. Dezember.
    private var date: Date { Letters.parseDay("2026-12-24") ?? .now }
    private var amount: String { Letters.money(.init(label: "", value: 412, currency: "EUR")) }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            LetterHero(image: Self.photo, spot: Self.spot, dateText: T("hero.by", date.dayMonth), action: T("demo.pay", amount),
                       detail: "", isUrgent: false, isTorn: false, letterHeight: 190, onOpenPages: {})
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            Text(T("q.welcome.b4"))
                .font(.post(.footnote))
                .foregroundStyle(Palette.soft)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
