//
//  EKDaysOfWeekExtension.swift
//  Reminders
//
//  Created by Максим Грищенков on 12.10.2025.
//

internal import EventKit

extension EKRecurrenceDayOfWeek{
    func toDaysOfWeek() -> DaysOfWeek{
        switch self.dayOfTheWeek {
            case .sunday: return .sunday
            case .monday: return .monday
            case .tuesday: return .tuesday
            case .wednesday: return .wednesday
            case .thursday: return .thursday
            case .friday: return .friday
            case .saturday: return .saturday
            default: return .monday
        }
    }
    
    
}

extension Array<EKRecurrenceDayOfWeek>{
    func toDaysOfWeek() -> DaysOfWeek{
        switch self.count{
        case 0:
            .monday
        case 1:
            self.first!.toDaysOfWeek()
        case 2:
            .weekendDay
        default:
            .weekday
        }
    }
    
    
}
