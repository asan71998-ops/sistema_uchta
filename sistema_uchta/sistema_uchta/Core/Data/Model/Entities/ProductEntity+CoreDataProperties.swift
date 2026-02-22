//
//  ProductEntity+CoreDataProperties.swift
//  sistema_uchta
//

import Foundation
import CoreData

extension ProductEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<ProductEntity> {
        NSFetchRequest<ProductEntity>(entityName: "Product")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var name: String?
    @NSManaged public var sku: String?
    @NSManaged public var category: String?
    @NSManaged public var purchasePrice: NSDecimalNumber?
    @NSManaged public var salePrice: NSDecimalNumber?
    @NSManaged public var quantity: NSDecimalNumber?
    @NSManaged public var unit: String?
    @NSManaged public var barcode: String?
    @NSManaged public var okpd2: String?
    @NSManaged public var warehouseId: UUID?
    @NSManaged public var createdAt: Date?
    @NSManaged public var updatedAt: Date?
    @NSManaged public var softDeleted: Bool
    @NSManaged public var historyEntries: NSSet?
}


extension ProductEntity {
    @objc(addHistoryEntriesObject:)
    @NSManaged public func addToHistoryEntries(_ value: ProductHistoryEntryEntity)
    @objc(removeHistoryEntriesObject:)
    @NSManaged public func removeFromHistoryEntries(_ value: ProductHistoryEntryEntity)
    @objc(addHistoryEntries:)
    @NSManaged public func addToHistoryEntries(_ values: NSSet)
    @objc(removeHistoryEntries:)
    @NSManaged public func removeFromHistoryEntries(_ values: NSSet)
}
