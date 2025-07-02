//
//  ClearDatabase.swift
//  Reminders
//
//  Created by Максим Грищенков on 25.09.2025.
//

import SwiftData
import Foundation

class Developer{
    func clearAllModels(modelContext: ModelContext) throws {
        try deleteAll(of: Reminder.self, in: modelContext)
        try deleteAll(of: ReminderList.self, in: modelContext)
        try deleteAll(of: ReminderAIList.self, in: modelContext)
        
        try modelContext.save()
    }
    func deleteAllSwiftDataFiles() throws {
        let fileManager = FileManager.default
        
        // Получаем директорию Application Support
        guard let appSupportURL = fileManager.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        ).first else {
            throw NSError(domain: "FileManager", code: -1)
        }
        
        // Ищем все файлы .store
        let contents = try fileManager.contentsOfDirectory(
            at: appSupportURL,
            includingPropertiesForKeys: nil
        )
        
        for url in contents {
            if url.pathExtension == "store" ||
                url.lastPathComponent.contains("default.store") {
                try fileManager.removeItem(at: url)
            }
        }
    }
    private func deleteAll<T: PersistentModel>(of type: T.Type, in modelContext: ModelContext) throws {
        let objects = try modelContext.fetch(FetchDescriptor<T>())
        for object in objects {
            modelContext.delete(object)
        }
    }
}
