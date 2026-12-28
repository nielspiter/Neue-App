import SwiftUI
import PhotoCore

/// Pult (oder Suche, solange kein Fernseher da ist), darüber die offenen Seiten, zuoberst das Koppeln.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(TVStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(Connector.self) private var connector
    @Environment(\.scenePhase) private var phase
    @Environment(\.accessibilityReduceMotion) private var still

    var body: some View {
        ZStack {
            base.accessibilityHidden(!nav.path.isEmpty || connector.step != nil)
            ForEach(Array(nav.path.enumerated()), id: \.element) { i, page in
                view(for: page)
                    .accessibilityHidden(i < nav.path.count - 1 || connector.step != nil)
                    .accessibilityAction(.escape) { nav.close(page) }
                    .transition(enter)
                    .zIndex(Double(i + 1))
            }
            if connector.step != nil { PairingView().transition(enter).zIndex(100) }
        }
        .animation(.snappy(duration: still ? 0.15 : 0.3), value: nav.path)
        .animation(.snappy(duration: still ? 0.15 : 0.3), value: connector.step == nil)
        .pageBackground()
        .modifier(Dialogs())
        .task(id: store.current?.id) { await store.probe() }
        // Während die App offen im Hintergrund lag, kann der Router dem Fernseher eine neue Adresse gegeben haben.
        .onChange(of: phase) { _, now in 
            if now == .active {
                Task { await store.resume() }
                Task { await connector.resume() }
            } else {
                store.pause()
                connector.pause()
            }
        }
        // VoiceOver: Die Seiten liegen nur übereinander, iOS merkt den Wechsel nicht von selbst.
        .onChange(of: nav.path) { _, _ in tellScreenChanged() }
        .onChange(of: connector.step) { _, _ in tellScreenChanged() }
        // Jeder Weg zum Kauf führt zu derselben Seite, auch der aus dem Kern.
        .onChange(of: core.isPaywallPresented, initial: true) { _, on in
            if on { core.isPaywallPresented = false; nav.open(.full) }
        }
    }

    private func tellScreenChanged() {
        guard UIAccessibility.isVoiceOverRunning else { return }
        Task { @MainActor in
            // Erst wenn die neue Seite steht, sonst bleibt der Fokus auf der alten.
            try? await Task.sleep(for: .milliseconds(350))
            UIAccessibility.post(notification: .screenChanged, argument: nil)
        }
    }

    private var enter: AnyTransition { still ? .opacity : .move(edge: .bottom) }

    @ViewBuilder private var base: some View {
        if store.devices.isEmpty { SearchView(isAdding: false) } else { PultView() }
    }

    @ViewBuilder private func view(for page: AppNav.Page) -> some View {
        switch page {
        case .tafel: TafelView()
        case .apps: AppsView()
        case .keyboard: KeyboardView()
        case .devices: DevicesView()
        case .search: SearchView(isAdding: true)
        case .check: CheckView()
        case .label: LabelScanView()
        case .full: FullView()
        case .me: MeView()
        case .data: DataSheetView()
        }
    }
}

/// Blätter und Rückfragen, die von überall kommen können.
private struct Dialogs: ViewModifier {
    @Environment(TVStore.self) private var store
    @Environment(Connector.self) private var connector

    func body(content: Content) -> some View {
        @Bindable var store = store
        @Bindable var connector = connector
        content
            // Danach nachsehen, ob er wirklich aus ist, statt es zu behaupten.
            .sheet(item: $store.sheet, onDismiss: { Task { await store.probe(searching: false) } }) { SentenceSheet(sheet: $0) }
            .sheet(item: $connector.move) { m in
                MovePage(name: m.old.name) { answer in
                    connector.move = nil
                    switch answer {
                    case .same: connector.adopt(m.old, m.tv)
                    case .other: connector.addNew(m.tv)
                    case .cancel: break
                    }
                }
            }
    }
}

/// Neue Adresse: „Ist das …?“ Ein Blatt mit einem Hauptknopf; das Kreuz ändert nichts.
struct MovePage: View {
    enum Answer { case same, other, cancel }
    @Environment(\.dynamicTypeSize) private var size
    let name: String
    let onAnswer: (Answer) -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                TVDrawing(size: CGSize(width: 96, height: 67)) { RestMark(height: 30) }.accessibilityHidden(true)
                Text(T("devices.ask.title", name)).font(StyleFont.title(24)).accessibilityAddTraits(.isHeader).padding(.top, 24)
                Text(T("devices.ask.body")).font(StyleFont.text(17)).padding(.top, 8)
            }
            .multilineTextAlignment(.center)
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 24).padding(.top, 48).padding(.bottom, 12)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 4) {
                MainButton(title: T("devices.ask.yes"), height: 56) { onAnswer(.same) }
                TextButton(title: T("devices.ask.no")) { onAnswer(.other) }
            }
            .padding(.horizontal, 24).padding(.vertical, 8).background(Palette.bg)
        }
        .overlay(alignment: .topTrailing) { CloseButton(label: "common.cancel") { onAnswer(.cancel) }.padding(.top, 14).padding(.trailing, 14) }
        .pageBackground()
        .presentationDetents(size.isAccessibilitySize ? [.large] : [.height(400)])
        .presentationCornerRadius(38)
        .presentationBackground(Palette.bg)
    }
}

/// Blatt für Sätze, die beim Fernseher keinen Platz haben.
private struct SentenceSheet: View {
    @Environment(\.dismiss) private var dismiss
    let sheet: TVStore.Sheet

    private var title: String? {
        switch sheet {
        case .error(.powerOff): T("power.on.title")
        case .error: nil
        }
    }
    private var text: String {
        switch sheet {
        case .error(let e): T(e.messageKey)
        }
    }

    var body: some View { SentencePage(title: title, text: text) { dismiss() } }
}

/// Titel, Text, „Verstanden“: als Blatt von unten.
struct SentencePage: View {
    @Environment(\.dynamicTypeSize) private var size
    let title: String?
    let text: String
    let onDone: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                if let title { Text(title).font(StyleFont.title(26)).accessibilityAddTraits(.isHeader) }
                Text(text).font(StyleFont.text(17)).lineSpacing(3).fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(Palette.ink)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 24).padding(.top, 34).padding(.bottom, 12)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom) {
            MainButton(title: T("common.gotIt"), height: 56, action: onDone)
                .padding(.horizontal, 24).padding(.vertical, 8).background(Palette.bg)
        }
        .pageBackground()
        .presentationDetents(size.isAccessibilitySize ? [.large] : [.height(text.count > 150 ? 360 : 320)])
        .presentationCornerRadius(38)
        .presentationDragIndicator(.visible)
    }
}
