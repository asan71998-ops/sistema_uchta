//
//  FinancialEntryEntity+CoreDataProperties.swift
//  sistema_uchta
//

import Foundation
import CoreData

extension FinancialEntryEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<FinancialEntryEntity> {
        NSFetchRequest<FinancialEntryEntity>(entityName: "FinancialEntry")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var type: String?
    @NSManaged public var amount: NSDecimalNumber?
    @NSManaged public var date: Date?
    @NSManaged public var comment: String?
    @NSManaged public var createdAt: Date?
}

extension FinancialEntryEntity: Identifiable {}
