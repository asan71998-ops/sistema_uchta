//
//  ProductHistoryItem.swift
//  sistema_uchta
//

import Foundation

struct ProductHistoryItem: Identifiable {
    var id: UUID
    var productId: UUID
    var changedAt: Date
    var fieldName: String
    var oldValue: String
    var newValue: String
    var changeType: String

    static func from(_ entity: ProductHistoryEntryEntity) -> ProductHistoryItem? {
        guard let id = entity.id,
              let productId = entity.productId,
              let changedAt = entity.changedAt,
              let fieldName = entity.fieldName,
              let changeType = entity.changeType else { return nil }
        return ProductHistoryItem(
            id: id,
            productId: productId,
            changedAt: changedAt,
            fieldName: fieldName,
            oldValue: entity.oldValue ?? "",
            newValue: entity.newValue ?? "",
            changeType: changeType
        )
    }
}
