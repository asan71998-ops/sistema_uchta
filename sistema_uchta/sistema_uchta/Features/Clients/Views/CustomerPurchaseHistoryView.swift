//
//  CustomerPurchaseHistoryView.swift
//  sistema_uchta
//

import SwiftUI

struct CustomerPurchaseHistoryView: View {
    let items: [CustomerPurchaseRecord]
    let onClose: () -> Void

    private let formatter: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        return f
    }()

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(NSLocalizedString("customer.purchase_history", comment: ""))
                    .font(.headline)
                Spacer()
                Button(NSLocalizedString("common.cancel", comment: "")) { onClose() }
            }
            .padding()
            if items.isEmpty {
                Text(NSLocalizedString("customer.no_purchases", comment: ""))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                Table(items) {
                    TableColumn(NSLocalizedString("sale.number", comment: "")) { item in
                        Text(item.documentNumber)
                    }
                    TableColumn(NSLocalizedString("sale.date", comment: "")) { item in
                        Text(item.date.shortDateString)
                    }
                    TableColumn(NSLocalizedString("sale.total", comment: "")) { item in
                        Text(formatDecimal(item.totalAmount))
                    }
                }
                .tableStyle(.bordered)
            }
        }
        .frame(minWidth: 400, minHeight: 280)
    }

    private func formatDecimal(_ d: Decimal) -> String {
        NumberFormatter.localizedString(from: NSDecimalNumber(decimal: d), number: .decimal)
    }
}
