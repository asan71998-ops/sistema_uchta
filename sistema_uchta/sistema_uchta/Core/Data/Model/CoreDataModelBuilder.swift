//
//  CoreDataModelBuilder.swift
//  sistema_uchta
//
//  Программатическое построение Core Data модели.
//

import CoreData

enum CoreDataModelBuilder {

    static func buildModel() -> NSManagedObjectModel {
        let model = NSManagedObjectModel()

        // --- Product ---
        let productEntity = NSEntityDescription()
        productEntity.name = "Product"
        productEntity.managedObjectClassName = NSStringFromClass(ProductEntity.self)
        productEntity.properties = [
            attr("id", .UUIDAttributeType),
            attr("name", .stringAttributeType),
            attr("sku", .stringAttributeType),
            attr("category", .stringAttributeType),
            attr("purchasePrice", .decimalAttributeType),
            attr("salePrice", .decimalAttributeType),
            attr("quantity", .decimalAttributeType),
            attr("unit", .stringAttributeType),
            attr("barcode", .stringAttributeType),
            attr("okpd2", .stringAttributeType),
            attr("warehouseId", .UUIDAttributeType),
            attr("createdAt", .dateAttributeType),
            attr("updatedAt", .dateAttributeType),
            attr("softDeleted", .booleanAttributeType)
        ]

        // --- ProductHistoryEntry (история изменений товара) ---
        let productHistoryEntity = NSEntityDescription()
        productHistoryEntity.name = "ProductHistoryEntry"
        productHistoryEntity.managedObjectClassName = NSStringFromClass(ProductHistoryEntryEntity.self)
        productHistoryEntity.properties = [
            attr("id", .UUIDAttributeType),
            attr("productId", .UUIDAttributeType),
            attr("changedAt", .dateAttributeType),
            attr("fieldName", .stringAttributeType),
            attr("oldValue", .stringAttributeType),
            attr("newValue", .stringAttributeType),
            attr("changeType", .stringAttributeType) // "create", "update", "delete"
        ]
        let productHistoryRelation = NSRelationshipDescription()
        productHistoryRelation.name = "historyEntries"
        productHistoryRelation.destinationEntity = productHistoryEntity
        productHistoryRelation.isOptional = true
        productHistoryRelation.deleteRule = .cascadeDeleteRule
        let productHistoryInverse = NSRelationshipDescription()
        productHistoryInverse.name = "product"
        productHistoryInverse.destinationEntity = productEntity
        productHistoryInverse.maxCount = 1
        productHistoryRelation.inverseRelationship = productHistoryInverse
        productHistoryInverse.inverseRelationship = productHistoryRelation
        productEntity.properties.append(productHistoryRelation)
        productHistoryEntity.properties.append(productHistoryInverse)

        // --- Warehouse (справочник складов) ---
        let warehouseEntity = NSEntityDescription()
        warehouseEntity.name = "Warehouse"
        warehouseEntity.managedObjectClassName = NSStringFromClass(WarehouseEntity.self)
        warehouseEntity.properties = [
            attr("id", .UUIDAttributeType),
            attr("name", .stringAttributeType),
            attr("address", .stringAttributeType),
            attr("createdAt", .dateAttributeType),
            attr("updatedAt", .dateAttributeType),
            attr("softDeleted", .booleanAttributeType)
        ]

        // --- Customer ---
        let customerEntity = NSEntityDescription()
        customerEntity.name = "Customer"
        customerEntity.managedObjectClassName = NSStringFromClass(CustomerEntity.self)
        customerEntity.properties = [
            attr("id", .UUIDAttributeType),
            attr("name", .stringAttributeType),
            attr("phone", .stringAttributeType),
            attr("email", .stringAttributeType),
            attr("inn", .stringAttributeType),
            attr("address", .stringAttributeType),
            attr("createdAt", .dateAttributeType),
            attr("updatedAt", .dateAttributeType),
            attr("softDeleted", .booleanAttributeType)
        ]

        // --- WarehouseOperation (приход/списание/перемещение) ---
        let warehouseOpEntity = NSEntityDescription()
        warehouseOpEntity.name = "WarehouseOperation"
        warehouseOpEntity.managedObjectClassName = NSStringFromClass(WarehouseOperationEntity.self)
        warehouseOpEntity.properties = [
            attr("id", .UUIDAttributeType),
            attr("operationType", .stringAttributeType), // "in", "out", "transfer"
            attr("productId", .UUIDAttributeType),
            attr("quantity", .decimalAttributeType),
            attr("documentNumber", .stringAttributeType),
            attr("comment", .stringAttributeType),
            attr("createdAt", .dateAttributeType),
            attr("fromWarehouseId", .UUIDAttributeType),
            attr("toWarehouseId", .UUIDAttributeType)
        ]

        // --- SaleDocument ---
        let saleDocEntity = NSEntityDescription()
        saleDocEntity.name = "SaleDocument"
        saleDocEntity.managedObjectClassName = NSStringFromClass(SaleDocumentEntity.self)
        saleDocEntity.properties = [
            attr("id", .UUIDAttributeType),
            attr("number", .stringAttributeType),
            attr("status", .stringAttributeType), // "draft", "posted", "cancelled"
            attr("totalAmount", .decimalAttributeType),
            attr("customerId", .UUIDAttributeType),
            attr("createdAt", .dateAttributeType),
            attr("updatedAt", .dateAttributeType)
        ]

        // --- SaleDocumentItem ---
        let saleItemEntity = NSEntityDescription()
        saleItemEntity.name = "SaleDocumentItem"
        saleItemEntity.managedObjectClassName = NSStringFromClass(SaleDocumentItemEntity.self)
        saleItemEntity.properties = [
            attr("id", .UUIDAttributeType),
            attr("saleDocumentId", .UUIDAttributeType),
            attr("productId", .UUIDAttributeType),
            attr("quantity", .decimalAttributeType),
            attr("unitPrice", .decimalAttributeType),
            attr("amount", .decimalAttributeType)
        ]

        // --- FinancialEntry (доход/расход) ---
        let financialEntity = NSEntityDescription()
        financialEntity.name = "FinancialEntry"
        financialEntity.managedObjectClassName = NSStringFromClass(FinancialEntryEntity.self)
        financialEntity.properties = [
            attr("id", .UUIDAttributeType),
            attr("type", .stringAttributeType), // "income", "expense"
            attr("amount", .decimalAttributeType),
            attr("date", .dateAttributeType),
            attr("comment", .stringAttributeType),
            attr("createdAt", .dateAttributeType)
        ]

        model.entities = [
            productEntity,
            productHistoryEntity,
            warehouseEntity,
            customerEntity,
            warehouseOpEntity,
            saleDocEntity,
            saleItemEntity,
            financialEntity
        ]

        return model
    }

    private static func attr(_ name: String, _ type: NSAttributeType) -> NSAttributeDescription {
        let a = NSAttributeDescription()
        a.name = name
        a.attributeType = type
        a.isOptional = true
        return a
    }
}
