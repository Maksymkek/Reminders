//
//  Test.swift
//  Reminders
//
//  Created by Максим Грищенков on 14.10.2025.
//

import Testing
internal import EventKit
@testable import Reminders

struct RecurrenceTests {
    
    @Test("Проверка выходных дней")
    func testWeekendDays() async throws {
        DispatchQueue.main.async {
            
            let result = DaysOfWeek.thursday.getWeekdayStatus(
                weekends: true,
                weekNumber: 1
            )
            
            #expect(result.count == 2)
            
            let days = result.map { $0.dayOfTheWeek.rawValue }
            #expect(days.contains(EKWeekday.saturday.rawValue))
            #expect(days.contains(EKWeekday.sunday.rawValue))
        }
    }
    
    @Test("Проверка будних дней")
    func testWeekdays() async throws {
        DispatchQueue.main.async {
            
            
            let result = DaysOfWeek.thursday.getWeekdayStatus(weekends: false, weekNumber: 1)
            
            #expect(result.count == 5)
            
            let days = result.map { $0.dayOfTheWeek.rawValue }
            #expect(!days.contains(EKWeekday.saturday.rawValue))
            #expect(!days.contains(EKWeekday.sunday.rawValue))
        }
    }
}
