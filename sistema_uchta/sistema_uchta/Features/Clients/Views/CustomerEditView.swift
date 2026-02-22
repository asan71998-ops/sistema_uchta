//
//  CustomerEditView.swift
//  sistema_uchta
//

import SwiftUI

struct CustomerEditView: View {
    let customerId: UUID?
    let onSave: () -> Void
    let onCancel: () -> Void

    @StateObject private var form: CustomerFormViewModel

    init(customerId: UUID?, onSave: @escaping () -> Void, onCancel: @escaping () -> Void) {
        self.customerId = customerId
        self.onSave = onSave
        self.onCancel = onCancel
        _form = StateObject(wrappedValue: CustomerFormViewModel(customerId: customerId))
    }

    var body: some View {
        Form {
            Section {
                TextField(NSLocalizedString("customer.name", comment: ""), text: $form.name)
                    .textFieldStyle(.roundedBorder)
                TextField(NSLocalizedString("customer.phone", comment: ""), text: $form.phone)
                    .textFieldStyle(.roundedBorder)
                TextField(NSLocalizedString("customer.email", comment: ""), text: $form.email)
                    .textFieldStyle(.roundedBorder)
                TextField(NSLocalizedString("customer.inn", comment: ""), text: $form.inn)
                    .textFieldStyle(.roundedBorder)
                TextField(NSLocalizedString("customer.address", comment: ""), text: $form.address)
                    .textFieldStyle(.roundedBorder)
            }
            if let err = form.validationError {
                Section {
                    ErrorBanner(message: err) { form.validationError = nil }
                }
            }
        }
        .formStyle(.grouped)
        .frame(minWidth: 400, minHeight: 320)
        .onAppear { form.loadIfNeeded() }
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(NSLocalizedString("common.cancel", comment: "")) { onCancel() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button(NSLocalizedString("common.save", comment: "")) {
                    form.save()
                    if form.validationError == nil { onSave() }
                }
            }
        }
    }
}
