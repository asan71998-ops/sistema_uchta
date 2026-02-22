//
//  WarehouseOperationEntity+CoreDataProperties.swift
//  sistema_uchta
//

import Foundation
import CoreData

extension WarehouseOperationEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<WarehouseOperationEntity> {
        NSFetchRequest<WarehouseOperationEntity>(entityName: "WarehouseOperation")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var operationType: String?
    @NSManaged public var productId: UUID?
    @NSManaged public var quantity: NSDecimalNumber?
    @NSManaged public var documentNumber: String?
    @NSManaged public var comment: String?
    @NSManaged public var createdAt: Date?
    @NSManaged public var fromWarehouseId: UUID?
    @NSManaged public var toWarehouseId: UUID?
}

extension WarehouseOperationEntity: Identifiable {}
