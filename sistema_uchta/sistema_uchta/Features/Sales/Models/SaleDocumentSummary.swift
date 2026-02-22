//
//  SaleDocumentSummary.swift
//  sistema_uchta
//

import Foundation

struct SaleDocumentSummary: Identifiable {
    var id: UUID
    var number: String
    var status: String
    var totalAmount: Decimal
    var customerId: UUID?
    var customerName: String?
    var createdAt: Date
    var updatedAt: Date
}

struct SaleDocumentLineItem: Identifiable, Equatable {
    var id: UUID
    var productId: UUID
    var productName: String
    var quantity: Decimal
    var unitPrice: Decimal
    var amount: Decimal
}
