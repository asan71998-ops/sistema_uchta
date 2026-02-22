//
//  WarehouseOperationFormView.swift
//  sistema_uchta
//

import SwiftUI

struct WarehouseOperationFormView: View {
    let operationType: String
    let products: [ProductItem]
    let onReceipt: (UUID, Decimal, String, String) -> Void
    let onWriteOff: (UUID, Decimal, String, String) -> Void
    let onTransfer: (UUID, Decimal, String, String) -> Void
    let onCancel: () -> Void

    @State private var productId: UUID?
    @State private var quantity: Decimal = 1
    @State private var documentNumber: String = ""
    @State private var comment: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(operationTitle)
                .font(.headline)
            Form {
                Picker(NSLocalizedString("product.name", comment: ""), selection: $productId) {
                    Text("—").tag(nil as UUID?)
                    ForEach(products) { p in
                        Text("\(p.name) (\(p.quantity) \(p.unit))").tag(p.id as UUID?)
                    }
                }
                TextField(NSLocalizedString("product.quantity", comment: ""), value: $quantity, format: .number)
                TextField(NSLocalizedString("warehouse.doc_number", comment: ""), text: $documentNumber)
                TextField(NSLocalizedString("warehouse.comment", comment: ""), text: $comment)
            }
            .formStyle(.grouped)
            HStack {
                Button(NSLocalizedString("common.cancel", comment: "")) { onCancel() }
                Spacer()
                Button(NSLocalizedString("common.save", comment: "")) {
                    guard let pid = productId else { return }
                    switch operationType {
                    case "in": onReceipt(pid, quantity, documentNumber, comment)
                    case "out": onWriteOff(pid, quantity, documentNumber, comment)
                    case "transfer": onTransfer(pid, quantity, documentNumber, comment)
                    default: break
                    }
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
        .frame(minWidth: 380, minHeight: 280)
    }

    private var operationTitle: String {
        switch operationType {
        case "in": return NSLocalizedString("warehouse.receipt", comment: "")
        case "out": return NSLocalizedString("warehouse.write_off", comment: "")
        case "transfer": return NSLocalizedString("warehouse.transfer", comment: "")
        default: return ""
        }
    }
}
