import SwiftUI

// Gemeinsames Gerüst der Seiten: rollender Inhalt, feste Zeile unten, Kopfknöpfe.

/// Rollende Seite. Beim Rollen deckt ein Streifen in Grundfarbe die Uhr frei; ganz oben bleibt er weg, damit Schnur und Haken
/// bis an den Rand laufen. `pinned` bleibt beim Rollen stehen (z. B. „Zurück“).
struct PageScroll<Pinned: View, Content: View>: View {
    let pinned: Pinned
    let content: (CGFloat) -> Content
    @State private var isScrolled = false

    /// `content` bekommt die sichtbare Höhe der Seite.
    init(@ViewBuilder pinned: () -> Pinned, @ViewBuilder content: @escaping (CGFloat) -> Content) {
        self.pinned = pinned()
        self.content = content
    }

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                content(proxy.size.height)
                    .frame(maxWidth: .infinity, alignment: .topLeading)
                    .background(alignment: .top) { marker }
            }
            .coordinateSpace(.named("page"))
            .scrollBounceBehavior(.basedOnSize)
            .scrollDismissesKeyboard(.interactively)
            .modifier(NoTopEffect())
            .overlay(alignment: .top) { topStrip }
        }
        .background(Look.paper.ignoresSafeArea())
    }

    private var marker: some View {
        GeometryReader { proxy in
            Color.clear.onChange(of: proxy.frame(in: .named("page")).minY < -6, initial: true) { _, scrolled in
                isScrolled = scrolled
            }
        }
        .accessibilityHidden(true)
    }

    private var topStrip: some View {
        HStack(spacing: 0) {
            pinned
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, minHeight: 1)
        .background(isScrolled ? Look.paper : Color.clear, ignoresSafeAreaEdges: .top)
        .overlay(alignment: .bottom) {
            LinearGradient(colors: [Look.paper, Look.paper.opacity(0)], startPoint: .top, endPoint: .bottom)
                .frame(height: 16)
                .offset(y: 16)
                .opacity(isScrolled ? 1 : 0)
                .allowsHitTesting(false)
        }
    }
}

extension PageScroll where Pinned == EmptyView {
    init(@ViewBuilder content: @escaping (CGFloat) -> Content) {
        self.init(pinned: { EmptyView() }, content: content)
    }
}

/// iOS 26 legt oben einen eigenen Schleier über den Inhalt; er würde Schnur und Haken verwischen.
private struct NoTopEffect: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 26, *) {
            content.scrollEdgeEffectHidden(true, for: .top)
        } else {
            content
        }
    }
}

extension View {
    /// Feste Zeile am unteren Rand der Seite. Der Inhalt läuft darüber weich aus und endet nie dahinter.
    /// `fade`: Höhe dieses Auslaufs.
    func fixedFoot<Foot: View>(fade: CGFloat = 30, @ViewBuilder _ foot: () -> Foot) -> some View {
        let bar = foot()
        return safeAreaInset(edge: .bottom, spacing: 0) {
            bar
                .frame(maxWidth: .infinity)
                .background(Look.paper)
                .overlay(alignment: .top) {
                    LinearGradient(colors: [Look.paper.opacity(0), Look.paper], startPoint: .top, endPoint: .bottom)
                        .frame(height: fade)
                        .offset(y: -fade)
                        .allowsHitTesting(false)
                }
        }
    }
}

/// Kopf einer Hauptseite: Überschrift, rechts „Profil“. Bei sehr großer Schrift steht „Profil“ in einer eigenen Zeile darüber.
struct PageHead: View {
    let title: String
    let onProfile: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .trailing, spacing: 4) {
                ProfileButton(action: onProfile)
                heading
            }
        } else {
            HStack(alignment: .top, spacing: 12) {
                heading
                ProfileButton(action: onProfile)
            }
        }
    }

    private var heading: some View {
        Text(title)
            .font(Look.screenTitle)
            .tracking(-0.8)
            .foregroundStyle(Look.ink)
            .minimumScaleFactor(0.8)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Kleiner Kopfknopf in Pillenform.
struct PillLabel: View {
    let title: String
    var symbol: String? = nil

    var body: some View {
        HStack(spacing: 5) {
            if let symbol {
                Image(systemName: symbol).accessibilityHidden(true)
            }
            Text(title).lineLimit(1)
        }
        .font(Look.pill)
        .foregroundStyle(Look.ink)
        // Wächst mit, aber nur so weit, dass daneben noch Platz bleibt.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .fixedSize()
        .padding(.leading, symbol == nil ? 18 : 14)
        .padding(.trailing, 18)
        .frame(minHeight: 48)
        .background(Look.card, in: Capsule())
        .contentShape(Capsule())
    }
}

/// Knopf „Profil“ oben rechts: ein Wort, kein Symbol.
struct ProfileButton: View {
    let action: () -> Void

    init(action: @escaping () -> Void) {
        self.action = action
    }

    var body: some View {
        Button(action: action) { PillLabel(title: T("profile.button")) }
            .buttonStyle(.plain)
    }
}

/// „Zurück“ oben links auf Unterseiten.
struct BackButton: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Button { dismiss() } label: { PillLabel(title: T("common.back"), symbol: "chevron.left") }
            .buttonStyle(.plain)
            .padding(.leading, Look.gutter)
            .padding(.vertical, 6)
    }
}

/// „Schon geklickt oder bezahlt?“: steht fest unten, wird nie gekürzt oder verkleinert.
struct AlarmRow: View {
    /// Neben „Vorlesen“ auf niedrigen Bildschirmen: weniger Luft, eigener Seitenrand entfällt.
    var isSlim = false
    var radius: CGFloat = 20
    /// iPhone SE, eigene Zeile über die ganze Breite: eine Spur kleiner, damit die Frage in einer Zeile steht.
    var isSingleLine = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: isSingleLine ? 8 : 10) {
                Text(T("after.row"))
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.right").accessibilityHidden(true)
            }
            .font(isSingleLine ? Look.linkFont : Look.quietButton)
            .foregroundStyle(Look.alarmInk)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .padding(.leading, isSingleLine ? 16 : 18)
            .padding(.trailing, isSingleLine ? 14 : 16)
            .padding(.vertical, isSingleLine ? 2 : isSlim ? 5 : 10)
            .frame(minHeight: isSingleLine ? 46 : isSlim ? 56 : 64)
            .background(Look.alarmFill, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.horizontal, isSlim ? 0 : Look.gutter)
    }
}

/// Runder grüner Knopf mit Zeichen und Wort: „Sprechen“ und „Fertig“.
struct BeadButton: View {
    let symbol: String
    let title: String
    let action: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.isEnabled) private var isEnabled

    static func side(_ typeSize: DynamicTypeSize) -> CGFloat { typeSize.isAccessibilitySize ? 188 : Look.speakSide }

    var body: some View {
        let side = Self.side(typeSize)
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: symbol)
                    .font(.system(size: typeSize.isAccessibilitySize ? 44 : 40, weight: .medium))
                    .accessibilityHidden(true)
                Text(title)
                    .font(Look.sectionTitle)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    // Unter der Mitte ist die Kugel schmaler: große Wörter brauchen mehr Abstand zum Rand.
                    .padding(.horizontal, typeSize.isAccessibilitySize ? 30 : 14)
            }
            .foregroundStyle(Look.onAccent)
            .frame(width: side, height: side)
            .background { BeadBackground() }
            .opacity(isEnabled ? 1 : 0.55)
            .contentShape(Circle())
        }
        .buttonStyle(.plain)
    }
}

/// Zuhören: die eigenen Worte groß, die Schnur mit einer Schlinge je Wort, „Fertig“ und „Abbrechen“. Ohne Menü.
struct ListeningPage: View {
    let speech: SpeechInput
    let hint: String
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .largeTitle) private var big: CGFloat = 37

    private var words: [String] { speech.transcript.split(separator: " ").map(String.init) }
    private var isLong: Bool { speech.transcript.count > 70 }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Text(T("ask.listening"))
                    .font(Look.body)
                    .foregroundStyle(Look.mute)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Button { speech.cancel() } label: { PillLabel(title: T("common.cancel")) }
                    .buttonStyle(.plain)
            }
            ScrollView {
                Text(speech.transcript.isEmpty ? hint : speech.transcript)
                    .font(isLong || speech.transcript.isEmpty ? Look.noteTitle : .system(size: big, weight: .semibold))
                    .tracking(-0.8)
                    .foregroundStyle(speech.transcript.isEmpty ? Look.mute : Look.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 14)
            }
            // Bei langen Fragen bleibt das zuletzt Gesagte zu sehen.
            .defaultScrollAnchor(isLong ? .bottom : .top)
            ListeningCord(words: words)
                .frame(height: typeSize.isAccessibilitySize ? 90 : 156)
                .padding(.horizontal, -Look.gutter)
            BeadButton(symbol: "stop.fill", title: T("ask.speak.stop")) { speech.stop() }
                .disabled(!speech.isListening)
                .accessibilityHint(T("ask.speak.stop.sub"))
                .padding(.top, 26)
            if !typeSize.isAccessibilitySize {
                Text(T("ask.speak.stop.sub"))
                    .font(.system(.subheadline))
                    .foregroundStyle(Look.mute)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 18)
            }
        }
        .padding(.horizontal, Look.gutter)
        .padding(.top, 8)
        .padding(.bottom, 20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Look.paper.ignoresSafeArea())
    }
}
