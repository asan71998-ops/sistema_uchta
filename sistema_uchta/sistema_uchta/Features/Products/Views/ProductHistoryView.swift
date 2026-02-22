//
//  ProductHistoryView.swift
//  sistema_uchta
//

import SwiftUI

struct ProductHistoryView: View {
    let items: [ProductHistoryItem]
    let onClose: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(NSLocalizedString("products.history", comment: ""))
                    .font(.headline)
                Spacer()
                Button(NSLocalizedString("product.cancel", comment: "")) { onClose() }
            }
            .padding()
            Table(items) {
                TableColumn("Дата") { item in
                    Text(item.changedAt.dateTimeString)
                }
                TableColumn("Поле") { item in
                    Text(item.fieldName)
                }
                TableColumn("Было") { item in
                    Text(item.oldValue)
                        .lineLimit(1)
                }
                TableColumn("Стало") { item in
                    Text(item.newValue)
                        .lineLimit(1)
                }
                TableColumn("Тип") { item in
                    Text(item.changeType)
                }
            }
            .tableStyle(.bordered)
        }
        .frame(minWidth: 500, minHeight: 300)
    }
}
