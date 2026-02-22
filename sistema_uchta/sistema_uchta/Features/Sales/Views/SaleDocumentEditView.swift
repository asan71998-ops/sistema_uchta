//
//  SaleDocumentEditView.swift
//  sistema_uchta
//

import SwiftUI

struct SaleDocumentEditView: View {
    let documentId: UUID?
    let onSave: () -> Void
    let onCancel: () -> Void

    @StateObject private var form: SaleDocumentFormViewModel

    init(documentId: UUID?, onSave: @escaping () -> Void, onCancel: @escaping () -> Void) {
        self.documentId = documentId
        self.onSave = onSave
        self.onCancel = onCancel
        _form = StateObject(wrappedValue: SaleDocumentFormViewModel(documentId: documentId))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let msg = form.errorMessage {
                ErrorBanner(message: msg) { form.errorMessage = nil }
                    .padding()
            }
            Form {
                Section(NSLocalizedString("sale.customer", comment: "")) {
                    Picker(NSLocalizedString("sale.customer", comment: ""), selection: $form.customerId) {
                        Text(NSLocalizedString("sale.no_customer", comment: "")).tag(nil as UUID?)
                        ForEach(form.customers) { c in
                            Text(c.name).tag(c.id as UUID?)
                        }
                    }
                    .labelsHidden()
                }
                Section(NSLocalizedString("sale.items", comment: "")) {
                    ForEach(Array(form.lineItems.enumerated()), id: \.element.id) { index, line in
                        HStack {
                            Text(line.productName).frame(maxWidth: .infinity, alignment: .leading)
                            TextField("Кол", value: Binding(
                                get: { form.lineItems[index].quantity },
                                set: { form.updateQuantity(at: index, quantity: $0) }
                            ), format: .number)
                                .frame(width: 50)
                            TextField("Цена", value: Binding(
                                get: { form.lineItems[index].unitPrice },
                                set: { form.updatePrice(at: index, unitPrice: $0) }
                            ), format: .number)
                                .frame(width: 70)
                            Text(formatDecimal(line.amount))
                                .frame(width: 70)
                            Button(role: .destructive) { form.removeLine(at: index) } label: {
                                Image(systemName: "trash")
                            }
                        }
                    }
                    Menu(NSLocalizedString("sale.add_product", comment: "")) {
                        ForEach(form.products) { p in
                            Button("\(p.name) — \(formatDecimal(p.salePrice))") {
                                form.addLine(product: p)
                            }
                        }
                    }
                    .disabled(form.products.isEmpty)
                }
                Section {
                    HStack {
                        Text(NSLocalizedString("sale.total", comment: ""))
                        Spacer()
                        Text(formatDecimal(form.totalAmount))
                            .fontWeight(.semibold)
                    }
                }
            }
            .formStyle(.grouped)
            HStack {
                Button(NSLocalizedString("common.cancel", comment: "")) { onCancel() }
                Spacer()
                Button(NSLocalizedString("common.save", comment: "")) {
                    form.save()
                    if form.errorMessage == nil { onSave() }
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
        }
        .frame(minWidth: 560, minHeight: 420)
        .onAppear { form.loadIfNeeded() }
    }

    private func formatDecimal(_ d: Decimal) -> String {
        NumberFormatter.localizedString(from: NSDecimalNumber(decimal: d), number: .decimal)
    }
}
