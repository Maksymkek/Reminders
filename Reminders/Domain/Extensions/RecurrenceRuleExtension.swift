//
//  RecurrenceRuleExtension.swift
//  Reminders
//
//  Created by Максим Грищенков on 04.09.2025.
//

internal import EventKit

//extension RecurrenceRule {
//    var stringValue: String {
//        switch self {
//        case .base(let preset):
//            return preset.stringValue
//        case .hourly(let interval):
//            return interval == 1 ? "Every hour" : "Every \(interval) hours"
//        case .daily(let interval):
//            return interval == 1 ? "Every day" : "Every \(interval) days"
//        case .weekly(let interval, let days):
//            let dayString = days.map { $0.stringValue }.joined(separator: ", ")
//            if interval == 1 {
//                return days.isEmpty ? "Weekly" : "Weekly on \(dayString)"
//            } else {
//                return "Every \(interval) weeks on \(dayString)"
//            }
//        case .monthly(let interval, let pattern):
//            let patternString = pattern.stringValue
//            return interval == 1 ? "Monthly \(patternString)" : "Every \(interval) months \(patternString)"
//        case .yearly(let interval, let months, let ordinal, let dayOfWeek):
//            var result = interval == 1 ? "Yearly" : "Every \(interval) years"
//            if !months.isEmpty {
//                let monthNames = months.map { Month(rawValue: $0)?.stringValue ?? "\($0)" }
//                result += " in \(monthNames.joined(separator: ", "))"
//            }
//            if let ordinal = ordinal, let dayOfWeek = dayOfWeek {
//                result += " on the \(ordinal.stringValue) \(dayOfWeek.stringValue)"
//            }
//            return result
//        }
//    }
//}



extension WeekNumber {
    var stringValue: String {
        switch self {
        case .first: return "first"
        case .second: return "second"
        case .third: return "third"
        case .fourth: return "fourth"
        case .fifth: return "fifth"
        case .last: return "last"
        }
    }
    
}

extension DaysOfWeek {
    var intValue: Int {
        switch self {
        case .monday: return 2
        case .tuesday: return 3
        case .wednesday: return 4
        case .thursday: return 5
        case .friday: return 6
        case .saturday: return 7
        case .sunday: return 1
        case .day: return 0
        case .weekday: return 0
        case .weekendDay: return 0
        }
    }
   
    func toEKDaysOfWeek(_ weekNumber: WeekNumber?) -> [EKRecurrenceDayOfWeek] {
        switch self {
        case .day:
            [EKRecurrenceDayOfWeek(
                .monday,
                weekNumber: weekNumber?.rawValue ?? 0
            ),
             EKRecurrenceDayOfWeek(
                .tuesday,
                 weekNumber: weekNumber?.rawValue ?? 0
             ),
             EKRecurrenceDayOfWeek(
                .wednesday,
                 weekNumber: weekNumber?.rawValue ?? 0
             ),
             EKRecurrenceDayOfWeek(
                .thursday,
                 weekNumber: weekNumber?.rawValue ?? 0
             ),
             EKRecurrenceDayOfWeek(
                .friday,
                 weekNumber: weekNumber?.rawValue ?? 0
             ),
             EKRecurrenceDayOfWeek(
                .saturday,
                 weekNumber: weekNumber?.rawValue ?? 0
             ),
             EKRecurrenceDayOfWeek(
                .sunday,
                 weekNumber: weekNumber?.rawValue ?? 0
             ),
            ]
        case .weekday:
            getWeekdayStatus(weekends: false, weekNumber: weekNumber?.rawValue ?? 0)
        case .weekendDay:
            getWeekdayStatus(weekends: true, weekNumber: weekNumber?.rawValue ?? 0)

        default:
            [
                EKRecurrenceDayOfWeek(
                    self.toEKWeekDay(),
                    weekNumber: weekNumber?.rawValue ?? 0
                )
            ]
        }
    }

    func toEKWeekDay() -> EKWeekday {
        switch self {
        case .monday:
            .monday
        case .tuesday:
            .tuesday
        case .wednesday:
            .wednesday
        case .thursday:
            .thursday
        case .friday:
            .friday
        case .saturday:
            .saturday
        case .sunday:
            .sunday
        default:
            .monday
        }
    }
    
    func getWeekdayStatus(weekends: Bool, weekNumber: Int) -> [EKRecurrenceDayOfWeek]{
        let calendar = Calendar.current
        var days : [EKRecurrenceDayOfWeek] = []
        for day in (0..<7) {
            let date = Date().addingTimeInterval(Double(day) * 86400)
            if(calendar.isDateInWeekend(date) == weekends){
                days
                    .append(
                        EKRecurrenceDayOfWeek(
                            date.toDaysOfWeek().toEKWeekDay(),
                            weekNumber: weekNumber
                        )
                    )
            }
        }
        return days
    }
    
}

enum Month: Int {
    case january = 1
    case february, march, april, may, june
    case july, august, september, october, november, december

    var stringValue: String {
        switch self {
        case .january: return "January"
        case .february: return "February"
        case .march: return "March"
        case .april: return "April"
        case .may: return "May"
        case .june: return "June"
        case .july: return "July"
        case .august: return "August"
        case .september: return "September"
        case .october: return "October"
        case .november: return "November"
        case .december: return "December"
        }
    }
}
