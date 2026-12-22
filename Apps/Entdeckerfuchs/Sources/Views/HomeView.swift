import SwiftUI
import SwiftData
import PhotoCore

/// Start: Der Fuchs nennt die Aufgabe des Tages, darunter ein großer Knopf und die letzten drei Sticker. Sonst nichts.
struct HomeView: View {
    @Environment(CoreServices.self) private var core
    @Query(sort: \Find.date, order: .reverse) private var finds: [Find]
    @State private var reader = ReadAloud()
    @State private var waiting: [URL] = []
    @ScaledMetric(relativeTo: .title) private var taskSize: CGFloat = 28
    /// Mit einem Foto, das ohne Internet gewartet hat, sonst `nil`.
    let onDiscover: (URL?) -> Void
    let onParents: () -> Void

    private var mission: Mission { Mission.ofTheDay() }
    private var missionDone: Bool { Mission.isDone(mission, finds: finds) }
    private var asleep: Bool { !core.purchases.hasAccess && DailyAllowance.left() == 0 }
    private var speech: String { missionDone ? T("home.mission.done") : mission.title }

    var body: some View {
        VStack(spacing: 0) {
            PageHeader(onParents: onParents)
            VStack(spacing: 24) {
                Spacer(minLength: 0)
                Button { reader.toggle([.init(speech)]) } label: {
                    FoxBubble {
                        VStack(spacing: 8) {
                            Text(speech)
                                .font(.system(size: taskSize, weight: .heavy, design: .rounded))
                                .foregroundStyle(Color.foxInk)
                                .multilineTextAlignment(.center)
                                .minimumScaleFactor(0.7)
                                .fixedSize(horizontal: false, vertical: true)
                            Image(systemName: reader.isSpeaking ? "stop.fill" : "speaker.wave.2.fill")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundStyle(Color.foxQuiet)
                                .frame(height: 24)
                        }
                    }
                }
                .buttonStyle(.plain)
                .accessibilityLabel(speech)
                .accessibilityHint(T("read.start"))
                FoxView(size: 170, sleeping: asleep)
                Spacer(minLength: 0)
                VStack(spacing: 12) {
                    Button(T("home.go")) { onDiscover(nil) }
                        .buttonStyle(FoxButtonStyle())
                    if let first = waiting.first {
                        Button(T("home.waiting", waiting.count)) { onDiscover(first) }
                            .buttonStyle(SkyButtonStyle())
                    }
                }
                recent
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 20)
            .fillsScreenOrScrolls()
        }
        .onAppear { waiting = PendingPhotos.all() }
        .onDisappear { reader.stop() }
    }

    /// Die letzten drei Sticker; freie Plätze gestrichelt, damit man sieht, wohin der nächste kommt.
    private var recent: some View {
        HStack(spacing: 0) {
            ForEach(0..<3, id: \.self) { index in
                Group {
                    if finds.indices.contains(index) {
                        FindSticker(find: finds[index], size: 88)
                            .accessibilityElement()
                            .accessibilityLabel(finds[index].name)
                    } else {
                        EmptySlot(size: 88)
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
    }
}
