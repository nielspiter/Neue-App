import SwiftUI
import PhotoCore

/// Texte rund um Transite (Planet, Aspekt, Zeichen) an einer Stelle.
enum TransitText {
    static func body(_ b: Body) -> String { T("body.\(b.rawValue)") }
    static func aspect(_ k: AspectKind) -> String { T("aspect.\(k)") }
    static func sign(_ s: Sign) -> String { T(s.key) }

    /// „Mond Quadrat Geburts-Sonne“.
    static func why(_ hit: TransitHit) -> String {
        T("why.fmt", body(hit.transiting), aspect(hit.kind), body(hit.natal))
    }

    /// Aus einem Tagebuch-Schlüssel wie "moon.square.sun".
    static func label(key: String) -> String {
        let parts = key.split(separator: ".").map(String.init)
        guard parts.count == 3, let a = Body(rawValue: parts[0]), let n = Body(rawValue: parts[2]),
              let k = AspectKind.allCases.first(where: { "\($0)" == parts[1] }) else { return key }
        return T("why.fmt", body(a), aspect(k), body(n))
    }

    static func sign(of longitude: Double) -> Sign { Sign(rawValue: Int(Ephemeris.norm(longitude) / 30) % 12) ?? .aries }

    /// „14° Zwillinge“.
    static func degree(_ longitude: Double) -> String {
        let l = Ephemeris.norm(longitude)
        return "\(Int(l.truncatingRemainder(dividingBy: 30)))° \(sign(sign(of: l)))"
    }
}

/// Startseite „Heute“ (SOLL P3, Bildschirm 1): großer Tagessatz, darunter Tun/Lassen mit Warum, Mond heute, Tagebuch-Einstieg.
/// Aufbau anders als der Marktführer: Satz in normaler Schreibung (keine Großbuchstaben), Tun/Lassen als zwei Spalten mit Begründung
/// zum Antippen, eigener Punkt-Streifen für das Tagebuch (SOLL 9).
struct TodayView: View {
    let birth: BirthData?
    let onDiary: () -> Void
    let onQuickEntry: () -> Void
    let onSetup: () -> Void

    @State private var openHint: String?
    @State private var showTransits = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    if let birth {
                        let reading = DailyReading(natal: NatalChart(birth: birth).positions, date: .now)
                        header(reading)
                        hints(reading)
                        diaryCard
                        transitsCard(reading)
                    } else {
                        setupCard
                    }
                    Text(T("note.entertainment"))
                        .font(InkFont.small(12))
                        .foregroundStyle(Ink.mute)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            .background(Ink.sheet)
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private func header(_ reading: DailyReading) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Circle().fill(Ink.sun).frame(width: 8, height: 8)
                Text(Date.now, format: .dateTime.weekday(.wide).day().month(.wide))
                    .font(InkFont.small())
                    .foregroundStyle(Ink.mute)
                Spacer()
                Text(T("today.moon", TransitText.sign(reading.moonSign)))
                    .font(InkFont.small())
                    .foregroundStyle(Ink.mute)
            }
            Text(T(reading.headlineKey))
                .font(InkFont.lead())
                .foregroundStyle(Ink.ink)
                .fixedSize(horizontal: false, vertical: true)
            if let first = reading.hits.first {
                Text(T("today.because", TransitText.why(first)))
                    .font(InkFont.small())
                    .foregroundStyle(Ink.midnight)
            }
        }
        .padding(.top, 8)
    }

    private func hints(_ reading: DailyReading) -> some View {
        HStack(alignment: .top, spacing: 16) {
            hintColumn(title: T("today.do"), hints: reading.dos, mark: "plus")
            Rectangle().fill(Ink.line).frame(width: 1)
            hintColumn(title: T("today.dont"), hints: reading.donts, mark: "minus")
        }
    }

    private func hintColumn(title: String, hints: [DailyHint], mark: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            InkLabel(text: title)
            ForEach(hints) { hint in
                Button {
                    withAnimation(.easeOut(duration: 0.2)) { openHint = openHint == hint.key ? nil : hint.key }
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            Image(systemName: mark).font(.system(size: 10, weight: .semibold)).foregroundStyle(Ink.mute)
                            Text(T(hint.key)).font(InkFont.text(15)).foregroundStyle(Ink.ink).multilineTextAlignment(.leading)
                        }
                        if openHint == hint.key {
                            Text(hint.hit.map(TransitText.why) ?? T("why.generic"))
                                .font(InkFont.small(12))
                                .foregroundStyle(Ink.midnight)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var diaryCard: some View {
        InkCard {
            VStack(alignment: .leading, spacing: 14) {
                DiarySection()
                HStack(spacing: 10) {
                    InkButton(title: T("today.diary.photo"), systemImage: "camera", action: onDiary)
                    InkOutlineButton(title: T("today.diary.text"), action: onQuickEntry)
                        .frame(maxWidth: 140)
                }
            }
        }
    }

    private func transitsCard(_ reading: DailyReading) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                withAnimation { showTransits.toggle() }
            } label: {
                HStack {
                    Text(T("today.deeper")).font(InkFont.title(18)).foregroundStyle(Ink.ink)
                    Spacer()
                    Image(systemName: showTransits ? "chevron.up" : "chevron.down").foregroundStyle(Ink.mute)
                }
            }
            .buttonStyle(.plain)
            if showTransits {
                ForEach(Array(reading.hits.enumerated()), id: \.offset) { _, hit in
                    HStack(alignment: .firstTextBaseline) {
                        Circle()
                            .fill(hit.kind == .square || hit.kind == .opposition ? Ink.tense : Ink.midnight)
                            .frame(width: 8, height: 8)
                        Text(TransitText.why(hit)).font(InkFont.text(15))
                        Spacer()
                        Text(T("today.orb", hit.exactness.oneDecimal)).font(InkFont.mono()).foregroundStyle(Ink.mute)
                    }
                }
                Text(T("today.deeper.note")).font(InkFont.small(12)).foregroundStyle(Ink.mute)
            }
        }
    }

    private var setupCard: some View {
        InkCard {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("setup.title")).font(InkFont.title())
                Text(T("setup.text")).font(InkFont.text(15)).foregroundStyle(Ink.mute)
                InkButton(title: T("setup.button"), action: onSetup)
            }
        }
    }
}
