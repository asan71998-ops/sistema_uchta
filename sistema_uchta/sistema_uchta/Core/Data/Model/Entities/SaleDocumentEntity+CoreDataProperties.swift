//
//  SaleDocumentEntity+CoreDataProperties.swift
//  sistema_uchta
//

import Foundation
import CoreData

extension SaleDocumentEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<SaleDocumentEntity> {
        NSFetchRequest<SaleDocumentEntity>(entityName: "SaleDocument")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var number: String?
    @NSManaged public var status: String?
    @NSManaged public var totalAmount: NSDecimalNumber?
    @NSManaged public var customerId: UUID?
    @NSManaged public var createdAt: Date?
    @NSManaged public var updatedAt: Date?
}

extension SaleDocumentEntity: Identifiable {}
