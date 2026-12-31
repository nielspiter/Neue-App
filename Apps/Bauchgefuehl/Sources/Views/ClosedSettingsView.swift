import SwiftUI
import SwiftData
import StoreKit
import PhotoCore

/// Einstellungen nach dem Ende: Sprache, Abo kündigen, Daten, Hilfe. Eine eigene Liste, weil die gemeinsamen Einstellungen des
/// Kerns auch „Begrüßung neu starten“ (führt zur Terminfrage) und das Kaufangebot enthalten.
/// Der einzige Weg zu einer neuen Schwangerschaft ist `restart`, und der fragt vorher.
struct ClosedSettingsView: View {
    enum Item: String, CaseIterable { case language, subscription, data, help, restart }

    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(\.openURL) private var openURL
    @Environment(\.dismiss) private var dismiss
    let phase: PregnancyPhase
    @State private var asksRestart = false
    @State private var editsDue = false
    @State private var asksDelete = false
    @State private var showsManage = false

    var body: some View {
        List {
            ForEach(Item.allCases, id: \.self) { section($0) }
        }
        .passBackground()
        .navigationTitle(T("closing.settings"))
        .navigationBarTitleDisplayMode(.inline)
        .manageSubscriptionsSheet(isPresented: $showsManage)
        .sheet(isPresented: $editsDue) { DueDateSheet() }
        .confirmationDialog(CoreText.current("settings.delete.confirmTitle"), isPresented: $asksDelete, titleVisibility: .visible) {
            Button(CoreText.current("settings.delete.confirm"), role: .destructive, action: deleteAll)
        } message: {
            Text(CoreText.current("settings.delete.message"))
        }
        .onAppear { asksRestart = UserDefaults.standard.bool(forKey: "shotRestartAsk") }
    }

    @ViewBuilder
    private func section(_ item: Item) -> some View {
        switch item {
        case .language:
            LanguageSection()
        case .subscription:
            Section {
                Button(CoreText.current("settings.cancel")) { showsManage = true }.foregroundStyle(Pass.ink)
            } header: {
                Text(CoreText.current("settings.subscription"))
            } footer: {
                Text(CoreText.current(core.purchases.isPremium ? "settings.cancel.help" : "settings.cancel.helpFree"))
            }
        case .data:
            Section {
                if core.hasAIConsent {
                    Button(String(format: CoreText.current("settings.consent.withdraw"), core.config.aiService.name)) { core.withdrawAIConsent() }
                        .foregroundStyle(Pass.ink)
                }
                Button(CoreText.current("paywall.privacy")) { openURL(core.config.legal.privacy) }.foregroundStyle(Pass.ink)
                if phase != .cleared {
                    Button(CoreText.current("settings.delete"), role: .destructive) { asksDelete = true }
                }
            } header: {
                Text(CoreText.current("settings.privacy"))
            }
        case .help:
            Section {
                if let support = core.config.legal.support {
                    Button(CoreText.current("settings.support")) { openURL(support) }.foregroundStyle(Pass.ink)
                }
                Button(CoreText.current("paywall.terms")) { openURL(core.config.legal.terms) }.foregroundStyle(Pass.ink)
            } header: {
                Text(CoreText.current("settings.help"))
            }
        case .restart:
            Section {
                Button(T("closing.restart")) { asksRestart = true }.foregroundStyle(Pass.ink)
                    .confirmationDialog(T("closing.restart.q"), isPresented: $asksRestart, titleVisibility: .visible) {
                        Button(T("closing.restart.yes"), action: restart)
                    } message: {
                        Text(T("closing.restart.what"))
                    }
            } footer: {
                Text(T("closing.restart.footer"))
            }
        }
    }

    private func restart() {
        if phase == .cleared {
            // Es ist nichts mehr da: Die App beginnt wie am ersten Tag.
            UserDefaults.standard.removeObject(forKey: PregnancyPhase.key)
        } else {
            editsDue = true
        }
    }

    private func deleteAll() {
        // Ging es nicht, bleibt alles, und der Hinweis steht auf der Seite darunter.
        guard DataEraser.eraseAll(context: context, badges: badges, phase: .cleared) else { return dismiss() }
        core.resetOnboarding()
        dismiss()
    }
}
