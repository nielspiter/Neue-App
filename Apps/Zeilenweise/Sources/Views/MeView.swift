import SwiftUI
import SwiftData
import PhotoCore
import StoreKit

/// „Ich“ (Platz 1, Entwurf 7-2): Formblatt mit Beschriftungsspalte (bei großer Schrift oder langen Wörtern untereinander),
/// Zielsprache, Sprache der App, Seiten & Abo mit offenen Preisen, Ihre Daten.
struct MeView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(AppLang.key) private var appLanguage = AppLang.system
    @AppStorage(TargetLanguage.key) private var target = ""
    let onLanguageChange: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("tab.me")).font(Typo.screenTitle).foregroundStyle(Ink.text).padding(.bottom, 12)
                        .accessibilityAddTraits(.isHeader)
                    formRow(T("me.target")) {
                        VStack(alignment: .leading, spacing: 8) {
                            FlowTabs(spacing: 6) {
                                ForEach(AppLang.codes, id: \.self) { code in
                                    chip(code == "de" ? T("lang.de.modern") : AppLang.name(code), selected: currentTarget == code) {
                                        TargetLanguage.choose(code); target = code
                                    }
                                }
                            }
                            Text(T("me.target.hint")).font(Typo.small).foregroundStyle(Ink.muted)
                        }
                    }
                    formRow(T("me.appLanguage")) {
                        VStack(alignment: .leading, spacing: 8) {
                            FlowTabs(spacing: 6) {
                                chip(T("lang.system"), selected: appLanguage == AppLang.system) { pick(AppLang.system) }
                                ForEach(AppLang.codes, id: \.self) { code in
                                    chip(code.uppercased(), selected: appLanguage == code, mono: true) { pick(code) }
                                        .accessibilityLabel(AppLang.ownName(code))
                                }
                            }
                            Text(T("me.appLanguage.hint")).font(Typo.small).foregroundStyle(Ink.muted)
                        }
                    }
                    formRow(T("me.pages")) { pagesAndPlan }
                    formRow(T("me.data")) { dataBlock }
                    NavigationLink {
                        CoreSettingsView(onDeleteAllData: deleteAll) { EmptyView() }
                    } label: {
                        HStack {
                            Text(T("me.more")).font(Typo.bold(18))
                            Spacer()
                            Image(systemName: "chevron.right")
                        }
                        .foregroundStyle(Ink.text)
                        .frame(minHeight: 56)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    Rectangle().fill(Ink.text).frame(height: 1.5)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
            }
            .deskBackground()
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var currentTarget: String { AppLang.codes.contains(target) ? target : TargetLanguage.current }

    private func pick(_ code: String) {
        AppLang.choose(code)
        appLanguage = code == AppLang.system ? AppLang.system : code
        onLanguageChange()
    }

    /// Beschriftung links, Inhalt rechts; bei großer Schrift untereinander (lange Wörter in FR, PL, NL).
    private func formRow<Content: View>(_ label: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            let layout = typeSize >= .xxLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10)) : AnyLayout(HStackLayout(alignment: .top, spacing: 12))
            layout {
                Text(label)
                    .font(Typo.caps(16))
                    .foregroundStyle(Ink.text)
                    .frame(width: typeSize >= .xxLarge ? nil : 104, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 6)
                    .accessibilityAddTraits(.isHeader)
                content()
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, 16)
            Rectangle().fill(Ink.text).frame(height: 1.5)
        }
    }

    private func chip(_ title: String, selected: Bool, mono: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(mono ? Typo.mono(16) : Typo.sans(17))
                .foregroundStyle(selected ? Color.white : Ink.text)
                .padding(.horizontal, 10)
                .frame(minWidth: 44, minHeight: 44)
                .background(selected ? (mono ? Ink.accent : Ink.text) : Ink.sheet)
                .overlay(Rectangle().stroke(selected ? Color.clear : Ink.rule, lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private var pagesAndPlan: some View {
        VStack(alignment: .leading, spacing: 10) {
            if core.purchases.hasAccess {
                Text(T("me.pages.premium")).font(Typo.body).foregroundStyle(Ink.text)
            } else {
                HStack(spacing: 8) {
                    ForEach(0..<AppRecipe.freePages, id: \.self) { i in
                        Rectangle()
                            .fill(i < used ? Ink.text : Color.clear)
                            .frame(width: 26, height: 30)
                            .overlay(Rectangle().stroke(Ink.text, lineWidth: 1.5))
                    }
                    Text(T("me.pages.left", core.gate.freeScansLeft, AppRecipe.freePages))
                        .font(Typo.small).foregroundStyle(Ink.text)
                }
                .accessibilityElement(children: .combine)
                if core.gate.paidScansLeft > 0 {
                    Text(T("me.pages.pack", core.gate.paidScansLeft)).font(Typo.small).foregroundStyle(Ink.text)
                }
            }
            priceRow(T("me.price.month"), core.purchases.monthly?.displayPrice ?? sample(6.99))
            priceRow(T("me.price.year"), core.purchases.yearly?.displayPrice ?? sample(39.99))
            priceRow(T("me.price.pack"), core.purchases.pack?.displayPrice ?? sample(9.99))
            Text(T("me.price.honest")).font(Typo.small).foregroundStyle(Ink.muted).fixedSize(horizontal: false, vertical: true)
            if !core.purchases.hasAccess {
                Button(T("me.offers")) { core.isPaywallPresented = true }
                    .buttonStyle(BlockButtonStyle())
            }
        }
    }

    private var used: Int { max(0, AppRecipe.freePages - core.gate.freeScansLeft) }

    private func sample(_ value: Double) -> String {
        value.formatted(.currency(code: "EUR").locale(AppLang.locale))
    }

    private func priceRow(_ label: String, _ price: String) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(label).font(Typo.body).foregroundStyle(Ink.text)
            Spacer(minLength: 8)
            Text(price).font(Typo.mono(17)).foregroundStyle(Ink.text)
        }
    }

    private var dataBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("me.data.text")).font(Typo.body).foregroundStyle(Ink.text).fixedSize(horizontal: false, vertical: true)
            if core.hasAIConsent {
                Button {
                    core.withdrawAIConsent()
                } label: {
                    Text(T("me.data.withdraw")).font(Typo.small).underline().foregroundStyle(Ink.accent).frame(minHeight: 44)
                }
                .buttonStyle(.plain)
            } else {
                Text(T("me.data.noConsent")).font(Typo.small).foregroundStyle(Ink.muted)
            }
        }
    }

    private func deleteAll() {
        try? context.delete(model: SavedDocument.self)
        try? context.save()
    }
}
