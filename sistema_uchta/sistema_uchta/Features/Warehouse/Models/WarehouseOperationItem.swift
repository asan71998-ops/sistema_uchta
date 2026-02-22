//
//  WarehouseOperationItem.swift
//  sistema_uchta
//

import Foundation

struct WarehouseOperationItem: Identifiable {
    var id: UUID
    var operationType: String  // "in", "out", "transfer"
    var productId: UUID
    var productName: String
    var quantity: Decimal
    var documentNumber: String
    var comment: String
    var createdAt: Date
}
