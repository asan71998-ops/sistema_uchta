//
//  SaleDocumentFormViewModel.swift
//  sistema_uchta
//

import Foundation
import SwiftUI

@MainActor
final class SaleDocumentFormViewModel: ObservableObject {

    @Published var customerId: UUID?
    @Published var lineItems: [SaleDocumentLineItem] = []
    @Published var errorMessage: String?
    @Published var savedDocumentId: UUID?

    var totalAmount: Decimal {
        lineItems.reduce(0) { $0 + $1.amount }
    }

    private let documentId: UUID?
    private let repository = SaleRepository()
    private let productRepo = ProductRepository()
    private var loaded = false

    init(documentId: UUID?) {
        self.documentId = documentId
    }

    var products: [ProductItem] { (try? productRepo.fetchAll()) ?? [] }
    private let customerRepo = CustomerRepository()
    var customers: [CustomerItem] { (try? customerRepo.fetchAll()) ?? [] }

    func loadIfNeeded() {
        guard !loaded, let id = documentId else { loaded = true; return }
        loaded = true
        guard let doc = try? repository.fetchDocument(id: id) else { return }
        customerId = doc.doc.customerId
        lineItems = doc.items
    }

    func addLine(product: ProductItem) {
        let line = SaleDocumentLineItem(
            id: UUID(),
            productId: product.id,
            productName: product.name,
            quantity: 1,
            unitPrice: product.salePrice,
            amount: product.salePrice
        )
        lineItems.append(line)
    }

    func updateQuantity(at index: Int, quantity: Decimal) {
        guard index >= 0, index < lineItems.count else { return }
        var line = lineItems[index]
        line.quantity = quantity
        line.amount = line.unitPrice * quantity
        lineItems[index] = line
    }

    func updatePrice(at index: Int, unitPrice: Decimal) {
        guard index >= 0, index < lineItems.count else { return }
        var line = lineItems[index]
        line.unitPrice = unitPrice
        line.amount = line.quantity * unitPrice
        lineItems[index] = line
    }

    func removeLine(at index: Int) {
        guard index >= 0, index < lineItems.count else { return }
        lineItems.remove(at: index)
    }

    func save() {
        errorMessage = nil
        do {
            if let id = documentId {
                try repository.updateDraft(id: id, customerId: customerId, items: lineItems)
                savedDocumentId = id
            } else {
                let id = try repository.createDraft(customerId: customerId, items: lineItems)
                savedDocumentId = id
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
