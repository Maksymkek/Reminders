//
//  AppError.swift
//  Reminders
//
//  Created by Максим Грищенков on 22.12.2025.
//

import Foundation

enum FormError : Error{
    case emptyField(fieldName: String)
    case invalidFormat( fieldName: String,  expectedFormat: String)
}

extension FormError : LocalizedError{
    var errorDescription: String?{
        switch self{
        case .emptyField(let fieldName):
            return String(format: NSLocalizedString("form_error_empty_field_format", comment: "Error shown when a required field is empty; includes the field name"), fieldName)
        case .invalidFormat(let fieldName, let expectedFormat):
            return String(format: NSLocalizedString("form_error_invalid_format_format", comment: "Error when a field has invalid format; includes field name and expected format"), fieldName, expectedFormat)
        }
    }
}
