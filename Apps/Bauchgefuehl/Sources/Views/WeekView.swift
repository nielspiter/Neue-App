import SwiftUI
import PhotoCore

/// Die Woche, erreichbar vom Bauch auf „Heute“. Die Bauchlinie ist der Regler: ziehen oder die Pfeile antippen,
/// dann wächst der Bauch stufenlos mit und darunter steht die gewählte Woche.
struct WeekView: View {
    @AppStorage(Pregnancy.dueDayKey) private var dueDay = ""
    @Environment(DayClock.self) private var day
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var selected: Int?
    /// Woche unter dem Finger, stufenlos.
    @State private var dragged: Double?
    @State private var editsDue = false
    @State private var showsSources = false
    /// Platz unter dem Bild für Überschrift und Warnung; wächst mit der Schrift.
    @ScaledMetric(relativeTo: .body) private var textRoom: CGFloat = 270

    /// - Parameter start: Woche, mit der die Seite beginnt; ohne Angabe die von heute.
    init(start: Int? = nil) { _selected = State(initialValue: start) }

    private var progress: (week: Int, day: Int)? {
        CalendarDay.date(dueDay).map { date in
            let found = Pregnancy.progress(due: date, now: day.now)
            return (week: found.week, day: found.day)
        }
    }

    /// Ohne Termin beginnt die Seite vorn; keine Woche gilt dann als „jetzt“.
    private var shown: Int {
        if let dragged { return Self.clamped(Int(dragged.rounded())) }
        return selected ?? Self.clamped(progress?.week ?? WeekInfo.first)
    }

    private var isCurrent: Bool { shown == progress?.week }
    private var info: WeekInfo { WeekInfo.info(for: shown) }

    private var girth: CGFloat {
        if let dragged { return Growing.share(week: dragged) }
        if isCurrent, let progress { return Growing.share(week: progress.week, day: progress.day) }
        return Growing.share(week: Double(shown))
    }

    static func clamped(_ week: Int) -> Int { min(max(week, WeekInfo.first), WeekInfo.last) }

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if typeSize.isAccessibilitySize {
                        largeHeader(top: proxy.safeAreaInsets.top - Pass.bar)
                    } else {
                        picture(width: proxy.size.width, top: proxy.safeAreaInsets.top - Pass.bar,
                                visible: proxy.size.height + proxy.safeAreaInsets.top)
                    }
                    texts.padding(.horizontal, Pass.side).padding(.top, 14).padding(.bottom, 32)
                }
            }
            .scrollIndicators(.hidden)
            .clearTop()
            .ignoresSafeArea(edges: .top)
        }
        .background(Pass.background.ignoresSafeArea())
        .navigationTitle(T("week.title", shown))
        .plainBar()
        .onChange(of: dueDay) { _, _ in selected = nil }
        .sheet(isPresented: $editsDue) { DueDateSheet() }
    }

    // MARK: Bild

    /// Das Bild gibt nach, damit die Warnung darunter ganz über der Tableiste steht.
    private func picture(width: CGFloat, top: CGFloat, visible: CGFloat) -> some View {
        let lift: CGFloat = top - 59
        let height: CGFloat = min(474 + lift, max(visible - textRoom, 300))
        // Bis 106: Unten laufen alle Linien wieder in der Kontur zusammen, statt am Bildrand abzubrechen.
        let unit: CGFloat = (height - 92 - lift) / 106
        let unitX: CGFloat = 3.82 * width / 393
        let apexY: CGFloat = 92 + lift + (62 + 3 * girth) * unit
        let line = BellyLine(girth: girth, apexY: apexY, unit: unit, unitX: unitX)
        return ZStack(alignment: .topLeading) {
            ZStack(alignment: .topLeading) {
                otherWeeks([32, 40], apexY: apexY, unit: unit, unitX: unitX, color: Pass.bellyOutline)
                BellyPicture(girth: girth, apexY: apexY, unit: unit, unitX: unitX)
                otherWeeks([8, 16], apexY: apexY, unit: unit, unitX: unitX, color: Color.white.opacity(0.35)).clipShape(line)
                // Mehr Abstand als auf „Heute“: An der Linie sitzt hier der Regler.
                FruitInBelly(key: info.sizeKey, line: line, gap: 61 / unit)
            }
            .contentShape(Rectangle())
            .gesture(drag(perWeek: 44 / 36 * unitX))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("week.title", shown))
            .accessibilityValue(info.headline)
            .accessibilityAdjustableAction { direction in
                switch direction {
                case .increment: move(1)
                case .decrement: move(-1)
                @unknown default: break
                }
            }
            title.padding(.leading, width * 150 / 393).padding(.trailing, 12).padding(.top, top + 1)
                .allowsHitTesting(false)
            Text(T("week.title", 40)).font(Pass.caption).foregroundStyle(Pass.mute)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                .padding(.trailing, 12).padding(.bottom, 14)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            regulator.position(x: min(line.apex.x, width - 62), y: apexY)
        }
        .frame(width: width, height: height)
        .clipped()
        .animation(dragged == nil && !reduceMotion ? .spring(response: 0.35, dampingFraction: 0.9) : nil, value: girth)
    }

    private func otherWeeks(_ weeks: [Int], apexY: CGFloat, unit: CGFloat, unitX: CGFloat, color: Color) -> some View {
        ZStack(alignment: .topLeading) {
            ForEach(weeks, id: \.self) { week in
                let share = Growing.share(week: Double(week))
                BellyLine(girth: share, apexY: apexY + 3 * (share - girth) * unit, unit: unit, unitX: unitX, isFilled: false, contour: girth)
                    .stroke(color, lineWidth: 1.8)
            }
        }
    }

    private var title: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("week.title", shown)).font(Pass.head(35, relativeTo: .largeTitle)).foregroundStyle(Pass.ink)
                .lineLimit(1).minimumScaleFactor(0.6)
            Text(caption).font(Pass.body(15, relativeTo: .subheadline)).foregroundStyle(Pass.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    /// Heute: „23+4: 23 Wochen sind voll, die 24. läuft.“ Beim Blättern reicht das Drittel.
    private var caption: String {
        guard isCurrent, let progress else { return T("home.trimester.short", Pregnancy.trimester(week: shown)) }
        return T("week.explain", "\(shown)+\(progress.day)", shown, shown + 1)
    }

    private var regulator: some View {
        HStack(spacing: 0) {
            arrow("chevron.left", step: -1, label: "week.previous")
            Text(verbatim: "\(shown)").font(.system(size: 18, weight: .semibold)).monospacedDigit().frame(width: 26)
            arrow("chevron.right", step: 1, label: "week.next")
        }
        .foregroundStyle(Pass.onButton)
        .background(Pass.button, in: Capsule())
        .background { Capsule().fill(Pass.background).padding(-4) }
    }

    private func arrow(_ symbol: String, step: Int, label: String) -> some View {
        let target = shown + step
        let isPossible = target >= WeekInfo.first && target <= WeekInfo.last
        return Button { move(step) } label: {
            Image(systemName: symbol).font(.system(size: 14, weight: .bold)).frame(width: 44, height: 46).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .opacity(isPossible ? 1 : 0.35)
        .disabled(!isPossible)
        .accessibilityLabel(T(label))
    }

    private func move(_ step: Int) {
        Haptics.tick()
        selected = Self.clamped(shown + step)
    }

    private func drag(perWeek: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 12)
            .onChanged { value in
                // Senkrecht heißt rollen, nicht ziehen.
                guard dragged != nil || abs(value.translation.width) > abs(value.translation.height) else { return }
                let before = shown
                let start: Double = Double(selected ?? Self.clamped(progress?.week ?? WeekInfo.first))
                let moved: Double = start + Double(value.translation.width / perWeek)
                dragged = min(max(moved, Double(WeekInfo.first)), Double(WeekInfo.last))
                if shown != before { Haptics.tick() }
            }
            .onEnded { _ in
                guard dragged != nil else { return }
                let week = shown
                selected = week
                dragged = nil
            }
    }

    /// Größte Schriften: Titel über die ganze Breite, Pfeile groß darunter, der Bauch als Bild daneben.
    private func largeHeader(top: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            title
            HStack(spacing: 12) {
                Button { move(-1) } label: { Image(systemName: "chevron.left") }.disabled(shown <= WeekInfo.first)
                    .accessibilityLabel(T("week.previous"))
                Button { move(1) } label: { Image(systemName: "chevron.right") }.disabled(shown >= WeekInfo.last)
                    .accessibilityLabel(T("week.next"))
            }
            .buttonStyle(PassOutlineStyle())
        }
        .padding(.leading, 96).padding(.trailing, Pass.side)
        .padding(.top, top + 50).padding(.bottom, 12)
        .background {
            GeometryReader { box in
                BellyPicture(girth: girth * 0.6, apexY: box.size.height - 40, unit: 1.6)
            }
            .clipped()
        }
    }

    // MARK: Texte

    private var texts: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text(info.headline).font(Pass.head(24, relativeTo: .title2)).foregroundStyle(Pass.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(info.measures).font(Pass.body(15, relativeTo: .subheadline)).foregroundStyle(Pass.mute)
            }
            // Das Wichtigste der Seite zuerst: Die Warnung steht im ersten Bild, nicht unter den Texten.
            warning
            PassRule()
            if progress == nil {
                Button(T("home.nodue.button")) { editsDue = true }.buttonStyle(PassLinkStyle())
            }
            VStack(alignment: .leading, spacing: 8) {
                sentence(T("week.baby"), info.baby)
                sentence(T("week.you"), info.you)
                sentence(T("week.tip"), info.tip)
            }
            VStack(spacing: 0) {
                PassRule()
                if let step = WeekInfo.milestone(for: shown) {
                    NavigationLink { CarePlanView() } label: { PassRow(title: step.title, value: step.range) }.buttonStyle(.plain)
                    PassRule()
                }
            }
            sources
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Der wichtigste Satz steht da, die Formeln einen Tipp tiefer.
    private var sources: some View {
        let parts = WarningText.split(T("week.source"))
        return VStack(alignment: .leading, spacing: 0) {
            Text(parts.first).font(Pass.caption).foregroundStyle(Pass.mute)
            if showsSources {
                Text(parts.rest + " " + T("week.source.line")).font(Pass.caption).foregroundStyle(Pass.mute).padding(.top, 4)
            } else {
                Button(T("week.source.show")) { showsSources = true }.buttonStyle(PassLinkStyle())
            }
        }
    }

    /// Ab der zweiten Hälfte stehen die Zeichen dabei, die man leicht mit gewöhnlichen dicken Füßen verwechselt. Wortlaut wie in der Liste.
    private var warning: some View {
        NavigationLink { UrgentView() } label: {
            HStack(alignment: .top, spacing: 12) {
                VerdictDot(verdict: .caution, size: 22)
                VStack(alignment: .leading, spacing: 4) {
                    if shown >= 20 {
                        Text(T("urgent.call.title")).font(Pass.body(16, bold: true))
                        Text(T("urgent.call.swelling"))
                        Text(T("urgent.call.headache"))
                    } else {
                        Text(T("urgent.title")).font(Pass.body(16, bold: true))
                    }
                }
                .font(Pass.body(16))
                .foregroundStyle(Pass.ink)
                .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(Pass.mute).accessibilityHidden(true)
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }

    /// Ein kurzer Satz, vorn kräftig, um wen es geht.
    private func sentence(_ title: String, _ text: String) -> some View {
        // Im Französischen steht vor dem Doppelpunkt ein Abstand.
        let colon: String = AppLanguage.locale.identifier.hasPrefix("fr") ? "\u{00A0}: " : ": "
        return (Text(title + colon).fontWeight(.semibold) + Text(text))
            .font(Pass.body(16)).lineSpacing(3).foregroundStyle(Pass.ink)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
