//
//  FinancialRepository.swift
//  sistema_uchta
//

import CoreData
import Foundation

final class FinancialRepository {

    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext = CoreDataStack.shared.viewContext) {
        self.context = context
    }

    func fetchAll(from startDate: Date? = nil, to endDate: Date? = nil) throws -> [FinancialEntryItem] {
        let request = FinancialEntryEntity.fetchRequest()
        var predicates: [NSPredicate] = []
        if let start = startDate {
            predicates.append(NSPredicate(format: "date >= %@", start as NSDate))
        }
        if let end = endDate {
            predicates.append(NSPredicate(format: "date <= %@", end as NSDate))
        }
        if !predicates.isEmpty {
            request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: predicates)
        }
        request.sortDescriptors = [NSSortDescriptor(keyPath: \FinancialEntryEntity.date, ascending: false)]
        let entities = try context.fetch(request)
        return entities.compactMap(FinancialEntryItem.from)
    }

    func addIncome(amount: Decimal, date: Date, comment: String) throws {
        let e = FinancialEntryEntity(context: context)
        e.id = UUID()
        e.type = "income"
        e.amount = NSDecimalNumber(decimal: amount)
        e.date = date
        e.comment = comment
        e.createdAt = Date()
        try context.save()
    }

    func addExpense(amount: Decimal, date: Date, comment: String) throws {
        let e = FinancialEntryEntity(context: context)
        e.id = UUID()
        e.type = "expense"
        e.amount = NSDecimalNumber(decimal: amount)
        e.date = date
        e.comment = comment
        e.createdAt = Date()
        try context.save()
    }

    func delete(id: UUID) throws {
        let request = FinancialEntryEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        request.fetchLimit = 1
        if let e = try context.fetch(request).first {
            context.delete(e)
            try context.save()
        }
    }

    func totals(from start: Date, to end: Date) throws -> (income: Decimal, expense: Decimal) {
        let request = FinancialEntryEntity.fetchRequest()
        request.predicate = NSPredicate(format: "date >= %@ AND date <= %@", start as NSDate, end as NSDate)
        request.propertiesToFetch = ["type", "amount"]
        let entities = try context.fetch(request)
        var income: Decimal = 0, expense: Decimal = 0
        for e in entities {
            let amt = e.amount?.asDecimal ?? 0
            if e.type == "income" { income += amt }
            else if e.type == "expense" { expense += amt }
        }
        return (income, expense)
    }
}
