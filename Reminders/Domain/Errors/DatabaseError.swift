//
//  DatabaseError.swift
//  Reminders
//
//  Created by Максим Грищенков on 23.12.2025.
//

import Foundation

enum DatabaseError : Error {
    case connectionFailed
    case recordNotFound(recordID: String)
    case operationFailed(operation: String, object: String, reason: String)
    case unknownError
}

extension DatabaseError : LocalizedError{
    var failureReason: String? {
        switch self{
        case .connectionFailed:
            return NSLocalizedString("db_failure_reason_connection_failed", comment: "Failure reason when the app cannot connect to the database server")
        case .recordNotFound:
            return NSLocalizedString("db_failure_reason_record_not_found", comment: "Failure reason when a requested record is missing")
        case .operationFailed(let operation, let object, _):
            return String(format: NSLocalizedString("db_failure_reason_operation_failed_format", comment: "Failure reason for an operation failure with operation and object placeholders"), operation, object)
        case .unknownError:
            return NSLocalizedString("db_failure_reason_unknown", comment: "Failure reason when no extra info is available")
        }
    }
    
    var errorDescription: String?{
        switch self{
        case .connectionFailed:
            return NSLocalizedString("db_error_description_connection_failed", comment: "Error description for database connection failure")
        case .recordNotFound(let recordID):
            return String(format: NSLocalizedString("db_error_description_record_not_found_format", comment: "Error description when a record by ID is not found (uses recordID)"), recordID)
        case .operationFailed(let operation, _, let reason):
            return String(format: NSLocalizedString("db_error_description_operation_failed_format", comment: "Error description for operation failure with placeholders for operation and reason"), operation, reason)
        case .unknownError:
            return NSLocalizedString("db_error_description_unknown", comment: "Generic unknown database error description")
        }
    }
}

