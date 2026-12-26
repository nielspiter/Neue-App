import SwiftUI
import Accessibility

/// Verbinden: was jetzt am Fernseher zu sehen ist und zu tun bleibt. Code, Schlüssel und Adresse sind dieselbe Seite.
struct PairingView: View {
    @Environment(Connector.self) private var connector

    var body: some View {
        Group {
            switch connector.step {
            case .waiting(let tv): WaitingPage(tv: tv)
            case .failed(let tv, let e): FailedPage(tv: tv, error: e)
            case .code(let tv): EntryPage(kind: tv.brand == .sony ? .key : .code)
            case .address: EntryPage(kind: .address)
            case nil: Color.clear
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .pageBackground()
        .accessibilityAction(.escape) { connector.cancel() }
    }
}

/// „Zulassen“ bei Samsung, „Akzeptieren“ bei LG; sonst nur ein Moment Geduld.
private struct WaitingPage: View {
    @Environment(Connector.self) private var connector
    @Environment(\.dynamicTypeSize) private var size
    let tv: FoundTV

    var body: some View {
        let asks = tv.brand.pairing == .allowOnTV
        // LG schreibt „Akzeptieren“ auf den Knopf, Samsung „Zulassen“.
        let word = T(tv.brand == .lg ? "tv.accept" : "tv.allow")
        VStack(spacing: 0) {
            Spacer(minLength: 20)
            TVDrawing(size: CGSize(width: 216, height: 132), line: 3) {
                if asks {
                    VStack(spacing: 10) {
                        Text(verbatim: "Zapuno").font(.system(size: 17)).foregroundStyle(Palette.sub)
                        Text(word).font(.system(size: 17, weight: .semibold)).foregroundStyle(Palette.ink)
                            .lineLimit(1).minimumScaleFactor(0.7)
                            .padding(.horizontal, 18).frame(maxWidth: 190).frame(height: 44)
                            .overlay(Capsule().strokeBorder(Palette.blue, lineWidth: 3))
                            .fixedSize()
                    }
                } else { RestMark(height: 60) }
            }
            .accessibilityHidden(true)
            VStack(spacing: 14) {
                Text(asks ? T("devices.allowOnTV", word) : T("devices.connecting")).font(StyleFont.title(28)).foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(dotted(tv.title, large: size.isAccessibilitySize)).font(StyleFont.text(17)).foregroundStyle(Palette.sub)
            }
            .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
            .padding(.top, 56).padding(.horizontal, 24)
            Spacer(minLength: 20)
            Spacer(minLength: 0)
            TextButton(title: T("common.cancel")) { connector.cancel() }.padding(.bottom, 24)
        }
    }
}

private struct FailedPage: View {
    @Environment(Connector.self) private var connector
    @Environment(TVStore.self) private var store
    let tv: FoundTV
    let error: TVError
    @Environment(\.dynamicTypeSize) private var size

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 14) {
                    TVDrawing(size: CGSize(width: 162, height: 99), line: 3, color: Palette.sub) { RestMark(height: 45, still: true) }
                        .padding(.top, 72).padding(.bottom, 40).accessibilityHidden(true)
                    Text(T("devices.failed")).font(StyleFont.title(28)).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
                    Text(store.sentence(error)).font(StyleFont.text(17)).foregroundStyle(Palette.ink)
                    Text(dotted(tv.title, large: size.isAccessibilitySize)).font(StyleFont.text(15)).foregroundStyle(Palette.sub)
                }
                .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity).padding(.horizontal, 24).padding(.bottom, SoftBottom.height)
            }
            .scrollBounceBehavior(.basedOnSize)
            .softBottom()
            if error == .notReachable && store.access.isClosed {
                SettingsButton().padding(.horizontal, 24)
                TextButton(title: T("plus.retry")) { connector.start(tv) }
            } else {
                MainButton(title: T("plus.retry")) { connector.start(tv) }.padding(.horizontal, 24)
            }
            TextButton(title: T("common.cancel")) { connector.cancel() }.padding(.bottom, 24)
        }
    }
}

/// Code vom Google TV, Vorab-Schlüssel des Sony oder die Adresse: ein Feld, ein Knopf, darunter der Satz, falls etwas nicht stimmt.
private struct EntryPage: View {
    enum Kind { case code, key, address }
    @Environment(Connector.self) private var connector
    @Environment(\.dynamicTypeSize) private var size
    let kind: Kind
    @State private var text = ShotArgs.has("typed") ? LocalNet.typed("192,168,178,40") : ""
    @FocusState private var focused: Bool

    /// Adresse: hat ihr eigenes Feld (`AddressField`), weil ihre Tastatur einen Punkt braucht.
    @State private var isTyping = true

    private var isReady: Bool {
        switch kind {
        case .code: text.count == 6
        case .key: !text.isEmpty
        case .address: LocalNet.isValidIPv4(text)
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                CloseButton { connector.cancel() }.padding(.leading, -10)
                if kind == .code && !size.isAccessibilitySize { picture }
                Text(T(title)).font(StyleFont.title()).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
                    .padding(.top, kind == .code ? 12 : 28)
                if kind != .address { note(17).padding(.top, 8) }
                if kind == .code { CodeField(text: $text, focused: $focused).padding(.top, 24) } else { field.padding(.top, 20) }
                if kind == .address {
                    note(15).padding(.top, 12)
                }
                MainButton(title: T(kind == .address ? "devices.manual.check" : "devices.connect"), action: go)
                    .disabled(!isReady || connector.isChecking)
                    .padding(.top, 24)
                if let fault = connector.fault { FaultLine(text: fault).padding(.top, 24) }
                if connector.blockedAddress != nil { SettingsButton(quiet: true).padding(.top, 8) }
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: 480)
            .padding(.horizontal, 24).padding(.top, 4).padding(.bottom, 24)
            .frame(maxWidth: .infinity)
        }
        .scrollBounceBehavior(.basedOnSize)
        .onAppear { if kind != .address { focused = true } }
        // Falsch: Felder leeren, gleich noch einmal eingeben. Die Adresse bleibt stehen, dort fehlt oft nur eine Ziffer.
        .onChange(of: connector.fault) { _, new in
            guard let new else { return }
            if kind == .address { isTyping = true } else { text = ""; focused = true }
            if UIAccessibility.isVoiceOverRunning { AccessibilityNotification.Announcement(new).post() }
        }
    }

    private var title: String {
        switch kind {
        case .code: "devices.pin.title"
        case .key: "devices.psk.title"
        case .address: "devices.manual"
        }
    }

    private var picture: some View {
        TVDrawing(size: CGSize(width: 162, height: 99)) {
            HStack(spacing: 7) {
                ForEach(0..<6, id: \.self) { _ in RoundedRectangle(cornerRadius: 4).fill(Palette.blue).frame(width: 14, height: 14) }
            }
        }
        .frame(maxWidth: .infinity).padding(.bottom, 24)
        .accessibilityHidden(true)
    }

    private func note(_ points: CGFloat) -> some View {
        Text(T(kind == .code ? "devices.pin.body" : (kind == .key ? "devices.psk.body" : "devices.manual.where")))
            .font(StyleFont.text(points)).foregroundStyle(Palette.sub)
    }

    private var field: some View {
        let active = kind == .address ? isTyping : focused
        return Group {
            if kind == .address {
                AddressField(text: $text, isActive: $isTyping, points: StyleFont.points(22), label: T(title),
                             example: T("devices.manual.example", "192.168.178.40"), onSubmit: go)
            } else {
                TextField(T(title), text: $text, prompt: Text(verbatim: "0000").foregroundColor(Palette.hint))
                    .keyboardType(.asciiCapable)
                    .textInputAutocapitalization(.never).autocorrectionDisabled()
                    .focused($focused)
                    .onSubmit(go)
                    .font(StyleFont.text(22, .medium)).monospacedDigit()
                    .foregroundStyle(Palette.ink)
                    .accessibilityLabel(T(title))
            }
        }
        .padding(.horizontal, 26).frame(minHeight: 60)
        .overlay(RoundedRectangle(cornerRadius: 30, style: .circular).strokeBorder(active ? Palette.blue : Palette.rim, lineWidth: active ? 2.5 : 1.5))
    }

    private func go() {
        guard isReady else { return }
        if kind == .address { connector.check(address: text) } else { connector.enter(text) }
    }
}

/// Sechs Kästchen, darunter ein unsichtbares Textfeld: So gehen Tippen, Einfügen und VoiceOver wie gewohnt.
private struct CodeField: View {
    @Binding var text: String
    var focused: FocusState<Bool>.Binding

    var body: some View {
        HStack(spacing: 11) {
            ForEach(0..<6, id: \.self) { i in box(i) }
        }
        .frame(maxWidth: 366)
        .overlay {
            TextField("", text: $text)
                .keyboardType(.asciiCapable).textInputAutocapitalization(.characters).autocorrectionDisabled()
                .focused(focused)
                .foregroundStyle(Color.clear).tint(Color.clear)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityLabel(T("devices.pin.title"))
                .onChange(of: text) { _, new in
                    let clean = Self.clean(new)
                    if clean != new { text = clean }
                }
        }
    }

    /// Nur Ziffern und A–F, höchstens sechs; auch aus einem eingefügten Text mit Lücken.
    static func clean(_ s: String) -> String { String(s.uppercased().filter { $0.isHexDigit && $0.isASCII }.prefix(6)) }

    private func box(_ i: Int) -> some View {
        let letters = Array(text), next = i == letters.count && focused.wrappedValue
        return Text(i < letters.count ? String(letters[i]) : " ")
            .font(.system(size: 28, weight: .semibold)).foregroundStyle(Palette.ink)
            .frame(maxWidth: .infinity, minHeight: 60)
            .background(next ? Palette.bg : Palette.neutral, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay { if next { RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Palette.blue, lineWidth: 2.5) } }
            .accessibilityHidden(true)
    }
}
