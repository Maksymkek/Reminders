import Foundation
//
//  FilterSettings.swift
//  Reminders
//
//  Created by Максим Грищенков on 04.08.2025.
//
import SwiftData

@Model
class SortSettings {
    var showCompleted: Bool
    var showOverdue: Bool
    private var sortByData: Data?
    var sortBy: SortBy {
        get {
            guard let data = sortByData,
                  let sortBy = DataMapper.mapObjectFromData(data, as: SortBy.self)
            else {
                return .creationDate
            }
            return sortBy
        }
        set {
            sortByData = DataMapper.mapObjectToData(newValue)
        }
    }
    private var sortOrderData: Data?
    var sortOrder: SortOrder {
        get {
            guard let data = sortOrderData,
                  let sortOrder = DataMapper.mapObjectFromData(data, as: SortOrder.self)
            else {
                return .normal
            }
            return sortOrder
        }
        set {
            sortOrderData = DataMapper.mapObjectToData(newValue)
        }
    }

    init(
        showCompleted: Bool = false,
        showOverdue: Bool = false,
        sortBy: SortBy = .creationDate,
        sortOrder: SortOrder = .reverse
    ) {
        self.showCompleted = showCompleted
        self.showOverdue = showOverdue
        self.sortByData = DataMapper.mapObjectToData(sortBy)
        self.sortOrderData = DataMapper.mapObjectToData(sortOrder)
    }
    
     init(
        showCompleted: Bool = false,
        showOverdue: Bool = false,
        sortByData: Data?,
        sortOrderData: Data? 
    ) {
        self.showCompleted = showCompleted
        self.showOverdue = showOverdue
        self.sortByData = sortByData
        self.sortOrderData = sortOrderData
    }
}

enum SortBy: String, Codable, CaseIterable, Sendable {
   // case manual = "Manual"
    case dueDate = "Due date"
    case name = "Name"
    case priority = "Priority"
    case creationDate = "Creation date"
}

enum SortOrder: String, Codable, CaseIterable, Sendable {
    case normal = "Normal"
    case reverse = "Reverse"
}
