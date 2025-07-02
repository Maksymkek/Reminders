//
//  DateExtension.swift
//  Reminders
//
//  Created by Максим Грищенков on 12.09.2025.
//
import Foundation

extension Date {
    func toDaysOfWeek() -> DaysOfWeek{
        let day = Calendar.current.component(.weekday, from: self)
        return switch day {
            case 1: .sunday
            case 2: .monday
            case 3: .tuesday
            case 4: .wednesday
            case 5: .thursday
            case 6: .friday
            case 7: .saturday
            default: .monday
        }
    }
}
