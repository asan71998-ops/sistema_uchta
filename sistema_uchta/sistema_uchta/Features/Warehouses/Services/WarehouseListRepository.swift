//
//  WarehouseListRepository.swift
//  sistema_uchta
//
//  CRUD справочника складов.
//

import CoreData
import Foundation

final class WarehouseListRepository {

    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext = CoreDataStack.shared.viewContext) {
        self.context = context
    }

    func fetchAll() throws -> [WarehouseItem] {
        let request = WarehouseEntity.fetchRequest()
        request.predicate = NSPredicate(format: "softDeleted == NO")
        request.sortDescriptors = [NSSortDescriptor(keyPath: \WarehouseEntity.name, ascending: true)]
        let entities = try context.fetch(request)
        return entities.compactMap(WarehouseItem.from)
    }

    func fetch(by id: UUID) throws -> WarehouseEntity? {
        let request = WarehouseEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        request.fetchLimit = 1
        return try context.fetch(request).first
    }

    func create(name: String, address: String) throws -> WarehouseItem {
        let entity = WarehouseEntity(context: context)
        let id = UUID()
        let now = Date()
        entity.id = id
        entity.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        entity.address = address.trimmingCharacters(in: .whitespacesAndNewlines)
        entity.createdAt = now
        entity.updatedAt = now
        entity.softDeleted = false
        try context.save()
        return WarehouseItem.from(entity)!
    }

    func update(id: UUID, name: String?, address: String?) throws -> WarehouseItem {
        guard let entity = try fetch(by: id) else {
            throw NSError(domain: "WarehouseListRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "Склад не найден"])
        }
        if let v = name { entity.name = v }
        if let v = address { entity.address = v }
        entity.updatedAt = Date()
        try context.save()
        return WarehouseItem.from(entity)!
    }

    func delete(id: UUID) throws {
        guard let entity = try fetch(by: id) else { return }
        entity.softDeleted = true
        entity.updatedAt = Date()
        try context.save()
    }
}
