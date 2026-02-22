//
//  FinancialEntryItem.swift
//  sistema_uchta
//

import Foundation

struct FinancialEntryItem: Identifiable {
    var id: UUID
    var type: String  // "income", "expense"
    var amount: Decimal
    var date: Date
    var comment: String
    var createdAt: Date

    static func from(_ entity: FinancialEntryEntity) -> FinancialEntryItem? {
        guard let id = entity.id, let type = entity.type,
              let amount = entity.amount?.asDecimal, let date = entity.date else { return nil }
        return FinancialEntryItem(
            id: id,
            type: type,
            amount: amount,
            date: date,
            comment: entity.comment ?? "",
            createdAt: entity.createdAt ?? Date()
        )
    }
}
