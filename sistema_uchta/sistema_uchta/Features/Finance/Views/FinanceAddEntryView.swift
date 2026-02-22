//
//  FinanceAddEntryView.swift
//  sistema_uchta
//

import SwiftUI

struct FinanceAddEntryView: View {
    let isIncome: Bool
    let onSave: (Decimal, Date, String) -> Void
    let onCancel: () -> Void

    @State private var amount: Decimal = 0
    @State private var date: Date = Date()
    @State private var comment: String = ""

    var body: some View {
        Form {
            Text(isIncome ? NSLocalizedString("finance.add_income", comment: "") : NSLocalizedString("finance.add_expense", comment: ""))
                .font(.headline)
            TextField(NSLocalizedString("finance.amount", comment: ""), value: $amount, format: .number)
            DatePicker(NSLocalizedString("finance.date", comment: ""), selection: $date, displayedComponents: .date)
            TextField(NSLocalizedString("finance.comment", comment: ""), text: $comment)
        }
        .formStyle(.grouped)
        .frame(minWidth: 320, minHeight: 220)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(NSLocalizedString("common.cancel", comment: "")) { onCancel() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button(NSLocalizedString("common.save", comment: "")) {
                    onSave(amount, date, comment)
                }
            }
        }
    }
}
