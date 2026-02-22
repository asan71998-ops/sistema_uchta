//
//  CustomerEntity+CoreDataProperties.swift
//  sistema_uchta
//

import Foundation
import CoreData

extension CustomerEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<CustomerEntity> {
        NSFetchRequest<CustomerEntity>(entityName: "Customer")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var name: String?
    @NSManaged public var phone: String?
    @NSManaged public var email: String?
    @NSManaged public var inn: String?
    @NSManaged public var address: String?
    @NSManaged public var createdAt: Date?
    @NSManaged public var updatedAt: Date?
    @NSManaged public var softDeleted: Bool
}

