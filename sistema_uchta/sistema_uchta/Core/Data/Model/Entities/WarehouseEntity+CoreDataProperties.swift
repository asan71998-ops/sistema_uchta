//
//  WarehouseEntity+CoreDataProperties.swift
//  sistema_uchta
//

import Foundation
import CoreData

extension WarehouseEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<WarehouseEntity> {
        NSFetchRequest<WarehouseEntity>(entityName: "Warehouse")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var name: String?
    @NSManaged public var address: String?
    @NSManaged public var createdAt: Date?
    @NSManaged public var updatedAt: Date?
    @NSManaged public var softDeleted: Bool
}
