import SwiftUI
import Contacts
import ContactsUI

/// Kunde aus dem Adressbuch übernehmen (Abgleich mit 46 Videos, Verbesserung Nr. 6). Die Auswahl des Systems braucht keine
/// Freigabe für alle Kontakte: Die App bekommt nur den einen gewählten Kontakt, und der bleibt auf dem iPhone.
enum ContactImport {
    static func party(from contact: CNContact) -> Party {
        var party = Party()
        let person = [contact.givenName, contact.familyName].filter { !$0.isEmpty }.joined(separator: " ")
        if !contact.organizationName.isEmpty {
            party.name = contact.organizationName
            party.contactPerson = person
        } else {
            party.name = person
        }
        if let mail = contact.emailAddresses.first.map({ $0.value as String }) { party.email = mail }
        if let phone = contact.phoneNumbers.first?.value.stringValue { party.phone = phone }
        if let address = contact.postalAddresses.first?.value {
            party.street = address.street.replacingOccurrences(of: "\n", with: ", ")
            party.postcode = address.postalCode
            party.city = address.city
            if !address.isoCountryCode.isEmpty { party.countryCode = address.isoCountryCode.uppercased() }
        }
        return party
    }
}

/// Knopf „Aus Kontakten“; zeigt die Kontaktauswahl des Systems.
struct ContactImportButton: View {
    let onPick: (Party) -> Void
    @State private var showPicker = false

    var body: some View {
        Button {
            showPicker = true
        } label: {
            Label(T("customer.fromContacts"), systemImage: "person.crop.circle.badge.plus")
        }
        .background {
            if showPicker {
                ContactPickerPresenter(isPresented: $showPicker, onPick: onPick)
                    .frame(width: 0, height: 0)
            }
        }
    }
}

/// Zeigt `CNContactPickerViewController` von einem unsichtbaren Controller aus (als SwiftUI-Blatt bleibt er sonst leer).
private struct ContactPickerPresenter: UIViewControllerRepresentable {
    @Binding var isPresented: Bool
    let onPick: (Party) -> Void

    func makeUIViewController(context: Context) -> UIViewController { UIViewController() }

    func updateUIViewController(_ host: UIViewController, context: Context) {
        guard isPresented, host.presentedViewController == nil else { return }
        let picker = CNContactPickerViewController()
        picker.delegate = context.coordinator
        DispatchQueue.main.async { host.present(picker, animated: true) }
    }

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    final class Coordinator: NSObject, CNContactPickerDelegate {
        let parent: ContactPickerPresenter
        init(_ parent: ContactPickerPresenter) { self.parent = parent }

        func contactPicker(_ picker: CNContactPickerViewController, didSelect contact: CNContact) {
            parent.onPick(ContactImport.party(from: contact))
            parent.isPresented = false
        }

        func contactPickerDidCancel(_ picker: CNContactPickerViewController) {
            parent.isPresented = false
        }
    }
}
