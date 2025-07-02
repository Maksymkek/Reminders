//
//  SmartListQueryExtension.swift
//  Reminders
//
//  Created by Максим Грищенков on 12.11.2025.
//

import Foundation
import SwiftData

extension FilterQuery {
    /// Builds a combined Predicate<Reminder> from the smart list queries.
    /// Returns `nil` when there are no effective filters so the query fetches all reminders.
    static func buildPredicate(from smartList: ReminderSmartList) -> Predicate<
        Reminder
    >? {
        // Collect individual predicates (skipping any `.off` rules)
        var parts: [Predicate<Reminder>] = []
        let notCompleted = #Predicate<Reminder> { !$0.isCompleted }
        let containsCompletedRule: Bool = smartList.queries.contains { q in
            if case .special(let s) = q, s == .completed { return true }
            return false
        }

        for query in smartList.queries {
            if let p = predicate(for: query) {
                parts.append(p)
            }
        }
        guard let first = parts.first else { return notCompleted }
        
        if smartList.matchingRule == .all {
            return parts.dropFirst().reduce(first) { acc, next in
                #Predicate<Reminder> { r in
                    acc
                        .evaluate(r) && next
                        .evaluate(r) && notCompleted
                        .evaluate(r)
                }
            }
        } else {
            return parts.dropFirst().reduce(first) { acc, next in
                #Predicate<Reminder> { r in
                    acc.evaluate(r) || next.evaluate(r) && notCompleted.evaluate(r)
                }
            }
        }
    }

    /// Builds an optional predicate for a single smart list query item.
    private static func predicate(for query: FilterQuery) -> Predicate<
        Reminder
    >? {
        
        switch query {
        case .tags(let tagRule):
            switch tagRule {
            case .off:
                return nil
            case .anyTag:
                return #Predicate<Reminder> { !$0.tags.isEmpty }
            case .allSelectedTags(let selTags):
                return #Predicate<Reminder> { v in
                    v.tags.allSatisfy { tag in selTags.contains(tag.id) }
                }
            case .anySelectedTags(let selTags):
                return #Predicate<Reminder> { v in
                    v.tags.contains { tag in selTags.contains(tag.id) }
                }
            case .noTags:
                return #Predicate<Reminder> { v in v.tags.isEmpty }
            }
            
            
        case .date(let dateRule):
            let defaultValue = Date()
            switch dateRule {
            case .off:
                return nil
            case .any:
                return #Predicate<Reminder> { $0.dueDate != nil }
            case .today:
                let calendar = Calendar.current
                let startOfDay = calendar.startOfDay(for: Date())
                let endOfDay = calendar.date(
                    byAdding: .day,
                    value: 1,
                    to: startOfDay
                )!
                
                return #Predicate<Reminder> {
                    $0.dueDate != nil
                    && ($0.dueDate ?? defaultValue) >= startOfDay
                    && ($0.dueDate ?? defaultValue) < endOfDay
                }
            case .onDate(let date):
                return #Predicate<Reminder> {
                    $0.dueDate != nil && $0.dueDate == date
                }
            case .beforeDate(let date):
                return #Predicate<Reminder> {
                    $0.dueDate != nil && ($0.dueDate ?? defaultValue) < date
                }
            case .afterDate(let date):
                return #Predicate<Reminder> {
                    $0.dueDate != nil && ($0.dueDate ?? defaultValue) > date
                }
            case .specifiedRange(let date, let date2):
                return #Predicate<Reminder> {
                    $0.dueDate != nil && ($0.dueDate ?? defaultValue) < date
                    && ($0.dueDate ?? defaultValue) > date2
                }
            case .relativeRange(
                let relativeRange,
                let amount,
                let timeSpaceRange
            ):
                let now = Date()
                let direction: Int = {
                    switch relativeRange {
                    case .inTheNext: return 1
                    case .inThePast: return -1
                    }
                }()
                
                let boundary: Date = {
                    let value = direction * amount
                    switch timeSpaceRange {
                    case .hours:
                        return Calendar.current.date(byAdding: .hour, value: value, to: now) ?? now
                    case .days:
                        return Calendar.current.date(byAdding: .day, value: value, to: now) ?? now
                    case .weeks:
                        return Calendar.current.date(byAdding: .weekOfYear, value: value, to: now) ?? now
                    case .months:
                        return Calendar.current.date(byAdding: .month, value: value, to: now) ?? now
                    case .years:
                        return Calendar.current.date(byAdding: .year, value: value, to: now) ?? now
                    }
                }()
                let defaultValue = now
                switch relativeRange {
                case .inTheNext:
                    return #Predicate<Reminder> {
                        $0.dueDate != nil && ($0.dueDate ?? defaultValue) >= now && ($0.dueDate ?? defaultValue) < boundary
                    }
                case .inThePast:
                    return #Predicate<Reminder> {
                        $0.dueDate != nil && ($0.dueDate ?? defaultValue) > boundary && ($0.dueDate ?? defaultValue) <= now
                    }
                }
                
            }
            
        case .time(let timeRule):
            let defaultValue = -1
            switch timeRule {
            case .off:
                return nil
            case .any:
                return #Predicate<Reminder> {
                    $0.dueHour != nil
                }
            case .morning:
                return #Predicate<Reminder> {
                    $0.dueHour != nil && ($0.dueHour ?? defaultValue) >= 5
                    && ($0.dueHour ?? defaultValue) <= 11
                }
            case .afternoon:
                return #Predicate<Reminder> {
                    $0.dueHour != nil && ($0.dueHour ?? defaultValue) >= 12
                    && ($0.dueHour ?? defaultValue) <= 16
                }
            case .evening:
                return #Predicate<Reminder> {
                    $0.dueHour != nil && ($0.dueHour ?? defaultValue) >= 17
                    && ($0.dueHour ?? defaultValue) <= 21
                }
            case .night:
                return #Predicate<Reminder> {
                    $0.dueHour != nil && ($0.dueHour ?? defaultValue) >= 22
                }
            case .noTime:
                return #Predicate<Reminder> {
                    $0.dueHour == nil
                }
            }
            
        case .lists(let listRule):
            switch listRule {
            case .off:
                return nil
            case .include(let array):
                return #Predicate<Reminder> {
                    array.contains($0.calendarIdentifier)
                }
            case .exclude(let array):
                return #Predicate<Reminder> {
                    !array.contains($0.calendarIdentifier)
                }
            }
        case .special(let specialRule):
            switch specialRule {
            case .completed:
                return #Predicate<Reminder> {
                    $0.isCompleted
                }
            }
            
        }
    }
}
