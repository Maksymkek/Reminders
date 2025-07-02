//
//  ListProtocol.swift
//  Reminders
//
//  Created by Максим Грищенков on 16.11.2025.
//

import Foundation
import SwiftUI


protocol ListProtocol {
    var title: String { get }
    var systemImage: String { get }
    var color: Color { get }
    var type: ListType { get }
    var sortSettings: SortSettings { get }
    var predicate: Predicate<Reminder> { get }
    var editFormScreen: FormListScreen { get }
    var previewRemindersCount : Bool { get }
}
