//
//  EKSyncError.swift
//  Reminders
//
//  Created by Максим Грищенков on 22.12.2025.
//

import Foundation

enum EKSyncError : Error{
    case permissionDenied
    case reminderNotFound
    case calendarNotFound
    case undefined
}

extension EKSyncError: LocalizedError {
    
    var errorDescription: String? {
        
        switch self {
        case .permissionDenied:
            return NSLocalizedString(
                "Access to reminders is denied. Please enable access in settings.",
                comment: "EKSyncError permissionDenied"
            )
        case .undefined:
            return NSLocalizedString(
                "An undefined error occurred during synchronization.",
                comment: "EKSyncError undefined"
            )
        case .reminderNotFound:
            return NSLocalizedString(
                "The specified reminder could not be found.",
                comment: "EKSyncError reminderNotFound"
            )
        case .calendarNotFound:
            return NSLocalizedString(
                "The specified calendar could not be found.",
                comment: "EKSyncError calendarNotFound"
            )
        }
    }
}
