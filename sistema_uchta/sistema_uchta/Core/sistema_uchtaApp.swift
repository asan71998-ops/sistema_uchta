//
//  sistema_uchtaApp.swift
//  sistema_uchta
//

import SwiftUI

@main
struct sistema_uchtaApp: App {
    init() {
        let context = CoreDataStack.shared.viewContext
        Persistence.seedIfNeeded(context: context)
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, CoreDataStack.shared.viewContext)
        }
        .windowStyle(.automatic)
        .commands {
            CommandGroup(replacing: .newItem) {}
        }
    }
}
