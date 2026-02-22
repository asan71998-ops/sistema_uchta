//
//  CoreDataStack.swift
//  sistema_uchta
//
//  Единый стек Core Data для приложения.
//

import CoreData
import Foundation

/// Единый стек Core Data: контексты, хранилище, модель.
final class CoreDataStack {

    static let shared = CoreDataStack()

    private let model: NSManagedObjectModel
    private let coordinator: NSPersistentStoreCoordinator
    private let storeURL: URL

    /// Основной контекст для UI (main queue).
    private(set) lazy var viewContext: NSManagedObjectContext = {
        let ctx = NSManagedObjectContext(concurrencyType: .mainQueueConcurrencyType)
        ctx.persistentStoreCoordinator = coordinator
        ctx.automaticallyMergesChangesFromParent = true
        ctx.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        return ctx
    }()

    /// Фоновый контекст для импорта и тяжёлых операций.
    func newBackgroundContext() -> NSManagedObjectContext {
        let ctx = NSManagedObjectContext(concurrencyType: .privateQueueConcurrencyType)
        ctx.persistentStoreCoordinator = coordinator
        ctx.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        return ctx
    }

    private init() {
        self.model = CoreDataModelBuilder.buildModel()
        self.coordinator = NSPersistentStoreCoordinator(managedObjectModel: model)

        let fileManager = FileManager.default
        guard let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
            fatalError("Application Support directory not found")
        }
        let appDir = appSupport.appendingPathComponent("sistema_uchta", isDirectory: true)
        if !fileManager.fileExists(atPath: appDir.path) {
            try? fileManager.createDirectory(at: appDir, withIntermediateDirectories: true)
        }
        self.storeURL = appDir.appendingPathComponent("store.sqlite")

        do {
            let options: [String: Any] = [
                NSMigratePersistentStoresAutomaticallyOption: true,
                NSInferMappingModelAutomaticallyOption: true
            ]
            try coordinator.addPersistentStore(ofType: NSSQLiteStoreType, configurationName: nil, at: storeURL, options: options)
        } catch {
            fatalError("Core Data store failed: \(error)")
        }
    }

    func save(_ context: NSManagedObjectContext) throws {
        guard context.hasChanges else { return }
        try context.save()
    }
}
