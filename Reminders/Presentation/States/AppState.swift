internal import Combine
@preconcurrency internal import EventKit
//
//  AppViewModel.swift
//  Reminders
//
//  Created by Максим Грищенков on 18.09.2025.
//
import Foundation
import SwiftData
import SwiftUI

class AppState: ObservableObject {
    @Published private(set) var isReady: Bool = false
    @Published var isShowingError = false
    @Published var errorMessage: String = ""
    
    var syncService: EventKitSyncService? = nil
    
    func prepareAppLaunch(context: ModelContext) async  {
        let defaults = UserDefaults.standard
        defaults.register(defaults: [
            "isFirstLaunch": true
        ])
        if UserDefaults.standard.bool(
            forKey: UserDefaultsKeys.isFirstLaunch.rawValue,
        ) {
            UserDefaults.standard.set(
                false,
                forKey: UserDefaultsKeys.isFirstLaunch.rawValue
            )
            
            //checkRemindersAccess()
        }
        syncService = EventKitSyncService(modelContext: context)
        do{
            try await syncService?.requestAccessAndSync()
            //   await syncService?.requestAccessAndSync()
            isReady = true
        } catch {
            errorMessage = error.localizedDescription
            isShowingError = true
        }
    }

}
