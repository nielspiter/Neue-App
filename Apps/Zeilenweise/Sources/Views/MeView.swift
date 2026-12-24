import SwiftUI
import SwiftData
import PhotoCore

/// „Ich“: Sprachen als ruhige Zeilen mit Auswahl, Seiten und Abo (mit dem Stand des Monats), was mit den Daten geschieht.
/// Preise stehen nur auf der Bezahlseite.
struct MeView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @AppStorage(AppLang.key) private var appLanguage = AppLang.system
    @AppStorage(TargetLanguage.key) private var target = ""
    @State private var showsMore = false
    let onLanguageChange: () -> Void

    var body: some View {
        NavigationStack {
            ScrollViewReader { reader in
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(T("tab.me")).font(Typo.screenTitle).foregroundStyle(Ink.text).padding(.bottom, 20)
                            .accessibilityAddTraits(.isHeader)
                        RuleLabel(text: T("me.languages")).padding(.bottom, 4)
                        choice(T("me.target"), value: name(currentTarget)) {
                            ForEach(AppLang.codes, id: \.self) { code in
                                option(name(code), selected: code == currentTarget) { TargetLanguage.choose(code); target = code }
                            }
                        }
                        choice(T("me.appLanguage"), value: appLanguage == AppLang.system ? T("lang.system") : AppLang.ownName(appLanguage)) {
                            option(T("lang.system"), selected: appLanguage == AppLang.system) { pick(AppLang.system) }
                            ForEach(AppLang.codes, id: \.self) { code in
                                option(AppLang.ownName(code), selected: code == appLanguage) { pick(code) }
                            }
                        }
                        note(T("me.target.hint")).padding(.top, 10)

                        RuleLabel(text: T("me.pages")).padding(.top, 32)
                        pagesAndPlan.padding(.top, 10)

                        RuleLabel(text: T("me.data")).padding(.top, 32)
                        dataBlock.padding(.top, 8)

                        Rectangle().fill(Ink.rule).frame(height: 0.5).padding(.top, 20)
                        Button { showsMore = true } label: {
                            row { Text(T("me.more")).font(Typo.body).foregroundStyle(Ink.text) } trailing: {
                                Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(Ink.muted)
                            }
                        }
                        .buttonStyle(.plain)
                        .id("end")
                    }
                    .padding(.horizontal, StyleMetrics.margin)
                    .padding(.top, 10)
                    .padding(.bottom, StyleMetrics.endPadding)
                }
                .task {
                    if ScreenshotSupport.scrollsToEnd {
                        try? await Task.sleep(for: .milliseconds(400))
                        reader.scrollTo("end", anchor: .bottom)
                    }
                    if ScreenshotSupport.opensSettings { showsMore = true }
                }
            }
            .deskBackground()
            .keepsClockClear()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(isPresented: $showsMore) {
                CoreSettingsView(onDeleteAllData: deleteAll) { EmptyView() }
                    // Die Menüleiste liegt über geöffneten Unterseiten: Platz lassen, damit auch die letzte Zeile erreichbar ist.
                    .safeAreaInset(edge: .bottom, spacing: 0) { Color.clear.frame(height: 60).allowsHitTesting(false) }
                    .task { if ScreenshotSupport.opensSettings { await ScreenshotSupport.scrollDown() } }
            }
        }
    }

    // MARK: Sprachen

    private var currentTarget: String { AppLang.codes.contains(target) ? target : TargetLanguage.current }

    private func name(_ code: String) -> String { code == "de" ? T("lang.de.modern") : AppLang.name(code) }

    private func pick(_ code: String) {
        AppLang.choose(code)
        appLanguage = code == AppLang.system ? AppLang.system : code
        onLanguageChange()
    }

    private func option(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) { if selected { Label(title, systemImage: "checkmark") } else { Text(title) } }
    }

    /// Zeile mit Beschriftung links und gewähltem Wert rechts; ein Tipp öffnet die Auswahl.
    private func choice<Options: View>(_ label: String, value: String, @ViewBuilder options: () -> Options) -> some View {
        Menu(content: options) {
            row { Text(label).font(Typo.body).foregroundStyle(Ink.text) } trailing: {
                HStack(spacing: 6) {
                    Text(value).font(Typo.body).foregroundStyle(Ink.accentText)
                    Image(systemName: "chevron.up.chevron.down").font(.system(size: 12, weight: .semibold)).foregroundStyle(Ink.accentText)
                }
            }
        }
        .accessibilityLabel(label)
        .accessibilityValue(value)
    }

    private func row<Leading: View, Trailing: View>(@ViewBuilder leading: () -> Leading, @ViewBuilder trailing: () -> Trailing) -> some View {
        VStack(spacing: 0) {
            // Passt beides nicht nebeneinander (große Schrift, lange Wörter), steht der Wert darunter.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) { leading().fixedSize(); Spacer(minLength: 0); trailing().fixedSize() }
                VStack(alignment: .leading, spacing: 4) { leading(); trailing() }.frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, 8)
            .frame(minHeight: 55)
            Rectangle().fill(Ink.rule).frame(height: 0.5)
        }
        .contentShape(Rectangle())
    }

    private func note(_ text: String) -> some View {
        Text(text).font(Typo.small).foregroundStyle(Ink.muted).fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Seiten & Abo

    private var pagesAndPlan: some View {
        VStack(alignment: .leading, spacing: 12) {
            if core.purchases.hasAccess {
                let pages = MonthlyPages.own
                meter(used: pages.used, of: MonthlyPages.limit, text: T("me.pages.month", pages.used, MonthlyPages.limit))
                note(T("me.pages.rule", pages.renewal.formatted(.dateTime.day().month(.wide).locale(AppLang.locale))))
            } else {
                meter(used: AppRecipe.freePages - core.gate.freeScansLeft, of: AppRecipe.freePages,
                      text: T("me.pages.left", core.gate.freeScansLeft, AppRecipe.freePages))
                note(T("me.price.honest"))
                Button { core.isPaywallPresented = true } label: { Text(T("me.offers")).frame(maxWidth: .infinity) }
                    .buttonStyle(BlockButtonStyle())
            }
            let pack = PackPages.own.left(of: core.gate.paidScansLeft)
            if pack > 0 {
                Text(T("me.pages.pack", pack)).font(Typo.body).foregroundStyle(Ink.text)
                if core.purchases.hasAccess { note(T("me.pages.pack.rule", MonthlyPages.limit)) }
            }
        }
    }

    private func meter(used: Int, of total: Int, text: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(text).font(Typo.body).foregroundStyle(Ink.text).fixedSize(horizontal: false, vertical: true)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Ink.rule)
                    Capsule().fill(Ink.accent).frame(width: geo.size.width * CGFloat(min(total, max(0, used))) / CGFloat(max(1, total)))
                }
            }
            .frame(height: 6)
            .accessibilityHidden(true)
        }
    }

    // MARK: Daten

    private var dataBlock: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("me.data.text")).font(Typo.body).foregroundStyle(Ink.text).fixedSize(horizontal: false, vertical: true)
            if core.hasAIConsent {
                Button(T("me.data.withdraw")) { core.withdrawAIConsent() }
                    .font(Typo.medium(17)).foregroundStyle(Ink.accentText).frame(minHeight: 44)
            } else {
                note(T("me.data.noConsent")).padding(.top, 6)
            }
        }
    }

    private func deleteAll() { AppData.deleteAll(context: context, badges: badges) }
}

/// Alles, was die App selbst ablegt. Fragebogen, zwischengespeicherte Ergebnisse und Zustimmung löscht der Kern. Zähler und
/// App-Sprache bleiben; das steht in der Rückfrage.
@MainActor
enum AppData {
    static func deleteAll(context: ModelContext, badges: BadgeStore, defaults: UserDefaults = .standard) {
        for document in (try? context.fetch(FetchDescriptor<SavedDocument>())) ?? [] { context.delete(document) }
        try? context.save()
        badges.reset()
        defaults.removeObject(forKey: TargetLanguage.key)
        defaults.removeObject(forKey: "zeilenweise.rulerUsed")
        ExportFolder.clear()
    }
}
