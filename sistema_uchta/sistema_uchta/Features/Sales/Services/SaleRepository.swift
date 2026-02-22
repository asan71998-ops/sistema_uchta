//
//  SaleRepository.swift
//  sistema_uchta
//

import CoreData
import Foundation

final class SaleRepository {

    private let context: NSManagedObjectContext
    private let productRepo: ProductRepository
    private let numberKey = "sistema_uchta_sale_next_number"

    init(context: NSManagedObjectContext = CoreDataStack.shared.viewContext) {
        self.context = context
        self.productRepo = ProductRepository(context: context)
    }

    func nextDocumentNumber() -> String {
        let n = UserDefaults.standard.integer(forKey: numberKey)
        UserDefaults.standard.set(n + 1, forKey: numberKey)
        return "\(max(1, n + 1))"
    }

    func fetchAll() throws -> [SaleDocumentSummary] {
        let request = SaleDocumentEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \SaleDocumentEntity.createdAt, ascending: false)]
        let entities = try context.fetch(request)
        return entities.compactMap { e in summary(from: e) }
    }

    func fetchDocument(id: UUID) throws -> (doc: SaleDocumentEntity, items: [SaleDocumentLineItem])? {
        guard let doc = try fetchDoc(by: id) else { return nil }
        let itemsRequest = SaleDocumentItemEntity.fetchRequest()
        itemsRequest.predicate = NSPredicate(format: "saleDocumentId == %@", id as CVarArg)
        itemsRequest.sortDescriptors = [NSSortDescriptor(keyPath: \SaleDocumentItemEntity.id, ascending: true)]
        let itemEntities = try context.fetch(itemsRequest)
        var lines: [SaleDocumentLineItem] = []
        for ie in itemEntities {
            guard let lineId = ie.id, let productId = ie.productId,
                  let qty = ie.quantity?.asDecimal, let price = ie.unitPrice?.asDecimal,
                  let amount = ie.amount?.asDecimal else { continue }
            let name = (try? productRepo.fetch(by: productId))?.name ?? ""
            lines.append(SaleDocumentLineItem(id: lineId, productId: productId, productName: name, quantity: qty, unitPrice: price, amount: amount))
        }
        return (doc, lines)
    }

    func createDraft(customerId: UUID?, items: [SaleDocumentLineItem]) throws -> UUID {
        let doc = SaleDocumentEntity(context: context)
        let id = UUID()
        let now = Date()
        doc.id = id
        doc.number = nextDocumentNumber()
        doc.status = "draft"
        doc.totalAmount = 0
        doc.customerId = customerId
        doc.createdAt = now
        doc.updatedAt = now
        var total: Decimal = 0
        for line in items {
            let e = SaleDocumentItemEntity(context: context)
            e.id = UUID()
            e.saleDocumentId = id
            e.productId = line.productId
            e.quantity = NSDecimalNumber(decimal: line.quantity)
            e.unitPrice = NSDecimalNumber(decimal: line.unitPrice)
            e.amount = NSDecimalNumber(decimal: line.amount)
            total += line.amount
        }
        doc.totalAmount = NSDecimalNumber(decimal: total)
        try context.save()
        return id
    }

    func updateDraft(id: UUID, customerId: UUID?, items: [SaleDocumentLineItem]) throws {
        guard let doc = try fetchDoc(by: id), doc.status == "draft" else { return }
        doc.customerId = customerId
        doc.updatedAt = Date()
        let itemsRequest = SaleDocumentItemEntity.fetchRequest()
        itemsRequest.predicate = NSPredicate(format: "saleDocumentId == %@", id as CVarArg)
        let existing = try context.fetch(itemsRequest)
        for e in existing { context.delete(e) }
        var total: Decimal = 0
        for line in items {
            let e = SaleDocumentItemEntity(context: context)
            e.id = UUID()
            e.saleDocumentId = id
            e.productId = line.productId
            e.quantity = NSDecimalNumber(decimal: line.quantity)
            e.unitPrice = NSDecimalNumber(decimal: line.unitPrice)
            e.amount = NSDecimalNumber(decimal: line.amount)
            total += line.amount
        }
        doc.totalAmount = NSDecimalNumber(decimal: total)
        try context.save()
    }

    func postDocument(id: UUID) throws {
        guard let doc = try fetchDoc(by: id), doc.status == "draft" else { return }
        let itemsRequest = SaleDocumentItemEntity.fetchRequest()
        itemsRequest.predicate = NSPredicate(format: "saleDocumentId == %@", id as CVarArg)
        let itemEntities = try context.fetch(itemsRequest)
        for ie in itemEntities {
            guard let productId = ie.productId, let qty = ie.quantity?.asDecimal,
                  var product = try productRepo.fetch(by: productId) else { continue }
            let current = product.quantity?.asDecimal ?? 0
            let newQty = current - qty
            if newQty < 0 { throw NSError(domain: "SaleRepository", code: -1, userInfo: [NSLocalizedDescriptionKey: "Недостаточно остатка товара: \(product.name ?? "")"]) }
            _ = try productRepo.update(id: productId, quantity: newQty)
        }
        doc.status = "posted"
        doc.updatedAt = Date()
        let total = doc.totalAmount?.asDecimal ?? 0
        let fin = FinancialEntryEntity(context: context)
        fin.id = UUID()
        fin.type = "income"
        fin.amount = NSDecimalNumber(decimal: total)
        fin.date = Date()
        fin.comment = "Продажа №\(doc.number ?? "")"
        fin.createdAt = Date()
        try context.save()
    }

    func cancelDocument(id: UUID) throws {
        guard let doc = try fetchDoc(by: id) else { return }
        doc.status = "cancelled"
        doc.updatedAt = Date()
        try context.save()
    }

    func deleteDraft(id: UUID) throws {
        guard let doc = try fetchDoc(by: id), doc.status == "draft" else { return }
        let itemsRequest = SaleDocumentItemEntity.fetchRequest()
        itemsRequest.predicate = NSPredicate(format: "saleDocumentId == %@", id as CVarArg)
        for e in try context.fetch(itemsRequest) { context.delete(e) }
        context.delete(doc)
        try context.save()
    }

    private func fetchDoc(by id: UUID) throws -> SaleDocumentEntity? {
        let request = SaleDocumentEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        request.fetchLimit = 1
        return try context.fetch(request).first
    }

    private func summary(from e: SaleDocumentEntity) -> SaleDocumentSummary? {
        guard let id = e.id, let number = e.number, let status = e.status else { return nil }
        var customerName: String?
        if let cid = e.customerId {
            customerName = (try? CustomerRepository(context: context).fetch(by: cid))?.name
        }
        return SaleDocumentSummary(
            id: id,
            number: number,
            status: status,
            totalAmount: e.totalAmount?.asDecimal ?? 0,
            customerId: e.customerId,
            customerName: customerName,
            createdAt: e.createdAt ?? Date(),
            updatedAt: e.updatedAt ?? Date()
        )
    }
}
