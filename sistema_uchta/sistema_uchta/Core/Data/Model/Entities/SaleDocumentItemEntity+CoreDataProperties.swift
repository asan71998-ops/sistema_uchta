//
//  SaleDocumentItemEntity+CoreDataProperties.swift
//  sistema_uchta
//

import Foundation
import CoreData

extension SaleDocumentItemEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<SaleDocumentItemEntity> {
        NSFetchRequest<SaleDocumentItemEntity>(entityName: "SaleDocumentItem")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var saleDocumentId: UUID?
    @NSManaged public var productId: UUID?
    @NSManaged public var quantity: NSDecimalNumber?
    @NSManaged public var unitPrice: NSDecimalNumber?
    @NSManaged public var amount: NSDecimalNumber?
}

extension SaleDocumentItemEntity: Identifiable {}
