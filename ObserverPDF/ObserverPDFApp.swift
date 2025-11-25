//
//  ObserverPDFApp.swift
//  ObserverPDF
//
//  Created by Alina Bikkinina on 25.11.2025.
//

import SwiftUI
import CoreData

@main
struct ObserverPDFApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
