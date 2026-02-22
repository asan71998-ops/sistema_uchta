//
//  ProductEditView.swift
//  sistema_uchta
//

import SwiftUI

struct ProductEditView: View {
    let productId: UUID?
    let onSave: () -> Void
    let onCancel: () -> Void

    @AppStorage("okpd2AutoSuggest") private var okpd2AutoSuggest = true
    @StateObject private var form: ProductFormViewModel
    @State private var showBarcodeScanner = false
    @State private var okpd2Suggestions: [OKPD2Entry] = []
    @State private var okpd2SearchTask: Task<Void, Never>?

    init(productId: UUID?, onSave: @escaping () -> Void, onCancel: @escaping () -> Void) {
        self.productId = productId
        self.onSave = onSave
        self.onCancel = onCancel
        _form = StateObject(wrappedValue: ProductFormViewModel(productId: productId))
    }

    var body: some View {
        Form {
            Section {
                TextField(NSLocalizedString("product.name", comment: ""), text: $form.name)
                    .textFieldStyle(.roundedBorder)
                    .onChange(of: form.name) { _ in scheduleOKPD2Search() }
                Toggle(NSLocalizedString("okpd2.auto_suggest", comment: ""), isOn: $okpd2AutoSuggest)
                if okpd2AutoSuggest && !okpd2Suggestions.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(NSLocalizedString("okpd2.suggestions", comment: ""))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        List(okpd2Suggestions) { entry in
                            Button {
                                form.okpd2 = entry.code
                                okpd2Suggestions = []
                            } label: {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(entry.code)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    Text(entry.name)
                                        .lineLimit(2)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .buttonStyle(.plain)
                        }
                        .listStyle(.plain)
                        .frame(maxHeight: 180)
                    }
                }
                TextField(NSLocalizedString("product.okpd2", comment: ""), text: $form.okpd2)
                    .textFieldStyle(.roundedBorder)
                TextField(NSLocalizedString("product.sku", comment: ""), text: $form.sku)
                    .textFieldStyle(.roundedBorder)
                TextField(NSLocalizedString("product.category", comment: ""), text: $form.category)
                    .textFieldStyle(.roundedBorder)
                TextField(NSLocalizedString("product.unit", comment: ""), text: $form.unit)
                    .textFieldStyle(.roundedBorder)
                HStack {
                    TextField(NSLocalizedString("product.barcode", comment: ""), text: $form.barcode)
                        .textFieldStyle(.roundedBorder)
                    Button {
                        showBarcodeScanner = true
                    } label: {
                        Image(systemName: "barcode.viewfinder")
                    }
                    .help(NSLocalizedString("barcode.scan_title", comment: ""))
                }
                Picker(NSLocalizedString("product.warehouse", comment: ""), selection: $form.warehouseId) {
                    Text(NSLocalizedString("product.no_warehouse", comment: "")).tag(nil as UUID?)
                    ForEach(form.warehouses) { w in
                        Text(w.name).tag(w.id as UUID?)
                    }
                }
            }
            Section {
                TextField(NSLocalizedString("product.purchase_price", comment: ""), value: $form.purchasePrice, format: .number)
                    .textFieldStyle(.roundedBorder)
                TextField(NSLocalizedString("product.sale_price", comment: ""), value: $form.salePrice, format: .number)
                    .textFieldStyle(.roundedBorder)
                TextField(NSLocalizedString("product.quantity", comment: ""), value: $form.quantity, format: .number)
                    .textFieldStyle(.roundedBorder)
            }
            if let err = form.validationError {
                Section {
                    ErrorBanner(message: err) { form.clearValidationError() }
                }
            }
        }
        .formStyle(.grouped)
        .frame(minWidth: 400, minHeight: 380)
        .onAppear { form.loadIfNeeded() }
        .onDisappear { okpd2SearchTask?.cancel() }
        .sheet(isPresented: $showBarcodeScanner) {
            BarcodeScannerSheetView(
                onScan: { code in
                    form.barcode = code
                    showBarcodeScanner = false
                },
                onCancel: { showBarcodeScanner = false }
            )
        }
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(NSLocalizedString("product.cancel", comment: "")) { onCancel() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button(NSLocalizedString("product.save", comment: "")) {
                    form.save()
                    if form.lastSaveError == nil { onSave() }
                }
            }
        }
    }

    private func scheduleOKPD2Search() {
        okpd2SearchTask?.cancel()
        guard okpd2AutoSuggest else {
            okpd2Suggestions = []
            return
        }
        let name = form.name
        okpd2SearchTask = Task {
            try? await Task.sleep(nanoseconds: 300_000_000) // 0.3 s
            guard !Task.isCancelled else { return }
            let list = OKPD2Service.shared.search(byName: name, limit: 15)
            await MainActor.run {
                guard !Task.isCancelled else { return }
                okpd2Suggestions = list
            }
        }
    }
}
