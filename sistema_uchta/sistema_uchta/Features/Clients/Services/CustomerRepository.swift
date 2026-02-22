//
//  CustomerRepository.swift
//  sistema_uchta
//

import CoreData
import Foundation

struct CustomerPurchaseRecord: Identifiable {
    var id: UUID
    var documentNumber: String
    var date: Date
    var totalAmount: Decimal
}

final class CustomerRepository {

    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext = CoreDataStack.shared.viewContext) {
        self.context = context
    }

    func fetchAll(search: String = "") throws -> [CustomerItem] {
        let request = CustomerEntity.fetchRequest()
        request.predicate = NSPredicate(format: "softDeleted == NO")
        request.sortDescriptors = [NSSortDescriptor(keyPath: \CustomerEntity.name, ascending: true)]

        if !search.isEmpty {
            let p = NSPredicate(
                format: "name CONTAINS[cd] %@ OR phone CONTAINS[cd] %@ OR email CONTAINS[cd] %@ OR inn CONTAINS[cd] %@",
                search, search, search, search
            )
            request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [request.predicate!, p])
        }

        let entities = try context.fetch(request)
        return entities.compactMap(CustomerItem.from)
    }

    func fetch(by id: UUID) throws -> CustomerEntity? {
        let request = CustomerEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        request.fetchLimit = 1
        return try context.fetch(request).first
    }

    func create(name: String, phone: String, email: String, inn: String, address: String) throws -> CustomerItem {
        let entity = CustomerEntity(context: context)
        let id = UUID()
        let now = Date()
        entity.id = id
        entity.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        entity.phone = phone.trimmingCharacters(in: .whitespacesAndNewlines)
        entity.email = email.trimmingCharacters(in: .whitespacesAndNewlines)
        entity.inn = inn.trimmingCharacters(in: .whitespacesAndNewlines)
        entity.address = address.trimmingCharacters(in: .whitespacesAndNewlines)
        entity.createdAt = now
        entity.updatedAt = now
        entity.softDeleted = false
        try context.save()
        return CustomerItem.from(entity)!
    }

    func update(id: UUID, name: String?, phone: String?, email: String?, inn: String?, address: String?) throws -> CustomerItem {
        guard let entity = try fetch(by: id) else {
            throw NSError(domain: "CustomerRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "Клиент не найден"])
        }
        if let v = name { entity.name = v }
        if let v = phone { entity.phone = v }
        if let v = email { entity.email = v }
        if let v = inn { entity.inn = v }
        if let v = address { entity.address = v }
        entity.updatedAt = Date()
        try context.save()
        return CustomerItem.from(entity)!
    }

    func delete(id: UUID) throws {
        guard let entity = try fetch(by: id) else { return }
        entity.softDeleted = true
        entity.updatedAt = Date()
        try context.save()
    }

    func purchaseHistory(customerId: UUID) throws -> [CustomerPurchaseRecord] {
        let request = SaleDocumentEntity.fetchRequest()
        request.predicate = NSPredicate(format: "customerId == %@ AND status == %@", customerId as CVarArg, "posted")
        request.sortDescriptors = [NSSortDescriptor(keyPath: \SaleDocumentEntity.createdAt, ascending: false)]
        let docs = try context.fetch(request)
        return docs.compactMap { doc in
            guard let id = doc.id, let number = doc.number, let date = doc.createdAt, let total = doc.totalAmount else { return nil }
            return CustomerPurchaseRecord(id: id, documentNumber: number, date: date, totalAmount: total.asDecimal)
        }
    }
}
