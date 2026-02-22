//
//  ProductHistoryEntryEntity+CoreDataProperties.swift
//  sistema_uchta
//

import Foundation
import CoreData

extension ProductHistoryEntryEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<ProductHistoryEntryEntity> {
        NSFetchRequest<ProductHistoryEntryEntity>(entityName: "ProductHistoryEntry")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var productId: UUID?
    @NSManaged public var changedAt: Date?
    @NSManaged public var fieldName: String?
    @NSManaged public var oldValue: String?
    @NSManaged public var newValue: String?
    @NSManaged public var changeType: String?
    @NSManaged public var product: ProductEntity?
}

extension ProductHistoryEntryEntity: Identifiable {}
