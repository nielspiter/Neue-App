import SwiftUI
import UIKit
import PhotoCore

/// „… ist abgelegt“: das Papier liegt mit seiner Fundstelle auf dem Stapel der Akte, darunter der Tag, an dem Folenda wirklich erinnert.
/// Von hier geht es zum nächsten Papier oder zurück in die Akte. Fehlt die Frist, steht hier der Weg, sie einzutragen.
struct FiledView: View {
    let docID: UUID
    /// Seine erste Seite, schon beim Ablegen gezeichnet: Sie steht da, bis die Fundstelle gefunden ist.
    var paper: UIImage?
    let onNext: () -> Void
    let onDone: () -> Void

    @Environment(DocStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var editing: Doc?
    @State private var isLying = false

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    /// Der Stand von jetzt: Liest die Erkennung noch, kommt die Frist hier nach.
    private var doc: Doc? { store.docs.first { $0.id == docID } }

    /// Auf kleinen iPhones kleiner, damit Satz und Datum über den Knöpfen stehen.
    private var sheetWidth: CGFloat { min(264, max(150, (Typo.screen.height - 418) / Paper.ratio)).rounded() }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                if let doc {
                    // Genug Abstand, damit der weiche Rand unter der Uhrzeit keine Papierecke ausbleicht.
                    if !isLarge { pile(doc).padding(.top, 32) }
                    texts(doc).padding(.top, isLarge ? 24 : 20)
                }
                if isLarge { buttons.padding(.top, 28) }
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 20).padding(.bottom, 16)
        }
        .scrollBounceBehavior(.basedOnSize)
        .bottomButton(isPinned: !isLarge) { buttons }
        .background(Palette.paper.ignoresSafeArea())
        .coversStatusBar()
        .deadlineEditor($editing)
        .tellsSaveFailed()
        .onAppear {
            UIAccessibility.post(notification: .screenChanged, argument: nil)
            if reduceMotion { isLying = true } else { withAnimation(.easeOut(duration: 0.35)) { isLying = true } }
        }
    }

    // MARK: Papiere

    private func pile(_ doc: Doc) -> some View {
        ZStack(alignment: .top) {
            if let below = store.newest(except: doc.id) {
                PageMini(url: store.pdfURL(for: below), width: sheetWidth, radius: 6)
                    .rotationEffect(.degrees(4))
                    .offset(x: 10, y: -8)
            }
            sheet(doc)
                // Im Dunkeln haben Blätter keinen Schatten; hier liegt aber Weiß auf Weiß, darum eine feine graue Kante.
                .compositingGroup()
                .shadow(color: .black.opacity(scheme == .dark ? 0.45 : 0), radius: 3, y: 1)
                .rotationEffect(.degrees(isLying ? -1.5 : 0))
                .scaleEffect(isLying ? 1 : 1.06)
                .opacity(isLying ? 1 : 0)
        }
        .frame(maxWidth: .infinity)
        .accessibilityHidden(true)
    }

    @ViewBuilder private func sheet(_ doc: Doc) -> some View {
        if let d = doc.deadline, let quote = d.quote, (d.page ?? 1) == 1 {
            FoundLine(source: .file(store.pdfURL(for: doc)), quote: quote, frame: .page(lens: sheetWidth + 18), width: sheetWidth,
                      waiting: paper)
        } else {
            PageMini(url: store.pdfURL(for: doc), width: sheetWidth, radius: 6, waiting: paper)
        }
    }

    // MARK: Text

    private func texts(_ doc: Doc) -> some View {
        let title = T("filed.title", doc.shortTitle)
        return VStack(spacing: 0) {
            Text(title).font(Typo.title(for: title)).tracking(-0.5).foregroundStyle(Palette.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            result(doc).padding(.top, 12)
        }
    }

    @ViewBuilder private func result(_ doc: Doc) -> some View {
        if let d = doc.deadline {
            if let day = reminder(d) {
                VStack(spacing: 4) {
                    Text(T("filed.reminds", AppBrand.displayName)).font(Typo.text(17)).foregroundStyle(Palette.quiet)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                    BigText(text: isLarge ? day.shortDate : day.longDate, size: 44, limit: 66)
                }
                .accessibilityElement(children: .combine)
            } else {
                VStack(spacing: 10) {
                    // Unklar gelesen: gleich hier bestätigen; bis dahin bittet die Erinnerung ums Prüfen.
                    if d.certainty == .likely, !d.isDone {
                        UnsureDate {
                            var checked = doc
                            checked.deadline?.certainty = .checked
                            store.update(checked)
                        }
                    }
                    ReminderLine(text: reminderText(d, docID: docID, status: .on))
                }
            }
        } else if doc.needsText {
            Text(T("doc.rereading")).font(Typo.text(17)).foregroundStyle(Palette.quiet)
        } else if doc.missingDeadline {
            VStack(spacing: 10) {
                Text(T("deadline.missing")).font(Typo.text(17, .medium)).foregroundStyle(Palette.warn)
                Button(T("deadline.add")) { editing = doc }.buttonStyle(.pill)
            }
        }
    }

    /// Nur ein Tag, an dem die Erinnerung wirklich kommt.
    private func reminder(_ d: Deadline) -> Date? {
        guard nav.reminders == .on else { return nil }
        return ReminderPlanner.date(for: d, docID: docID, ledger: ReminderPlanner.ledger())
    }

    // MARK: Knöpfe

    private var buttons: some View {
        VStack(spacing: 4) {
            Button(action: onNext) {
                HStack(spacing: 9) {
                    // Bei sehr großer Schrift bricht der Text um; ein Zeichen daneben stünde zwischen zwei Zeilen.
                    if !isLarge { GlyphView(glyph: .scan, size: 21, weight: 2.1) }
                    Text(T("filed.next"))
                }
            }
            .buttonStyle(.slab)
            .accessibilityIdentifier("scanNext")
            Button(action: onDone) {
                Text(T("common.done")).font(Typo.capped(17, limit: 28, .semibold, .headline)).foregroundStyle(Palette.ink)
                    .frame(maxWidth: .infinity, minHeight: isLarge ? 60 : 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("filedDone")
        }
    }
}
