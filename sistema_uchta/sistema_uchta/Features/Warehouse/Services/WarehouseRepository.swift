//
//  WarehouseRepository.swift
//  sistema_uchta
//

import CoreData
import Foundation

final class WarehouseRepository {

    private let context: NSManagedObjectContext
    private let productRepo: ProductRepository

    init(context: NSManagedObjectContext = CoreDataStack.shared.viewContext) {
        self.context = context
        self.productRepo = ProductRepository(context: context)
    }

    func fetchAll() throws -> [WarehouseOperationItem] {
        let request = WarehouseOperationEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \WarehouseOperationEntity.createdAt, ascending: false)]
        let entities = try context.fetch(request)
        return entities.compactMap { item(from: $0) }
    }

    func receipt(productId: UUID, quantity: Decimal, documentNumber: String, comment: String) throws {
        guard var product = try productRepo.fetch(by: productId) else {
            throw NSError(domain: "Warehouse", code: 404, userInfo: [NSLocalizedDescriptionKey: "Товар не найден"])
        }
        let current = product.quantity?.asDecimal ?? 0
        _ = try productRepo.update(id: productId, quantity: current + quantity)
        let op = WarehouseOperationEntity(context: context)
        op.id = UUID()
        op.operationType = "in"
        op.productId = productId
        op.quantity = NSDecimalNumber(decimal: quantity)
        op.documentNumber = documentNumber
        op.comment = comment
        op.createdAt = Date()
        try context.save()
    }

    func writeOff(productId: UUID, quantity: Decimal, documentNumber: String, comment: String) throws {
        guard var product = try productRepo.fetch(by: productId) else {
            throw NSError(domain: "Warehouse", code: 404, userInfo: [NSLocalizedDescriptionKey: "Товар не найден"])
        }
        let current = product.quantity?.asDecimal ?? 0
        guard current >= quantity else {
            throw NSError(domain: "Warehouse", code: -1, userInfo: [NSLocalizedDescriptionKey: "Недостаточно остатка"])
        }
        _ = try productRepo.update(id: productId, quantity: current - quantity)
        let op = WarehouseOperationEntity(context: context)
        op.id = UUID()
        op.operationType = "out"
        op.productId = productId
        op.quantity = NSDecimalNumber(decimal: quantity)
        op.documentNumber = documentNumber
        op.comment = comment
        op.createdAt = Date()
        try context.save()
    }

    func transfer(productId: UUID, quantity: Decimal, documentNumber: String, comment: String) throws {
        guard var product = try productRepo.fetch(by: productId) else {
            throw NSError(domain: "Warehouse", code: 404, userInfo: [NSLocalizedDescriptionKey: "Товар не найден"])
        }
        let current = product.quantity?.asDecimal ?? 0
        guard current >= quantity else {
            throw NSError(domain: "Warehouse", code: -1, userInfo: [NSLocalizedDescriptionKey: "Недостаточно остатка"])
        }
        _ = try productRepo.update(id: productId, quantity: current - quantity)
        let op = WarehouseOperationEntity(context: context)
        op.id = UUID()
        op.operationType = "transfer"
        op.productId = productId
        op.quantity = NSDecimalNumber(decimal: quantity)
        op.documentNumber = documentNumber
        op.comment = comment
        op.createdAt = Date()
        try context.save()
    }

    private func item(from e: WarehouseOperationEntity) -> WarehouseOperationItem? {
        guard let id = e.id, let type = e.operationType, let productId = e.productId,
              let qty = e.quantity?.asDecimal, let createdAt = e.createdAt else { return nil }
        let name = (try? productRepo.fetch(by: productId))?.name ?? ""
        return WarehouseOperationItem(
            id: id,
            operationType: type,
            productId: productId,
            productName: name,
            quantity: qty,
            documentNumber: e.documentNumber ?? "",
            comment: e.comment ?? "",
            createdAt: createdAt
        )
    }
}
