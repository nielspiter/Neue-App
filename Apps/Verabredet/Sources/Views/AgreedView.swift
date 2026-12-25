import SwiftUI
import PhotoCore

/// Der Moment der Zusage: Die zwei Kreise rücken einmal groß zusammen und der rechte füllt sich. Darunter, mit wem und wann, und ein
/// Knopf zum Treffen. Mit „Bewegung reduzieren“ stehen die Kreise gleich beieinander.
struct AgreedView: View {
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let meetingID: UUID
    @State private var together = false

    var body: some View {
        VStack(spacing: 0) {
            SheetTop { nav.agreed = nil }
            if let meeting = dating.meetings.first(where: { $0.id == meetingID }) {
                FootPage { content(meeting) } foot: {
                    Pill(T("apply.toMeeting")) {
                        nav.weekPath = []
                        nav.meetPath = []
                        nav.shownMeeting = meeting.id
                        nav.tab = .meetings
                        nav.agreed = nil
                    }
                    .accessibilityIdentifier("agreedToMeeting")
                }
            } else {
                Spacer(minLength: 0)
            }
        }
        .paperBackground()
        .task {
            // Erst wenn die Seite steht, sonst sieht man die Bewegung nicht.
            if !reduceMotion { try? await Task.sleep(nanoseconds: 450_000_000) }
            together = true
            Haptics.success()
        }
    }

    @ViewBuilder
    private func content(_ meeting: Meeting) -> some View {
        let partner = dating.person(meeting.partnerID)
        let plan = dating.plan(meeting.planID)
        let other: Seat = partner.map(Seat.person) ?? .nobody
        let seats: (left: Seat, right: Seat) = plan.map { dating.seats(for: $0) } ?? (left: other, right: .me)
        let when = PlanText.day(meeting.start, now: nav.now) + ", " + meeting.start.timeText
        DuoCircles(left: seats.left, right: seats.right, state: together || reduceMotion ? .agreed : .applied, size: 156, spoken: false)
            // Feste Breite: Der linke Kreis bleibt stehen, der rechte rückt heran.
            .frame(width: DuoCircles.width(156, state: .free), alignment: .leading)
            .padding(.top, 44)
            .padding(.bottom, 36)
        Txt(T("circles.agreed"), .heading, Palette.accent)
        Txt(MeetingText.title(meeting, name: partner?.firstName ?? "", now: nav.now), .first)
            .accessibilityAddTraits(.isHeader)
            .padding(.top, 4)
        Txt([plan.map { PlanText.title($0.what) }, when].compactMap { $0 }.joined(separator: " · ")).padding(.top, 10)
        Txt(T("circles.agreed.body"), .note, Palette.sub).padding(.top, 6)
        if partner?.isSample == true { Mark(text: T("sample.meeting")).padding(.top, 14) }
    }
}
