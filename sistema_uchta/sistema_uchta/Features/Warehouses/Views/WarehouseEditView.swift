//
//  WarehouseEditView.swift
//  sistema_uchta
//

import SwiftUI

struct WarehouseEditView: View {
    let warehouseId: UUID?
    let onSave: () -> Void
    let onCancel: () -> Void

    @StateObject private var form: WarehouseFormViewModel

    init(warehouseId: UUID?, onSave: @escaping () -> Void, onCancel: @escaping () -> Void) {
        self.warehouseId = warehouseId
        self.onSave = onSave
        self.onCancel = onCancel
        _form = StateObject(wrappedValue: WarehouseFormViewModel(warehouseId: warehouseId))
    }

    var body: some View {
        Form {
            Section {
                TextField(NSLocalizedString("warehouse.name", comment: ""), text: $form.name)
                    .textFieldStyle(.roundedBorder)
                TextField(NSLocalizedString("warehouse.address", comment: ""), text: $form.address)
                    .textFieldStyle(.roundedBorder)
            }
            if let err = form.validationError {
                Section {
                    ErrorBanner(message: err) { form.validationError = nil }
                }
            }
        }
        .formStyle(.grouped)
        .frame(minWidth: 360, minHeight: 200)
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
