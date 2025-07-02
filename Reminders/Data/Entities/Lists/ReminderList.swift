//
//  ReminderGroup.swift
//  Reminders
//
//  Created by Максим Грищенков on 28.07.2025.
//

import Foundation
import SwiftData
import SwiftUI
internal import EventKit

@Model
class ReminderList{
    var calendarIdentifier: String
    var title: String
    var systemImage: String
    var colorHex: String
    var sortSettings: SortSettings
    @Transient var ekCalendar : EKCalendar? = nil
    
    var color : Color {
        get{
           
            return Color(hex: colorHex) ?? AppColors.listBlue
            
        }
        set{
            colorHex = newValue.hexString
        }
    }

    init(
        calendarIdentifier: String,
        title: String,
        systemImage: String,
        cgColor: CGColor,
        filterSettings: SortSettings
        
    ) {
        self.systemImage = systemImage
        self.calendarIdentifier = calendarIdentifier
        self.sortSettings = filterSettings
        self.title = title
        self.colorHex = Color(cgColor: cgColor).hexString
    }
    
    
    static func getDefaultList() -> ReminderList {
            return ReminderList(
                calendarIdentifier: "",
                title: "Unknown",
                systemImage: "list.bullet",
                cgColor: UIColor.systemBlue.cgColor,
                filterSettings: SortSettings()
                
            )
    }
}

extension ReminderList : ListProtocol {
    var type: ListType { .list }
    
    var predicate: Predicate<Reminder> {
        return  #Predicate{
            reminder in !reminder.isCompleted && reminder.calendarIdentifier
            == calendarIdentifier}
    }
    
    var editFormScreen: FormListScreen {
        return FormListScreen(list: self)
    }
    
    var previewRemindersCount: Bool {
        return true
    }
}
