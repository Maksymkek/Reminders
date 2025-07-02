//
//  EkRecurrenceRuleExtension.swift
//  Reminders
//
//  Created by Максим Грищенков on 30.10.2025.
//

internal import EventKit

extension EKRecurrenceRule{
    /// Human-readable English description of the recurrence rule
    var stringValue: String {
        var parts: [String] = []

        // Frequency and interval
        let interval = max(1, self.interval)
        let every = interval == 1 ? "Every" : "Every \(interval)"
        switch frequency {
        case .daily:
            parts.append("\(every) day")
        case .weekly:
            if let byDays = self.daysOfTheWeek, !byDays.isEmpty {
                let dayNames = byDays
                    .sorted { $0.dayOfTheWeek.rawValue < $1.dayOfTheWeek.rawValue }
                    .map { Self.englishWeekdayName(from: $0.dayOfTheWeek) }
                let daysString = Self.joinEnglishList(dayNames)
                parts.append("\(every) week on \(daysString)")
            } else {
                parts.append("\(every) week")
            }
        case .monthly:
            if let daysOfMonth = self.daysOfTheMonth, !daysOfMonth.isEmpty {
                // e.g., Every month on the 1st and 15th
                let ordinals = daysOfMonth.map { Self.ordinal($0.intValue) }
                parts.append("\(every) month on the \(Self.joinEnglishList(ordinals))")
            } else if let daysOfWeek = self.daysOfTheWeek, !daysOfWeek.isEmpty{
                // e.g., Every month on the first Monday (supports multiple positions/days)
                let posStrings = daysOfWeek.map { Self.ordinal($0.weekNumber) }
                let dayStrings = daysOfWeek.map { Self.englishWeekdayName(from: $0.dayOfTheWeek) }
                parts.append("\(every) month on the \(Self.joinEnglishList(posStrings)) \(Self.joinEnglishList(dayStrings))")
            } else {
                parts.append("\(every) month")
            }
        case .yearly:
            let months = self.monthsOfTheYear
            let daysOfMonth = self.daysOfTheMonth
            let daysOfWeek = self.daysOfTheWeek
            let setPositions = self.setPositions

            if let months, !months.isEmpty {
                let monthNames = months.map { Self.englishMonthName(from: $0.intValue) }
                if let dom = daysOfMonth, !dom.isEmpty {
                    // e.g., Every year on the 1st and 15th in November and December
                    let ordinals = dom.map { Self.ordinal($0.intValue) }
                    parts.append("\(every) year on the \(Self.joinEnglishList(ordinals)) in \(Self.joinEnglishList(monthNames))")
                } else if let dow = daysOfWeek, let pos = setPositions, !dow.isEmpty, !pos.isEmpty {
                    // e.g., Every year on the last Sunday in November
                    let posStrings = pos.map { Self.ordinal($0.intValue) }
                    let dayStrings = dow.map { Self.englishWeekdayName(from: $0.dayOfTheWeek) }
                    parts.append("\(every) year on the \(Self.joinEnglishList(posStrings)) \(Self.joinEnglishList(dayStrings)) in \(Self.joinEnglishList(monthNames))")
                } else if let dow = daysOfWeek, !dow.isEmpty {
                    // Yearly on specific weekdays within given months (without set positions)
                    let dayStrings = dow.map { Self.englishWeekdayName(from: $0.dayOfTheWeek) }
                    parts.append("\(every) year on \(Self.joinEnglishList(dayStrings)) in \(Self.joinEnglishList(monthNames))")
                } else {
                    parts.append("\(every) year in \(Self.joinEnglishList(monthNames))")
                }
            } else if let dom = daysOfMonth, !dom.isEmpty {
                // Yearly on specific month days (without restricting months) — unusual but handle gracefully
                let ordinals = dom.map { Self.ordinal($0.intValue) }
                parts.append("\(every) year on the \(Self.joinEnglishList(ordinals))")
            } else if let dow = daysOfWeek, let pos = setPositions, !dow.isEmpty, !pos.isEmpty {
                // Yearly on positional weekdays without month restriction
                let posStrings = pos.map { Self.ordinal($0.intValue) }
                let dayStrings = dow.map { Self.englishWeekdayName(from: $0.dayOfTheWeek) }
                parts.append("\(every) year on the \(Self.joinEnglishList(posStrings)) \(Self.joinEnglishList(dayStrings))")
            } else {
                parts.append("\(every) year")
            }
        @unknown default:
            parts.append("Custom recurrence")
        }

        // End conditions
        if let end = self.recurrenceEnd {
            if end.occurrenceCount > 0 {
                parts.append("for \(end.occurrenceCount) times")
            } else if let endDate = end.endDate {
                let formatter = DateFormatter()
                formatter.dateStyle = .medium
                formatter.timeStyle = .none
                parts.append("until \(formatter.string(from: endDate))")
            }
        }

        return parts.joined(separator: ", ")
    }

    // MARK: - Helpers

    private static func englishWeekdayName(from day: EKWeekday) -> String {
        switch day {
        case .sunday: return "Sunday"
        case .monday: return "Monday"
        case .tuesday: return "Tuesday"
        case .wednesday: return "Wednesday"
        case .thursday: return "Thursday"
        case .friday: return "Friday"
        case .saturday: return "Saturday"
        @unknown default: return "Weekday"
        }
    }

    private static func englishMonthName(from month: Int) -> String {
        // 1-based month
        let names = [
            "January", "February", "March", "April", "May", "June",
            "July", "August", "September", "October", "November", "December"
        ]
        guard (1...12).contains(month) else { return "Month" }
        return names[month - 1]
    }

    private static func ordinal(_ n: Int) -> String {
        // Handle negative positions (used by BYSETPOS): -1 -> last, -2 -> second to last, etc.
        if n < 0 {
            let k = abs(n)
            switch k {
            case 1:
                return "last"
            case 2:
                return "second to last"
            case 3:
                return "third to last"
            default:
                // For 4 and beyond, fall back to numeric ordinal + " to last"
                let suffix: String
                let tens = (k / 10) % 10
                let ones = k % 10
                if tens == 1 { suffix = "th" }
                else {
                    switch ones {
                    case 1: suffix = "st"
                    case 2: suffix = "nd"
                    case 3: suffix = "rd"
                    default: suffix = "th"
                    }
                }
                return "\(k)\(suffix) to last"
            }
        }

        // Positive ordinals (used for days of month and positive set positions)
        let suffix: String
        let tens = (n / 10) % 10
        let ones = n % 10
        if tens == 1 { suffix = "th" }
        else {
            switch ones {
            case 1: suffix = "st"
            case 2: suffix = "nd"
            case 3: suffix = "rd"
            default: suffix = "th"
            }
        }
        return "\(n)\(suffix)"
    }

    private static func joinEnglishList(_ items: [String]) -> String {
        switch items.count {
        case 0: return ""
        case 1: return items[0]
        case 2: return items.joined(separator: " and ")
        default:
            let allButLast = items.dropLast().joined(separator: ", ")
            return allButLast + ", and " + (items.last ?? "")
        }
    }
    
    func printInfo(){
        print("Recurrence rule: frequency=\(self.frequency.rawValue), interval=\(self.interval), daysOfTheWeek=\(String(describing: self.daysOfTheWeek)), daysOfTheMonth=\(String(describing: self.daysOfTheMonth)), monthsOfTheYear=\(String(describing: self.monthsOfTheYear)), setPositions=\(String(describing: self.setPositions)), recurrenceEnd=\(String(describing: self.recurrenceEnd))")
    }
    
    func isEqual(to ekRecurrenceRule: EKRecurrenceRule)-> Bool {
        return self.frequency == ekRecurrenceRule.frequency &&
        self.interval == ekRecurrenceRule.interval &&
        self.daysOfTheWeek == ekRecurrenceRule.daysOfTheWeek &&
        self.daysOfTheMonth == ekRecurrenceRule.daysOfTheMonth &&
        self.monthsOfTheYear == ekRecurrenceRule.monthsOfTheYear &&
        self.weeksOfTheYear == ekRecurrenceRule.weeksOfTheYear &&
        self.setPositions == ekRecurrenceRule.setPositions &&
        self.recurrenceEnd == ekRecurrenceRule.recurrenceEnd
    }
}

