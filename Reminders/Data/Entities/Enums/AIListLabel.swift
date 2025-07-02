//
//  AILists.swift
//  Reminders
//
//  Created by Максим Грищенков on 14.11.2025.
//
/// Available lists for classification by model
enum AIListLabel : String, CaseIterable, Identifiable,Codable  {
    case groceries = "groceries"
    case work = "work"
    case chores = "chores"
    case school = "school"
    case family = "family"
    var id: String { rawValue}
}

extension AIListLabel {
    var stringValue : String  {
        switch self {
        case .groceries:
            return "Groceries"
        case .work:
            return "Work"
        case .chores:
            return "Household chores"
        case .school:
            return "School"
        case .family:
            return "Family"
        }
    }
}
