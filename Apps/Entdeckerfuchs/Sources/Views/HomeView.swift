import SwiftUI
import SwiftData
import PhotoCore

/// Start: Der Fuchs steht auf seiner Wiese und nennt die Aufgabe des Tages. Vor ihm ist ein Platz frei, dorthin kommt der
/// Sticker, der sie erfüllt. Daneben die zwei neuesten Funde, darunter ein großer Knopf.
struct HomeView: View {
    @Environment(CoreServices.self) private var core
    @Query(sort: \Find.date, order: .reverse) private var finds: [Find]
    @State private var reader = ReadAloud()
    @State private var waiting: [URL] = []
    @State private var today = Date()
    @ScaledMetric(relativeTo: .title) private var taskSize: CGFloat = 30
    /// Mit einem Foto, das ohne Internet gewartet hat, sonst `nil`.
    let onDiscover: (URL?) -> Void
    let onParents: () -> Void

    private var mission: Mission { Mission.ofTheDay(today) }
    /// Der Sticker, der die Aufgabe von heute erfüllt hat.
    private var solution: Find? {
        finds.first { Calendar.current.isDate($0.date, inSameDayAs: today) && mission.isMet(by: $0) }
    }
    private var asleep: Bool { !core.purchases.hasAccess && DailyAllowance.left(now: today) == 0 }

    var body: some View {
        let solution = self.solution
        GeometryReader { proxy in
            VStack(spacing: 0) {
                PageHeader(onParents: onParents)
                content(solution, foxSize: min(205, max(130, proxy.size.height * 0.29)))
                    .fillsScreenOrScrolls()
            }
            .background {
                Meadow(horizon: proxy.size.height + proxy.safeAreaInsets.top - (waiting.isEmpty ? 208 : 276))
                    .ignoresSafeArea(edges: .top)
            }
        }
        .topBar(.meadowSky)
        .followsTheDay($today)
        .onAppear { waiting = PendingPhotos.all() }
        .onDisappear { reader.stop() }
    }

    private func content(_ solution: Find?, foxSize: CGFloat) -> some View {
        VStack(spacing: 16) {
            Spacer(minLength: 0)
            bubble(solution == nil ? mission.title : T("home.mission.done"))
            Spacer(minLength: 0)
            hill(solution, foxSize: foxSize)
            VStack(spacing: 12) {
                Button(T("home.go")) { onDiscover(nil) }
                    .buttonStyle(FoxButtonStyle(height: 68))
                if let first = waiting.first {
                    Button(T("home.waiting", waiting.count)) { onDiscover(first) }
                        .buttonStyle(SkyButtonStyle())
                }
            }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 20)
    }

    private func bubble(_ speech: String) -> some View {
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
                        .foregroundStyle(Color.foxAccentText)
                        .frame(height: 24)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(speech)
        .accessibilityHint(T("read.start"))
    }

    /// Der Fuchs, links und rechts die zwei neuesten Funde, vorn der Platz für heute.
    private func hill(_ solution: Find?, foxSize: CGFloat) -> some View {
        let others = finds.filter { $0.persistentModelID != solution?.persistentModelID }
        return ZStack(alignment: .bottom) {
            FoxView(size: foxSize, sleeping: asleep)
                .padding(.bottom, 78)
            HStack(alignment: .bottom, spacing: 0) {
                spot(others.first).offset(y: -34)
                Spacer(minLength: 0)
                if let solution { sticker(solution, size: 96) } else { EmptySlot(size: 104, color: .slotOnScene) }
                Spacer(minLength: 0)
                spot(others.dropFirst().first).offset(y: -48)
            }
        }
    }

    @ViewBuilder private func spot(_ find: Find?) -> some View {
        if let find { sticker(find, size: 92) } else { Color.clear.frame(width: 92, height: 92) }
    }

    private func sticker(_ find: Find, size: CGFloat) -> some View {
        FindSticker(find: find, size: size)
            .accessibilityElement()
            .accessibilityLabel(find.name)
    }
}
