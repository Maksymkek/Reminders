//
//  DateQueryState.swift
//  Reminders
//
//  Created by Максим Грищенков on 30.09.2025.
//
import Foundation
internal import Combine
import SwiftUI

class DateQueryState : SmartQueryLabel, OptionPickable{
    
    @Published var title: String = "Date"

    @Published var imageName: String = "calendar"

    @Published var color: Color = .red
    
    @Published var selectedOptionIndex: Int = 0
    var pickerOptions: [String] = ["off", "any", "today", "on date", "before date", "after date", "specified range", "relative range"]
    
    
    @Published var selectedDate: Date = Date()
    @Published var selectedRange: (start: Date,end: Date) = (Date(), Date())
    @Published var relativeRange: (
        direction: RelativeDirection,
        amount: Int,
        timeSpaceRange: TimeSpaceRange
    ) = (.inTheNext, 1, .days )
    var relativeRangeDescription : String {
        get {
            return "\(relativeRange.direction.rawValue) \(relativeRange.amount) \(relativeRange.timeSpaceRange.rawValue)"
        }
    }
    init(_ dateRule: DateRule) {
        switch dateRule {
        case .off:
            selectedOptionIndex = 0
        case .any:
            selectedOptionIndex = 1
        case .today:
            selectedOptionIndex = 2
        case .onDate(let date):
            selectedOptionIndex = 3
            selectedDate = date
        case .beforeDate(let date):
            selectedOptionIndex = 4
            selectedDate = date
        case .afterDate(let date):
            selectedOptionIndex = 5
            selectedDate = date
        case .specifiedRange(let start, let end):
            selectedOptionIndex = 6
            selectedRange = (start, end)
        case .relativeRange(let direction, let amount, let timeSpaceRange):
            selectedOptionIndex = 7
            relativeRange = (direction, amount, timeSpaceRange)
        }
    }
    
    init(){}

    func buildQuery() ->  FilterQuery {
        return switch(selectedOption){
        case "off":
            .date(.off)
        case "any":
            .date(.any)
        case "today":
            .date(.today)
        case "on date":
            .date(.onDate(selectedDate))
        case "before date":
            .date(.beforeDate(selectedDate))
        case "after date":
            .date(.afterDate(selectedDate))
        case "specified range":
            .date(.specifiedRange(selectedRange.start, selectedRange.end))
        case "relative range":
            .date(.relativeRange(relativeRange.direction, relativeRange.amount, relativeRange.timeSpaceRange))
        default:
            .date(.off)
        }
    }

}
