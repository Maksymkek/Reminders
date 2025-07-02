//
//  TimeQueryState.swift
//  Reminders
//
//  Created by Максим Грищенков on 30.09.2025.
//
import SwiftUI
internal import Combine

class TimeQueryState :  SmartQueryLabel, OptionPickable{

    var title: String = "Time"

    var imageName: String = "clock.fill"

    var color: Color = .blue

    @Published var selectedOptionIndex: Int = 0

    @Published var pickerOptions: [String] = ["off", "any", "morning", "afternoon", "evening", "night", "no time"]
    
    init(_ timeRule: TimeRule){
        switch timeRule {
        case .off:
            selectedOptionIndex = 0
        case .any:
            selectedOptionIndex = 1
        case .morning:
            selectedOptionIndex = 2
        case .afternoon:
            selectedOptionIndex = 3
        case .evening:
            selectedOptionIndex = 4
        case .night:
            selectedOptionIndex = 5
        case .noTime:
            selectedOptionIndex = 6
        }
    }
    
    init(){
    }
    
    func buildQuery() -> FilterQuery {
        switch(selectedOption){
        case "off":
            return .time(.off)
        case "any":
            return .time(.any)
        case "morning":
            return .time(.morning)
        case "afternoon":
            return .time(.afternoon)
        case "evening":
            return .time(.evening)
        case "night":
            return .time(.night)
        case "no time":
            return .time(.noTime)
        default:
            return .time(.off)
        }
    }

}
