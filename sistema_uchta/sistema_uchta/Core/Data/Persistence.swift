//
//  Persistence.swift
//  sistema_uchta
//
//  Первый запуск: seed-данные. Сохранение контекста.
//

import CoreData
import Foundation

enum Persistence {

    private static let didSeedKey = "sistema_uchta_didSeed"

    /// Вызывать при запуске приложения. Добавляет seed-данные при первом запуске.
    static func seedIfNeeded(context: NSManagedObjectContext) {
        guard !UserDefaults.standard.bool(forKey: didSeedKey) else { return }
        let defaultWarehouseId = seedWarehouses(context: context)
        seedProducts(context: context, defaultWarehouseId: defaultWarehouseId)
        seedCustomers(context: context)
        UserDefaults.standard.set(true, forKey: didSeedKey)
        try? context.save()
    }

    /// Создаёт склад по умолчанию, возвращает его id.
    private static func seedWarehouses(context: NSManagedObjectContext) -> UUID? {
        let e = WarehouseEntity(context: context)
        let id = UUID()
        let now = Date()
        e.id = id
        e.name = "Основной склад"
        e.address = ""
        e.createdAt = now
        e.updatedAt = now
        e.softDeleted = false
        try? context.save()
        return id
    }

    private static func seedProducts(context: NSManagedObjectContext, defaultWarehouseId: UUID?) {
        let units = ["шт", "кг", "л", "упак"]
        let categories = ["Электроника", "Офис", "Хозтовары", "Продукты"]
        let names = [
            ("Ноутбук", "NB-001", "Электроника", 50000, 75000),
            ("Мышь USB", "M-002", "Электроника", 300, 599),
            ("Клавиатура", "KB-003", "Электроника", 800, 1499),
            ("Бумага A4", "P-004", "Офис", 200, 350),
            ("Ручка шариковая", "P-005", "Офис", 15, 35),
            ("Степлер", "S-006", "Офис", 150, 299),
            ("Моющее средство", "C-007", "Хозтовары", 80, 159),
            ("Вода 5л", "W-008", "Продукты", 40, 89)
        ]
        let now = Date()
        for (name, sku, category, purchase, sale) in names {
            let e = ProductEntity(context: context)
            e.id = UUID()
            e.name = name
            e.sku = sku
            e.category = category
            e.purchasePrice = NSDecimalNumber(value: purchase)
            e.salePrice = NSDecimalNumber(value: sale)
            e.quantity = NSDecimalNumber(value: Int.random(in: 10...100))
            e.unit = units.randomElement()
            e.warehouseId = defaultWarehouseId
            e.createdAt = now
            e.updatedAt = now
            e.softDeleted = false
        }
    }

    private static func seedCustomers(context: NSManagedObjectContext) {
        let customers: [(String, String, String, String)] = [
            ("ООО Ромашка", "+7 (495) 111-22-33", "romashka@example.com", "7707123456"),
            ("Иванов И.И.", "+7 (495) 222-33-44", "ivanov@example.com", ""),
            ("Петров П.П.", "+7 (495) 333-44-55", "petrov@example.com", "77079876543")
        ]
        let now = Date()
        for (name, phone, email, inn) in customers {
            let e = CustomerEntity(context: context)
            e.id = UUID()
            e.name = name
            e.phone = phone
            e.email = email
            e.inn = inn
            e.address = ""
            e.createdAt = now
            e.updatedAt = now
            e.softDeleted = false
        }
    }
}
