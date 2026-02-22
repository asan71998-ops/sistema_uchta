//
//  ProductRepository.swift
//  sistema_uchta
//
//  CRUD и история изменений товаров.
//

import CoreData
import Foundation

final class ProductRepository {

    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext = CoreDataStack.shared.viewContext) {
        self.context = context
    }

    func fetchAll(search: String = "", category: String? = nil) throws -> [ProductItem] {
        let request = ProductEntity.fetchRequest()
        request.predicate = NSPredicate(format: "softDeleted == NO")
        request.sortDescriptors = [NSSortDescriptor(keyPath: \ProductEntity.name, ascending: true)]

        if !search.isEmpty {
            let searchPredicate = NSPredicate(
                format: "name CONTAINS[cd] %@ OR sku CONTAINS[cd] %@ OR category CONTAINS[cd] %@ OR barcode CONTAINS[cd] %@",
                search, search, search, search
            )
            request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
                request.predicate!,
                searchPredicate
            ])
        }
        if let cat = category, !cat.isEmpty {
            let catPredicate = NSPredicate(format: "category == %@", cat)
            request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
                request.predicate!,
                catPredicate
            ])
        }

        let entities = try context.fetch(request)
        let whMap = (try? WarehouseListRepository(context: context).fetchAll()).map { Dictionary(uniqueKeysWithValues: $0.map { ($0.id, $0.name) }) } ?? [:]
        return entities.compactMap { e in
            ProductItem.from(e, warehouseName: e.warehouseId.flatMap { whMap[$0] })
        }
    }

    func fetch(by id: UUID) throws -> ProductEntity? {
        let request = ProductEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        request.fetchLimit = 1
        return try context.fetch(request).first
    }

    func create(
        name: String,
        sku: String,
        category: String,
        purchasePrice: Decimal,
        salePrice: Decimal,
        quantity: Decimal,
        unit: String,
        barcode: String? = nil,
        okpd2: String? = nil,
        warehouseId: UUID? = nil
    ) throws -> ProductItem {
        let entity = ProductEntity(context: context)
        let id = UUID()
        let now = Date()
        entity.id = id
        entity.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        entity.sku = sku.trimmingCharacters(in: .whitespacesAndNewlines)
        entity.category = category.trimmingCharacters(in: .whitespacesAndNewlines)
        entity.purchasePrice = NSDecimalNumber(decimal: purchasePrice)
        entity.salePrice = NSDecimalNumber(decimal: salePrice)
        entity.quantity = NSDecimalNumber(decimal: quantity)
        entity.unit = unit.isEmpty ? "шт" : unit
        entity.barcode = barcode?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false ? barcode : nil
        entity.okpd2 = okpd2?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false ? okpd2 : nil
        entity.warehouseId = warehouseId
        entity.createdAt = now
        entity.updatedAt = now
        entity.softDeleted = false
        addHistoryEntry(entity: entity, changeType: "create", fieldName: "created", oldValue: "", newValue: name)
        try context.save()
        let whName = warehouseId.flatMap { try? WarehouseListRepository(context: context).fetch(by: $0)?.name }
        return ProductItem.from(entity, warehouseName: whName)!
    }

    func update(
        id: UUID,
        name: String? = nil,
        sku: String? = nil,
        category: String? = nil,
        purchasePrice: Decimal? = nil,
        salePrice: Decimal? = nil,
        quantity: Decimal? = nil,
        unit: String? = nil,
        barcode: String? = nil,
        okpd2: String? = nil,
        warehouseId: UUID? = nil
    ) throws -> ProductItem {
        guard let entity = try fetch(by: id) else {
            throw NSError(domain: "ProductRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "Product not found"])
        }
        let now = Date()
        if let v = name, v != entity.name {
            addHistoryEntry(entity: entity, changeType: "update", fieldName: "name", oldValue: entity.name ?? "", newValue: v)
            entity.name = v
        }
        if let v = sku { entity.sku = v }
        if let v = category { entity.category = v }
        if let v = purchasePrice { entity.purchasePrice = NSDecimalNumber(decimal: v) }
        if let v = salePrice { entity.salePrice = NSDecimalNumber(decimal: v) }
        if let v = quantity { entity.quantity = NSDecimalNumber(decimal: v) }
        if let v = unit { entity.unit = v }
        if let v = barcode { entity.barcode = v.isEmpty ? nil : v }
        if let v = okpd2 { entity.okpd2 = v.isEmpty ? nil : v }
        if let v = warehouseId { entity.warehouseId = v }
        entity.updatedAt = now
        try context.save()
        let whName = entity.warehouseId.flatMap { try? WarehouseListRepository(context: context).fetch(by: $0)?.name }
        return ProductItem.from(entity, warehouseName: whName)!
    }

    func delete(id: UUID) throws {
        guard let entity = try fetch(by: id) else { return }
        entity.softDeleted = true
        entity.updatedAt = Date()
        addHistoryEntry(entity: entity, changeType: "delete", fieldName: "deleted", oldValue: entity.name ?? "", newValue: "")
        try context.save()
    }

    func history(productId: UUID) throws -> [ProductHistoryItem] {
        let request = ProductHistoryEntryEntity.fetchRequest()
        request.predicate = NSPredicate(format: "productId == %@", productId as CVarArg)
        request.sortDescriptors = [NSSortDescriptor(keyPath: \ProductHistoryEntryEntity.changedAt, ascending: false)]
        let entities = try context.fetch(request)
        return entities.compactMap(ProductHistoryItem.from)
    }

    private func addHistoryEntry(entity: ProductEntity, changeType: String, fieldName: String, oldValue: String, newValue: String) {
        let entry = ProductHistoryEntryEntity(context: context)
        entry.id = UUID()
        entry.productId = entity.id
        entry.product = entity
        entry.changedAt = Date()
        entry.fieldName = fieldName
        entry.oldValue = oldValue
        entry.newValue = newValue
        entry.changeType = changeType
    }

    func allCategories() throws -> [String] {
        let request = NSFetchRequest<NSDictionary>(entityName: "Product")
        request.resultType = .dictionaryResultType
        request.propertiesToFetch = ["category"]
        request.returnsDistinctResults = true
        request.predicate = NSPredicate(format: "softDeleted == NO")
        let results = try context.fetch(request)
        return results.compactMap { $0["category"] as? String }.filter { !$0.isEmpty }.sorted()
    }
}
