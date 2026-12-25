import SwiftUI
import PhotoCore

/// Der Moment der Zusage: Oben das Ortsbild, in dem jetzt auch das zweite Ding gefüllt ist, darauf die zwei Kreise, die einmal
/// zusammenrücken. Darunter, mit wem, was und wann, ein Satz zur Sicherheit beim ersten Treffen und der Weg ins Gespräch. Mit „Bewegung
/// reduzieren“ steht alles gleich da.
struct AgreedView: View {
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    let meetingID: UUID
    @State private var together = false

    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        Group {
            if let meeting = dating.meetings.first(where: { $0.id == meetingID }) {
                if big { large(meeting) } else { regular(meeting) }
            } else {
                VStack(spacing: 0) {
                    SheetTop { nav.agreed = nil }
                    Spacer(minLength: 0)
                }
            }
        }
        .paperBackground()
        .task {
            // Erst wenn die Seite steht, sonst sieht man die Bewegung nicht.
            if !reduceMotion { try? await Task.sleep(nanoseconds: 450_000_000) }
            withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.5)) { together = true }
            Haptics.success()
        }
    }

    private var state: PlanState { together || reduceMotion ? .agreed : .applied }

    private func partner(_ meeting: Meeting) -> Person? { dating.person(meeting.partnerID) }

    private func regular(_ meeting: Meeting) -> some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    BleedPicture(motif: .of(dating.plan(meeting.planID)?.what ?? ""), light: .of(meeting.start),
                                 left: partner(meeting).map(Seat.person) ?? .nobody, right: .me, state: state, crop: .tall,
                                 // Auf kleinen Geräten flacher, damit der Name ohne Blättern dasteht.
                                 height: min(386, Typo.screenHeight * 0.45), circle: 170, full: state == .agreed, spoken: false)
                    text(meeting).padding(.horizontal, Palette.margin).padding(.top, 20)
                }
                .padding(.bottom, 18)
            }
            .scrollForScreenshots()
            .ignoresSafeArea(.container, edges: .top)
            .modifier(ReadableStatusBar(light: .of(meeting.start)))
            BottomArea(line: false) { foot(meeting) }
        }
        .overlay(alignment: .topTrailing) {
            RoundButton(symbol: "xmark", label: C("common.close"), onPicture: true) {
                Haptics.tap()
                nav.agreed = nil
            }
            .padding(.trailing, Palette.margin)
            .padding(.top, 6)
        }
    }

    private func large(_ meeting: Meeting) -> some View {
        VStack(spacing: 0) {
            SheetTop { nav.agreed = nil }
            FootPage {
                DuoCircles(left: partner(meeting).map(Seat.person) ?? .nobody, right: .me, state: state, size: 128, spoken: false)
                    .padding(.vertical, 14)
                text(meeting)
            } foot: {
                foot(meeting)
            }
        }
    }

    private func text(_ meeting: Meeting) -> some View {
        let plan = dating.plan(meeting.planID)
        let what = plan.map { PlanText.title($0.what) }
        return VStack(alignment: .leading, spacing: 0) {
            Txt(MeetingText.title(meeting, name: partner(meeting)?.firstName ?? "", now: nav.now), .hero)
                .accessibilityAddTraits(.isHeader)
            if big {
                // Jede Angabe für sich: So steht nie ein „·“ allein am Ende einer Zeile.
                if let what { Txt(what, .lead).padding(.top, 10) }
                Txt(meeting.start.timeText, .lead).padding(.top, 4)
                if let plan {
                    Txt(plan.district, .note, Palette.sub).padding(.top, 8)
                    Txt(Durations.text(plan.durationMinutes), .note, Palette.sub).padding(.top, 2)
                }
            } else {
                Txt([what, meeting.start.timeText].compactMap { $0 }.joined(separator: ", "), .lead).padding(.top, 5)
                if let plan { Txt(plan.district + " · " + Durations.text(plan.durationMinutes), .note, Palette.sub).padding(.top, 2) }
            }
            Txt(T("safety.first"), .note).padding(.top, big ? 20 : 13)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private func foot(_ meeting: Meeting) -> some View {
        let other = partner(meeting)
        Pill(T("chat.write", other?.firstName ?? "")) { nav.write(to: meeting.id) }
            .accessibilityIdentifier("agreedWrite")
        Pill(T("apply.toMeeting"), big ? .second : .plain, height: 44) { nav.showMeeting(meeting.id) }
            .accessibilityIdentifier("agreedToMeeting")
        if other?.isSample == true { FootLine(text: T("sample.meeting"), centered: !big) }
    }
}
